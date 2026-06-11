import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/pedido_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';
import 'seller_order_detail_page.dart';

final _sellerOrdersProvider = FutureProvider.family.autoDispose<List<PedidoModel>, String?>((ref, estado) async {
  final params = <String, dynamic>{};
  if (estado != null) params['estado'] = estado;
  final res = await api.get('/pedidos/vendedora', params: params);
  return (res.data as List).map((j) => PedidoModel.fromJson(j)).toList();
});

class SellerOrdersPage extends HookConsumerWidget {
  const SellerOrdersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabIdx = useState(0);
    const tabs = ['Todos', 'Pendiente', 'Preparando', 'En camino', 'Entregado'];
    const estados = [null, 'pendiente', 'preparando', 'en_camino', 'entregado'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pedidos recibidos'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              itemCount: tabs.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => tabIdx.value = i,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: tabIdx.value == i ? AppColors.primary : AppColors.borderLight,
                    borderRadius: AppRadius.chip,
                  ),
                  child: Text(
                    tabs[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: tabIdx.value == i ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => ref.invalidate(_sellerOrdersProvider),
        child: ref.watch(_sellerOrdersProvider(estados[tabIdx.value])).when(
          loading: () => const AppLoading(),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (pedidos) => pedidos.isEmpty
              ? const EmptyState(title: 'Sin pedidos', icon: Icons.receipt_long_outlined)
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  itemCount: pedidos.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _OrderCard(
                    pedido: pedidos[i],
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => SellerOrderDetailPage(pedidoId: pedidos[i].id)));
                      ref.invalidate(_sellerOrdersProvider);
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.pedido, required this.onTap});

  final PedidoModel pedido;
  final VoidCallback onTap;

  static Color _color(String s) => switch (s) {
        'pendiente' => AppColors.statusPending,
        'preparando' => AppColors.statusPreparing,
        'en_camino' => AppColors.statusOnWay,
        'entregado' => AppColors.statusDelivered,
        _ => AppColors.statusCancelled,
      };

  static String _label(String s) => switch (s) {
        'pendiente' => 'Pendiente',
        'preparando' => 'Preparando',
        'en_camino' => 'En camino',
        'entregado' => 'Entregado',
        _ => 'Cancelado',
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
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.receipt_long_rounded, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(pedido.numeroPedido, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const Spacer(),
                      Text('S/ ${pedido.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ]),
                    const SizedBox(height: 3),
                    Text(pedido.nombreComprador ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.full)),
                        child: Text(_label(pedido.estado), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
                      ),
                      const Spacer(),
                      Text('${pedido.detalles.length} producto(s)', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ]),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
