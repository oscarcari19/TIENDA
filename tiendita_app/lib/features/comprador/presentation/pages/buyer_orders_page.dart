import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/pedido_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';
import 'buyer_order_detail_page.dart';

class BuyerOrdersPage extends HookWidget {
  const BuyerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pedidosAsync = useFuture(useMemoized(() async {
      final res = await api.get('/pedidos/comprador');
      return (res.data as List).map((j) => PedidoModel.fromJson(j)).toList();
    }));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mis pedidos')),
      body: pedidosAsync.connectionState == ConnectionState.waiting
          ? const AppLoading()
          : pedidosAsync.hasError
              ? Center(child: Text('Error: ${pedidosAsync.error}'))
              : pedidosAsync.data!.isEmpty
                  ? const EmptyState(title: 'Sin pedidos', subtitle: 'Aún no has hecho ningún pedido', icon: Icons.shopping_bag_outlined)
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.pagePadding),
                      itemCount: pedidosAsync.data!.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final p = pedidosAsync.data![i];
                        return _PedidoCard(
                          pedido: p,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BuyerOrderDetailPage(pedidoId: p.id))),
                        );
                      },
                    ),
    );
  }
}

class _PedidoCard extends StatelessWidget {
  const _PedidoCard({required this.pedido, required this.onTap});

  final PedidoModel pedido;
  final VoidCallback onTap;

  static Color _color(String s) => switch (s) {
        'pendiente' => AppColors.statusPending,
        'preparando' => AppColors.statusPreparing,
        'en_camino' => AppColors.statusOnWay,
        'entregado' => AppColors.statusDelivered,
        _ => AppColors.statusCancelled,
      };

  @override
  Widget build(BuildContext context) {
    final color = _color(pedido.estado);
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.card,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.card,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(pedido.numeroPedido, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.full)),
                  child: Text(pedido.estado, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                ),
              ]),
              const SizedBox(height: 4),
              Text(pedido.nombreTienda ?? pedido.nombreVendedora ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(children: [
                Text('${pedido.detalles.length} producto(s)', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Spacer(),
                Text('S/ ${pedido.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary)),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
