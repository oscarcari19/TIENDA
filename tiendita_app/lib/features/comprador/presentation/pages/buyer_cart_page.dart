import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';

class BuyerCartPage extends HookConsumerWidget {
  const BuyerCartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final isLoading = useState(false);
    final metodoPago = useState('efectivo');
    final direccionCtrl = useTextEditingController();
    final referenciaCtrl = useTextEditingController();
    useListenable(direccionCtrl);

    final total = cartNotifier.total;

    Future<bool> abrirWhatsApp(List<CartItem> orderItems, double orderTotal, String direccion, String referencia, String pago) async {
      final numero = _normalizarNumeroPeru(orderItems.first.whatsappNumero);
      if (numero.isEmpty) return false;
      final sb = StringBuffer();
      sb.writeln('🛒 *Nuevo pedido — Mi Caserita*');
      sb.writeln('📦 *Productos:*');
      for (final item in orderItems) {
        sb.writeln('- ${item.nombre} × ${item.cantidad} — S/ ${(item.precio * item.cantidad).toStringAsFixed(2)}');
      }
      sb.writeln('💰 *Total: S/ ${orderTotal.toStringAsFixed(2)}*');
      sb.writeln('💳 *Pago: ${pago.toUpperCase()}*');
      sb.writeln('📍 *Entrega: $direccion*');
      if (referencia.isNotEmpty) sb.writeln('📝 *Ref: $referencia*');
      final msg = Uri.encodeComponent(sb.toString().trim());
      final url = Uri.parse('https://wa.me/$numero?text=$msg');
      try {
        return await launchUrl(url, mode: LaunchMode.externalApplication);
      } catch (_) {
        return false;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi carrito'),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Vaciar carrito'),
                  content: const Text('¿Eliminar todos los productos?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () {
                        cartNotifier.clearCart();
                        Navigator.pop(context);
                      },
                      child: const Text('Vaciar', style: TextStyle(color: AppColors.error)),
                    ),
                  ],
                ),
              ),
              child: const Text('Vaciar', style: TextStyle(color: AppColors.error)),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              title: 'Carrito vacío',
              subtitle: 'Agrega productos desde las tiendas',
              icon: Icons.shopping_cart_outlined,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.pagePadding),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.card,
                          border: Border.all(color: AppColors.border, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.eco_rounded, color: AppColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                  Text(
                                    'S/ ${item.precio.toStringAsFixed(2)} × ${item.unidad}',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                _QtyBtn(
                                  icon: Icons.remove_rounded,
                                  onTap: () => cartNotifier.decreaseItem(item.productoId),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('${item.cantidad}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                                ),
                                _QtyBtn(
                                  icon: Icons.add_rounded,
                                  onTap: () => cartNotifier.addItem(item),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: direccionCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Dirección de entrega *',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: referenciaCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Referencia (opcional)',
                          prefixIcon: Icon(Icons.info_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text('Método de pago', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['efectivo', 'yape', 'plin', 'tarjeta'].map((m) {
                            final selected = metodoPago.value == m;
                            return GestureDetector(
                              onTap: () => metodoPago.value = m,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.primary : AppColors.borderLight,
                                  borderRadius: AppRadius.chip,
                                ),
                                child: Text(
                                  m.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Text('Total:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                          const Spacer(),
                          Text(
                            'S/ ${total.toStringAsFixed(2)}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Confirmar pedido',
                        isLoading: isLoading.value,
                        icon: Icons.check_rounded,
                        onPressed: direccionCtrl.text.trim().isEmpty
                            ? null
                            : () async {
                                if (items.isEmpty) return;
                                isLoading.value = true;
                                final orderItems = List<CartItem>.from(items);
                                final orderTotal = cartNotifier.total;
                                final direccion = direccionCtrl.text.trim();
                                final referencia = referenciaCtrl.text.trim();
                                final pago = metodoPago.value;
                                try {
                                  await api.post('/pedidos', data: {
                                    'vendedora_id': orderItems.first.vendedoraId,
                                    'metodo_pago': pago,
                                    'direccion_entrega': direccion,
                                    'referencia': referencia.isEmpty ? null : referencia,
                                    'items': orderItems.map((i) => {'producto_id': i.productoId, 'cantidad': i.cantidad.toDouble()}).toList(),
                                  });
                                  cartNotifier.clearCart();
                                  final waOk = await abrirWhatsApp(orderItems, orderTotal, direccion, referencia, pago);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(waOk
                                            ? '¡Pedido realizado! Confirma el envío en WhatsApp'
                                            : '¡Pedido realizado! No se pudo abrir WhatsApp de la tienda'),
                                        backgroundColor: waOk ? AppColors.primary : AppColors.warning,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
                                    );
                                  }
                                } finally {
                                  isLoading.value = false;
                                }
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

String _normalizarNumeroPeru(String raw) {
  var n = raw.replaceAll(RegExp(r'\D'), '');
  if (n.isEmpty) return '';
  if (n.startsWith('51') && n.length == 11) return n;
  if (n.length == 9) return '51$n';
  if (n.startsWith('0')) n = n.substring(1);
  return n.startsWith('51') ? n : '51$n';
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}
