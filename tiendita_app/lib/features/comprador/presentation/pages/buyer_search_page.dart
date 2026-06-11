import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../data/models/producto_model.dart';
import '../../../../data/models/vendedora_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import 'buyer_store_detail_page.dart';

final _searchProductosProvider = FutureProvider.family.autoDispose<List<ProductoModel>, String>((ref, query) async {
  if (query.trim().length < 2) return [];
  final res = await api.get('/productos', params: {'buscar': query.trim(), 'solo_activos': true});
  return (res.data as List).map((j) => ProductoModel.fromJson(j)).toList();
});

final _searchTiendasProvider = FutureProvider.family.autoDispose<List<VendedoraModel>, ({double lat, double lng})>((ref, pos) async {
  final res = await api.get('/vendedoras/todas', params: {'lat': pos.lat, 'lng': pos.lng});
  return (res.data as List).map((j) => VendedoraModel.fromJson(j)).toList();
});

class BuyerSearchPage extends HookConsumerWidget {
  const BuyerSearchPage({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = useTextEditingController(text: initialQuery);
    final query = useState(initialQuery);
    final pos = useState<({double lat, double lng})>((lat: punoLat, lng: punoLng));

    useEffect(() {
      getPunoLocation().then((p) => pos.value = p);
      return null;
    }, const []);

    useListenable(ctrl);

    final productosAsync = ref.watch(_searchProductosProvider(query.value));
    final tiendasAsync = ref.watch(_searchTiendasProvider(pos.value));

    final tiendasFiltradas = tiendasAsync.valueOrNull?.where((t) {
          final q = query.value.toLowerCase();
          if (q.length < 2) return false;
          return (t.nombreTienda ?? t.nombreCompleto).toLowerCase().contains(q) ||
              (t.descripcionTienda ?? '').toLowerCase().contains(q);
        }).toList() ??
        [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: ctrl,
          autofocus: true,
          onChanged: (v) => query.value = v,
          decoration: InputDecoration(
            hintText: 'Buscar productos, tiendas...',
            hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
            suffixIcon: ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, color: AppColors.textSecondary, size: 20),
                    onPressed: () {
                      ctrl.clear();
                      query.value = '';
                    },
                  )
                : null,
          ),
        ),
      ),
      body: query.value.length < 2
          ? _EmptySearch()
          : productosAsync.when(
              loading: () => const AppLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (productos) {
                final hayResultados = productos.isNotEmpty || tiendasFiltradas.isNotEmpty;
                if (!hayResultados) {
                  return _NoResults(query: query.value);
                }
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  children: [
                    if (tiendasFiltradas.isNotEmpty) ...[
                      _SectionHeader(title: 'Tiendas', count: tiendasFiltradas.length),
                      const SizedBox(height: 8),
                      ...tiendasFiltradas.map((t) => _StoreTile(
                            vendedora: t,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BuyerStoreDetailPage(vendedora: t))),
                          )),
                      const SizedBox(height: 16),
                    ],
                    if (productos.isNotEmpty) ...[
                      _SectionHeader(title: 'Productos', count: productos.length),
                      const SizedBox(height: 8),
                      ...productos.map((p) => _ProductTile(
                            producto: p,
                            onTap: () {
                              final vendedora = VendedoraModel(
                                id: p.vendedoraId,
                                nombreCompleto: p.nombreVendedora ?? '',
                                celular: '',
                                correo: '',
                                whatsappNumero: '',
                                estaActiva: true,
                                calificacionProm: 0,
                                totalVentas: 0,
                                nombreTienda: p.nombreTienda,
                              );
                              Navigator.push(context, MaterialPageRoute(builder: (_) => BuyerStoreDetailPage(vendedora: vendedora)));
                            },
                          )),
                    ],
                  ],
                );
              },
            ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48, horizontal: AppSpacing.pagePadding),
      child: Column(
        children: [
          Icon(Icons.search_rounded, size: 64, color: AppColors.border),
          SizedBox(height: 16),
          Text('Escribe para buscar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          SizedBox(height: 6),
          Text('Prueba con: tomate, papa, verduras...', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: AppSpacing.pagePadding),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 64, color: AppColors.border),
          const SizedBox(height: 16),
          Text('Sin resultados para "$query"', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          const Text('Intenta con otro término', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(AppRadius.full)),
          child: Text('$count', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
        ),
      ],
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
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.gradientStart, AppColors.gradientEnd]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendedora.nombreTienda ?? vendedora.nombreCompleto, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Row(children: [
                    const Icon(Icons.star_rounded, size: 12, color: AppColors.warning),
                    const SizedBox(width: 3),
                    Text(vendedora.calificacionProm.toStringAsFixed(1), style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    if (vendedora.distanciaKm != null) ...[
                      const SizedBox(width: 8),
                      Text('${vendedora.distanciaKm!.toStringAsFixed(1)} km', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ]),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.producto, required this.onTap});
  final ProductoModel producto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.card, border: Border.all(color: AppColors.border, width: 0.5)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 50,
                height: 50,
                color: AppColors.primaryLight,
                child: producto.fotoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: '$baseUrl${producto.fotoUrl}',
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const Icon(Icons.eco_rounded, color: AppColors.primary, size: 24),
                        errorWidget: (_, _, _) => const Icon(Icons.eco_rounded, color: AppColors.primary, size: 24),
                      )
                    : const Icon(Icons.eco_rounded, color: AppColors.primary, size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(producto.nombre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text(producto.nombreTienda ?? '', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('S/ ${producto.precio.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                Text('por ${producto.unidad}', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
