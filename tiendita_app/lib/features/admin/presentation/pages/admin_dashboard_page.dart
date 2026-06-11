import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';

class AdminDashboardPage extends HookConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final resumenAsync = useFuture(useMemoized(() async {
      final res = await api.get('/admin/resumen');
      return res.data as Map<String, dynamic>;
    }));
    final vendedorasAsync = useFuture(useMemoized(() async {
      final res = await api.get('/admin/vendedoras');
      return res.data as List;
    }));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFD97706), Color(0xFFF59E0B)]),
                ),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Panel Admin', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                    Text(auth.nombreCompleto ?? '', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
                  ])),
                  GestureDetector(
                    onTap: () async {
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) context.go('/bienvenida');
                    },
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ]),
              ),
              Transform.translate(
                offset: const Offset(0, -16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  child: resumenAsync.connectionState == ConnectionState.waiting
                      ? const AppLoading()
                      : resumenAsync.hasError
                          ? const SizedBox()
                          : _KpiGrid(data: resumenAsync.data!),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Vendedoras', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    if (vendedorasAsync.connectionState == ConnectionState.waiting)
                      const AppLoading()
                    else if (vendedorasAsync.data != null)
                      ...vendedorasAsync.data!.map((v) => _VendedoraRow(v: v as Map<String, dynamic>)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final kpis = [
      ('Vendedoras', '${data['total_vendedoras']}', Icons.store_rounded, const Color(0xFFD97706)),
      ('Compradores', '${data['total_compradores']}', Icons.people_rounded, const Color(0xFF2563EB)),
      ('Pedidos hoy', '${data['pedidos_hoy']}', Icons.receipt_long_rounded, AppColors.primary),
      ('Ventas totales', 'S/ ${(data['ventas_totales'] as num).toStringAsFixed(0)}', Icons.payments_rounded, const Color(0xFF8B5CF6)),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.6),
      itemCount: kpis.length,
      itemBuilder: (_, i) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(kpis[i].$3, color: kpis[i].$4, size: 24),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(kpis[i].$2, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            Text(kpis[i].$1, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ]),
        ]),
      ),
    );
  }
}

class _VendedoraRow extends StatelessWidget {
  const _VendedoraRow({required this.v});
  final Map<String, dynamic> v;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
      child: Row(children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.primaryLight,
          child: Text((v['nombre_completo'] as String).substring(0, 1), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(v['nombre_completo'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          Text(v['nombre_tienda'] ?? v['celular'], style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: (v['esta_activa'] as bool) ? AppColors.primaryLight : const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Text(
            (v['esta_activa'] as bool) ? 'Activa' : 'Inactiva',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: (v['esta_activa'] as bool) ? AppColors.primary : AppColors.error),
          ),
        ),
      ]),
    );
  }
}
