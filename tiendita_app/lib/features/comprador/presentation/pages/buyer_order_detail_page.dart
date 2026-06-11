import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/pedido_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_loading.dart';

class BuyerOrderDetailPage extends HookWidget {
  const BuyerOrderDetailPage({super.key, required this.pedidoId});

  final String pedidoId;

  @override
  Widget build(BuildContext context) {
    final pedidoAsync = useFuture(useMemoized(() async {
      final res = await api.get('/pedidos/$pedidoId');
      return PedidoModel.fromJson(res.data);
    }, [pedidoId]));

    final rating = useState(0);
    final isSubmitting = useState(false);

    if (pedidoAsync.connectionState == ConnectionState.waiting) return const Scaffold(body: AppLoading());

    final pedido = pedidoAsync.data!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(pedido.numeroPedido)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusBanner(estado: pedido.estado),
            const SizedBox(height: 16),
            _Card(
              title: 'Tienda',
              child: Row(children: [
                const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(pedido.nombreTienda ?? pedido.nombreVendedora ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                ])),
                GestureDetector(
                  onTap: () => launchUrl(Uri.parse('https://wa.me/51${pedido.nombreVendedora ?? pedido.vendedoraId}'), mode: LaunchMode.externalApplication),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF25D366), borderRadius: AppRadius.chip),
                    child: const Row(children: [Icon(Icons.chat_rounded, color: Colors.white, size: 16), SizedBox(width: 4), Text('WhatsApp', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            _Card(
              title: 'Productos',
              child: Column(children: [
                ...pedido.detalles.map((d) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(children: [
                    Expanded(child: Text('${d.nombreProducto} × ${d.cantidad}', style: const TextStyle(fontSize: 13))),
                    Text('S/ ${d.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ]),
                )),
                const Divider(height: 14),
                Row(children: [
                  const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.w700))),
                  Text('S/ ${pedido.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15)),
                ]),
              ]),
            ),
            const SizedBox(height: 10),
            if (pedido.direccionEntrega != null)
              _Card(
                title: 'Entrega',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 16), const SizedBox(width: 6), Expanded(child: Text(pedido.direccionEntrega!, style: const TextStyle(fontSize: 13)))]),
                  if (pedido.fechaEntregaProg != null) ...[
                    const SizedBox(height: 6),
                    Row(children: [const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 16), const SizedBox(width: 6), Text('${pedido.fechaEntregaProg} · ${pedido.horaInicio ?? ''} - ${pedido.horaFin ?? ''}', style: const TextStyle(fontSize: 13))]),
                  ],
                ]),
              ),
            if (pedido.estado == 'entregado' && pedido.calificacion == null) ...[
              const SizedBox(height: 16),
              _Card(
                title: 'Califica tu pedido',
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) => GestureDetector(
                    onTap: () => rating.value = i + 1,
                    child: Icon(i < rating.value ? Icons.star_rounded : Icons.star_outline_rounded, color: AppColors.warning, size: 36),
                  ))),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Enviar calificación',
                    isLoading: isSubmitting.value,
                    size: AppButtonSize.sm,
                    isFullWidth: false,
                    onPressed: rating.value == 0 ? null : () async {
                      isSubmitting.value = true;
                      await api.post('/pedidos/$pedidoId/calificar', data: {'puntaje': rating.value});
                      isSubmitting.value = false;
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.estado});
  final String estado;

  static Color _color(String s) => switch (s) {
        'pendiente' => AppColors.statusPending,
        'preparando' => AppColors.statusPreparing,
        'en_camino' => AppColors.statusOnWay,
        'entregado' => AppColors.statusDelivered,
        _ => AppColors.statusCancelled,
      };
  static IconData _icon(String s) => switch (s) {
        'pendiente' => Icons.hourglass_empty_rounded,
        'preparando' => Icons.restaurant_rounded,
        'en_camino' => Icons.delivery_dining_rounded,
        'entregado' => Icons.check_circle_rounded,
        _ => Icons.cancel_rounded,
      };
  static String _msg(String s) => switch (s) {
        'pendiente' => 'Tu pedido está esperando confirmación',
        'preparando' => 'La vendedora está preparando tu pedido',
        'en_camino' => 'Tu pedido está en camino',
        'entregado' => 'Pedido entregado con éxito',
        _ => 'Pedido cancelado',
      };

  @override
  Widget build(BuildContext context) {
    final c = _color(estado);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: AppRadius.card, border: Border.all(color: c.withValues(alpha: 0.3))),
      child: Row(children: [
        Icon(_icon(estado), color: c, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(estado.toUpperCase(), style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 12)),
          Text(_msg(estado), style: TextStyle(color: c.withValues(alpha: 0.8), fontSize: 13)),
        ])),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        child,
      ]),
    );
  }
}
