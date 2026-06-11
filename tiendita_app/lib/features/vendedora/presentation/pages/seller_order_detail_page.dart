import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/pedido_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading.dart';
import 'seller_delivery_page.dart';

class SellerOrderDetailPage extends HookWidget {
  const SellerOrderDetailPage({super.key, required this.pedidoId});

  final String pedidoId;

  static const _estados = ['pendiente', 'preparando', 'en_camino', 'entregado'];
  static const _estadosLabel = ['Pendiente', 'Preparando', 'En camino', 'Entregado'];

  @override
  Widget build(BuildContext context) {
    final pedidoAsync = useFuture(useMemoized(() async {
      final res = await api.get('/pedidos/$pedidoId');
      return PedidoModel.fromJson(res.data);
    }, [pedidoId]));

    final isUpdating = useState(false);

    if (pedidoAsync.connectionState == ConnectionState.waiting) return const Scaffold(body: AppLoading());
    if (pedidoAsync.hasError) return Scaffold(body: Center(child: Text('Error: ${pedidoAsync.error}')));

    final pedido = pedidoAsync.data!;
    final estadoIdx = _estados.indexOf(pedido.estado);

    Future<void> cambiarEstado(String nuevoEstado) async {
      isUpdating.value = true;
      await api.put('/pedidos/$pedidoId/estado', data: {'estado': nuevoEstado});
      isUpdating.value = false;
      if (context.mounted) Navigator.pop(context, true);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(pedido.numeroPedido)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusStepper(estadoIdx: estadoIdx),
            const SizedBox(height: 20),
            _Section(
              title: 'Cliente',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(icon: Icons.person_rounded, text: pedido.nombreComprador ?? ''),
                  if (pedido.direccionEntrega != null) _InfoRow(icon: Icons.location_on_rounded, text: pedido.direccionEntrega!),
                  if (pedido.referencia != null) _InfoRow(icon: Icons.info_outline_rounded, text: pedido.referencia!),
                  if (pedido.notas != null) _InfoRow(icon: Icons.note_rounded, text: pedido.notas!),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Section(
              title: 'Productos',
              child: Column(
                children: [
                  ...pedido.detalles.map((d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Expanded(child: Text('${d.nombreProducto} × ${d.cantidad}', style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
                      Text('S/ ${d.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  )),
                  const Divider(height: 16),
                  Row(children: [
                    const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                    Text('S/ ${pedido.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.primary)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _Section(
              title: 'Pago',
              child: _InfoRow(icon: Icons.payments_rounded, text: pedido.metodoPago.toUpperCase()),
            ),
            if (pedido.estado != 'entregado' && pedido.estado != 'cancelado') ...[
              const SizedBox(height: 24),
              if (estadoIdx < _estados.length - 1)
                AppButton(
                  label: 'Marcar como: ${_estadosLabel[estadoIdx + 1]}',
                  isLoading: isUpdating.value,
                  onPressed: () => cambiarEstado(_estados[estadoIdx + 1]),
                ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Programar delivery',
                variant: AppButtonVariant.outline,
                icon: Icons.delivery_dining_rounded,
                isLoading: isUpdating.value,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SellerDeliveryPage(pedidoId: pedido.id, numeroPedido: pedido.numeroPedido))),
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Cancelar pedido',
                variant: AppButtonVariant.outline,
                isLoading: isUpdating.value,
                onPressed: () => cambiarEstado('cancelado'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.estadoIdx});

  final int estadoIdx;
  static const steps = ['Pendiente', 'Preparando', 'En camino', 'Entregado'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(
        children: List.generate(steps.length, (i) {
          final done = i <= estadoIdx;
          return Expanded(
            child: Row(
              children: [
                Column(children: [
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: done ? AppColors.primary : AppColors.borderLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(done ? Icons.check_rounded : Icons.circle, size: done ? 16 : 8, color: done ? Colors.white : AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(steps[i], style: TextStyle(fontSize: 9, color: done ? AppColors.primary : AppColors.textSecondary, fontWeight: done ? FontWeight.w600 : FontWeight.w400)),
                ]),
                if (i < steps.length - 1)
                  Expanded(child: Container(height: 2, color: i < estadoIdx ? AppColors.primary : AppColors.borderLight, margin: const EdgeInsets.only(bottom: 14))),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}
