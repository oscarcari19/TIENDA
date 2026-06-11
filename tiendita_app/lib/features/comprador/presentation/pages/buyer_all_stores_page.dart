import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../data/models/vendedora_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';
import 'buyer_store_detail_page.dart';

final _allStoresProvider =
    FutureProvider.autoDispose.family<List<VendedoraModel>, ({double lat, double lng})>(
        (ref, pos) async {
  final res = await api.get('/vendedoras/todas',
      params: {'lat': pos.lat, 'lng': pos.lng});
  return (res.data as List)
      .map((j) => VendedoraModel.fromJson(j as Map<String, dynamic>))
      .toList();
});

class BuyerAllStoresPage extends HookConsumerWidget {
  const BuyerAllStoresPage({super.key, required this.initialPos});

  final ({double lat, double lng}) initialPos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = useState(initialPos);
    final search = useState('');

    useEffect(() {
      getPunoLocation().then((p) => pos.value = p);
      return null;
    }, const []);

    final tiendasAsync = ref.watch(_allStoresProvider(pos.value));

    Future<void> onRefresh() async {
      ref.invalidate(_allStoresProvider(pos.value));
      try {
        await ref.read(_allStoresProvider(pos.value).future);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Todas las tiendas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Container(
              height: 46,
              decoration:
                  BoxDecoration(color: AppColors.borderLight, borderRadius: AppRadius.input),
              child: TextField(
                onChanged: (v) => search.value = v,
                decoration: const InputDecoration(
                  hintText: 'Buscar tienda...',
                  prefixIcon:
                      Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              color: AppColors.primary,
              child: tiendasAsync.when(
                loading: () => const AppLoading(),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (tiendas) {
                  final filtered = search.value.isEmpty
                      ? tiendas
                      : tiendas.where((t) {
                          final q = search.value.toLowerCase();
                          return (t.nombreTienda ?? t.nombreCompleto).toLowerCase().contains(q) ||
                              (t.descripcionTienda ?? '').toLowerCase().contains(q);
                        }).toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      children: const [
                        EmptyState(
                          title: 'Sin tiendas',
                          subtitle: 'No se encontraron tiendas en esta zona',
                          icon: Icons.storefront_outlined,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => _StoreTile(
                      vendedora: filtered[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => BuyerStoreDetailPage(vendedora: filtered[i])),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreTile extends StatelessWidget {
  const _StoreTile({required this.vendedora, required this.onTap});
  final VendedoraModel vendedora;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.gradientStart, AppColors.gradientEnd]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendedora.nombreTienda ?? vendedora.nombreCompleto,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  if (vendedora.descripcionTienda != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      vendedora.descripcionTienda!,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 14, color: AppColors.warning),
                      const SizedBox(width: 3),
                      Text(
                        vendedora.calificacionProm.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      if (vendedora.distanciaKm != null) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.place_outlined,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 2),
                        Text(
                          '${vendedora.distanciaKm!.toStringAsFixed(1)} km',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                      const SizedBox(width: 8),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: vendedora.estaActiva
                              ? AppColors.primaryLight
                              : AppColors.borderLight,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          vendedora.estaActiva ? 'Abierto' : 'Cerrado',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: vendedora.estaActiva
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
