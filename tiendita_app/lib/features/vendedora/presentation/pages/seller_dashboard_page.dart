import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/models/pedido_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/section_title.dart';
import 'seller_order_detail_page.dart';

final _dashboardReportProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final res = await api.get('/vendedoras/reportes');
  return res.data as Map<String, dynamic>;
});

final _recentOrdersProvider = FutureProvider.autoDispose<List<PedidoModel>>((ref) async {
  final res = await api.get('/pedidos/vendedora', params: {'limit': 4});
  return (res.data as List).map((j) => PedidoModel.fromJson(j as Map<String, dynamic>)).toList();
});

final sellerTabProvider = StateProvider<int>((ref) => 0);

class SellerDashboardPage extends HookConsumerWidget {
  const SellerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final reportAsync = ref.watch(_dashboardReportProvider);
    final ordersAsync = ref.watch(_recentOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(_dashboardReportProvider);
          ref.invalidate(_recentOrdersProvider);
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  nombre: auth.nombreCompleto ?? 'Vendedora',
                  onNotifTap: () => Navigator.pushNamed(context, '/notificaciones'),
                ),

                // KPIs con shimmer
                reportAsync.when(
                  loading: () => Transform.translate(
                    offset: const Offset(0, -16),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                      child: AppShimmerKpiGrid(),
                    ),
                  ),
                  error: (_, _) => const SizedBox(height: 24),
                  data: (data) => _KpiSection(data: data),
                ),

                const SizedBox(height: AppSpacing.sectionGap),

                // Acciones rápidas
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(title: 'Acciones rápidas'),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _ActionBtn(
                            label: 'Agregar\nproducto',
                            icon: Icons.add_circle_outline_rounded,
                            color: AppColors.primary,
                            bg: AppColors.primaryLight,
                            onTap: () => ref.read(sellerTabProvider.notifier).state = 1,
                          ),
                          _ActionBtn(
                            label: 'Ver\npedidos',
                            icon: Icons.inbox_rounded,
                            color: AppColors.primaryDark,
                            bg: AppColors.primaryMid,
                            onTap: () => ref.read(sellerTabProvider.notifier).state = 2,
                          ),
                          _ActionBtn(
                            label: 'Reportes\ndel día',
                            icon: Icons.bar_chart_rounded,
                            color: AppColors.warning,
                            bg: AppColors.warningLight,
                            onTap: () {},
                          ),
                          _ActionBtn(
                            label: 'Mi\nperfil',
                            icon: Icons.person_rounded,
                            color: AppColors.primaryDeep,
                            bg: AppColors.surfaceVariant,
                            onTap: () => ref.read(sellerTabProvider.notifier).state = 3,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.sectionGap),

                // Pedidos recientes
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(
                        title: 'Pedidos recientes',
                        actionLabel: 'Ver todos',
                        onAction: () => ref.read(sellerTabProvider.notifier).state = 2,
                      ),
                      const SizedBox(height: 14),
                      ordersAsync.when(
                        loading: () => const AppShimmerList(count: 3, itemHeight: 76),
                        error: (_, _) => const SizedBox.shrink(),
                        data: (pedidos) => pedidos.isEmpty
                            ? Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: AppRadius.card,
                                  border: Border.all(color: AppColors.border, width: 0.5),
                                ),
                                child: const Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.inbox_outlined, color: AppColors.textSecondary, size: 32),
                                      SizedBox(height: 8),
                                      Text(
                                        'No hay pedidos recientes',
                                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Column(
                                children: pedidos
                                    .map((p) => Padding(
                                          padding: const EdgeInsets.only(bottom: 8),
                                          child: _OrderTile(
                                            pedido: p,
                                            onTap: () async {
                                              await Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      SellerOrderDetailPage(pedidoId: p.id),
                                                ),
                                              );
                                              ref.invalidate(_recentOrdersProvider);
                                            },
                                          ),
                                        ))
                                    .toList(),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Header con gradiente ──────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.nombre, required this.onNotifTap});
  final String nombre;
  final VoidCallback onNotifTap;

  @override
  Widget build(BuildContext context) {
    final hora = DateTime.now().hour;
    final saludo =
        hora < 12 ? 'Buenos días' : hora < 18 ? 'Buenas tardes' : 'Buenas noches';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.gradientDark, AppColors.gradientStart, AppColors.gradientEnd],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.lg,
        AppSpacing.pagePadding,
        AppSpacing.xxxl,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$saludo 👋',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  nombre.split(' ').first,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  DateFormat("EEEE, d 'de' MMMM", 'es').format(DateTime.now()),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onNotifTap,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withValues(alpha: 0.25),
            child: Text(
              nombre.isNotEmpty ? nombre.substring(0, 1).toUpperCase() : 'V',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── KPIs — paleta verde unificada ─────────────────────────────────────

class _KpiSection extends StatelessWidget {
  const _KpiSection({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final kpis = [
      (
        label: 'Ventas hoy',
        value: 'S/ ${(data['ventas_hoy'] as num).toStringAsFixed(0)}',
        icon: Icons.payments_rounded,
        color: AppColors.primary,
        bg: AppColors.primaryLight,
      ),
      (
        label: 'Pedidos',
        value: '${data['pedidos_hoy']}',
        icon: Icons.receipt_long_rounded,
        color: AppColors.primaryDark,
        bg: AppColors.primaryMid,
      ),
      (
        label: 'Pendientes',
        value: '${data['pedidos_pendientes']}',
        icon: Icons.hourglass_empty_rounded,
        color: AppColors.warning,
        bg: AppColors.warningLight,
      ),
      (
        label: 'Productos',
        value: '${data['productos_activos']}',
        icon: Icons.storefront_rounded,
        color: AppColors.primaryDeep,
        bg: AppColors.surfaceVariant,
      ),
    ];

    return Transform.translate(
      offset: const Offset(0, -20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
          ),
          itemCount: kpis.length,
          itemBuilder: (_, i) {
            final k = kpis[i];
            return AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: k.bg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(k.icon, color: k.color, size: 20),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        k.value,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        k.label,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Acciones rápidas ──────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color, bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: bg,
          borderRadius: AppRadius.card,
          child: InkWell(
            borderRadius: AppRadius.card,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
              child: Column(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: color,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Tile de pedido ────────────────────────────────────────────────────

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.pedido, required this.onTap});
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
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(Icons.receipt_long_rounded, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      pedido.numeroPedido,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('HH:mm').format(pedido.creadoEn.toLocal()),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  pedido.nombreComprador ?? '',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'S/ ${pedido.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  _label(pedido.estado),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
