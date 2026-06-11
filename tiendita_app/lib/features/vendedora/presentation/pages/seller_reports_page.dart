import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';

class SellerReportsPage extends HookWidget {
  const SellerReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reporte = useFuture(useMemoized(() async {
      final res = await api.get('/vendedoras/reportes');
      return res.data as Map<String, dynamic>;
    }));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Reportes del día')),
      body: reporte.connectionState == ConnectionState.waiting
          ? const AppLoading()
          : reporte.hasError
              ? Center(child: Text('Error: ${reporte.error}'))
              : _Body(data: reporte.data!),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final top = (data['top_productos'] as List?) ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BigKpi(label: 'Ventas del día', value: 'S/ ${(data['ventas_hoy'] as num).toStringAsFixed(2)}', icon: Icons.trending_up_rounded, color: AppColors.primary),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _SmallKpi(label: 'Pedidos hoy', value: '${data['pedidos_hoy']}', icon: Icons.receipt_long_rounded, color: const Color(0xFF3B82F6))),
            const SizedBox(width: 12),
            Expanded(child: _SmallKpi(label: 'Pendientes', value: '${data['pedidos_pendientes']}', icon: Icons.hourglass_empty_rounded, color: AppColors.warning)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _SmallKpi(label: 'Productos activos', value: '${data['productos_activos']}', icon: Icons.storefront_rounded, color: const Color(0xFF8B5CF6))),
            const SizedBox(width: 12),
            Expanded(child: _SmallKpi(label: 'Calificación', value: '${data['calificacion_prom']} ★', icon: Icons.star_rounded, color: AppColors.warning)),
          ]),
          const SizedBox(height: 24),
          const Text('Productos más vendidos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          if (top.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
              child: const Center(child: Text('Sin datos aún', style: TextStyle(color: AppColors.textSecondary))),
            )
          else
            ...List.generate(top.length, (i) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
              child: Row(children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                  child: Center(child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 12))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(top[i]['nombre'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                Text('${top[i]['veces_vendido']} vendidos', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
            )),
        ],
      ),
    );
  }
}

class _BigKpi extends StatelessWidget {
  const _BigKpi({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
        borderRadius: AppRadius.card,
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.85))),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
        ])),
        Icon(icon, size: 48, color: Colors.white.withValues(alpha: 0.3)),
      ]),
    );
  }
}

class _SmallKpi extends StatelessWidget {
  const _SmallKpi({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ]),
    );
  }
}
