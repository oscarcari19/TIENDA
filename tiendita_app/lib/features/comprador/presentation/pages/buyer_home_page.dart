import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../data/models/vendedora_model.dart';
import '../../../../data/models/producto_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/section_title.dart';
import 'buyer_all_stores_page.dart';
import 'buyer_search_page.dart';
import 'buyer_store_detail_page.dart';

// Constante para activar polling periódico. En false por defecto para no cargar el VPS.
const _kEnableHomePolling = false;
const _kPollInterval = Duration(seconds: 60);

// Providers públicos — accesibles desde buyer_main_page.dart para invalidar al cambiar de tab
final buyerCategoriasProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await api.get('/categorias');
  return (res.data as List).cast<Map<String, dynamic>>();
});

final buyerTiendasProvider =
    FutureProvider.autoDispose.family<List<VendedoraModel>, ({double lat, double lng})>((ref, pos) async {
  final res = await api.get('/vendedoras/cercanas', params: {'lat': pos.lat, 'lng': pos.lng, 'radio': 50.0});
  return (res.data as List).map((j) => VendedoraModel.fromJson(j as Map<String, dynamic>)).toList();
});

final buyerProductosProvider =
    FutureProvider.autoDispose.family<List<ProductoModel>, String?>((ref, categoriaId) async {
  final params = <String, dynamic>{'solo_activos': true};
  if (categoriaId != null) params['categoria_id'] = categoriaId;
  final res = await api.get('/productos', params: params);
  return (res.data as List).map((j) => ProductoModel.fromJson(j as Map<String, dynamic>)).toList();
});

class BuyerHomePage extends HookConsumerWidget {
  const BuyerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final selectedCatId = useState<String?>(null);
    final posAsync = useState<({double lat, double lng})>((lat: punoLat, lng: punoLng));

    useEffect(() {
      getPunoLocation().then((pos) => posAsync.value = pos);
      return null;
    }, const []);

    // Polling ligero (desactivado por defecto — ver _kEnableHomePolling)
    useEffect(() {
      if (!_kEnableHomePolling) return null;
      final timer = Timer.periodic(_kPollInterval, (_) {
        ref.invalidate(buyerCategoriasProvider);
        ref.invalidate(buyerTiendasProvider);
        ref.invalidate(buyerProductosProvider);
      });
      return timer.cancel;
    }, const []);

    final categorias = ref.watch(buyerCategoriasProvider);
    final tiendas = ref.watch(buyerTiendasProvider(posAsync.value));
    final productos = ref.watch(buyerProductosProvider(selectedCatId.value));

    Future<void> onRefresh() async {
      ref.invalidate(buyerCategoriasProvider);
      ref.invalidate(buyerTiendasProvider);
      ref.invalidate(buyerProductosProvider);
      try {
        await Future.wait([
          ref.read(buyerCategoriasProvider.future),
          ref.read(buyerTiendasProvider(posAsync.value).future),
          ref.read(buyerProductosProvider(selectedCatId.value).future),
        ]);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh,
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _TopBar(nombre: auth.nombreCompleto ?? 'Cliente'),
              ),
              SliverToBoxAdapter(
                child: _SearchBar(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BuyerSearchPage()),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: categorias.when(
                  loading: () => const SizedBox(
                    height: 64,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    ),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (cats) => _CategoriesBar(
                    categories: cats,
                    selectedId: selectedCatId.value,
                    onSelect: (id) => selectedCatId.value = id,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: _PromoBanner()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding, AppSpacing.sectionGap, AppSpacing.pagePadding, 12),
                  child: SectionTitle(
                    title: 'Tiendas cercanas',
                    actionLabel: 'Ver todas',
                    onAction: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => BuyerAllStoresPage(initialPos: posAsync.value)),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: tiendas.when(
                  loading: () => const SizedBox(
                    height: 160,
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    ),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (stores) => stores.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                          child: Text(
                            'No hay tiendas cercanas',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                          ),
                        )
                      : _NearbyStores(tiendas: stores),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding, AppSpacing.sectionGap, AppSpacing.pagePadding, 12),
                  child: SectionTitle(
                    title: 'Productos destacados',
                    actionLabel: 'Ver todos',
                    onAction: () {},
                  ),
                ),
              ),
              productos.when(
                loading: () => const SliverToBoxAdapter(child: AppLoading()),
                error: (e, _) =>
                    SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
                data: (list) {
                  if (list.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: EmptyState(title: 'Sin productos', icon: Icons.eco_outlined),
                    );
                  }
                  return SliverPadding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) => _ProductCard(
                          producto: list[i],
                          onTap: () {
                            final vendedora = tiendas.value?.firstWhere(
                              (v) => v.id == list[i].vendedoraId,
                              orElse: () => VendedoraModel(
                                id: list[i].vendedoraId,
                                nombreCompleto: list[i].nombreVendedora ?? '',
                                celular: '',
                                correo: '',
                                whatsappNumero: list[i].whatsappNumero ?? '',
                                estaActiva: true,
                                calificacionProm: 0,
                                totalVentas: 0,
                                nombreTienda: list[i].nombreTienda,
                              ),
                            );
                            if (vendedora != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BuyerStoreDetailPage(vendedora: vendedora)),
                              );
                            }
                          },
                          onAdd: () => addToCartWithPrompt(
                            context,
                            ref.read(cartProvider.notifier),
                            CartItem(
                              productoId: list[i].id,
                              nombre: list[i].nombre,
                              precio: list[i].precio,
                              unidad: list[i].unidad,
                              vendedoraId: list[i].vendedoraId,
                              nombreTienda: list[i].nombreTienda ?? '',
                              whatsappNumero: list[i].whatsappNumero ?? '',
                            ),
                          ),
                        ),
                        childCount: list.length,
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.78,
                      ),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.nombre});
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final hora = DateTime.now().hour;
    final saludo =
        hora < 12 ? 'Buenos días' : hora < 18 ? 'Buenas tardes' : 'Buenas noches';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.lg, AppSpacing.pagePadding, AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.location_on_rounded, size: 16, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      'Puno, Perú',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$saludo, ${nombre.split(' ').first}!',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              nombre.isNotEmpty ? nombre.substring(0, 1).toUpperCase() : 'C',
              style: const TextStyle(
                  color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding, vertical: AppSpacing.sm),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          alignment: Alignment.centerLeft,
          decoration:
              BoxDecoration(color: AppColors.borderLight, borderRadius: AppRadius.input),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child:
                    Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
              ),
              Text(
                'Buscar productos, tiendas...',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesBar extends StatelessWidget {
  const _CategoriesBar(
      {required this.categories, required this.selectedId, required this.onSelect});
  final List<Map<String, dynamic>> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding, vertical: 6),
        itemCount: categories.length + 1,
        itemBuilder: (_, i) {
          final isAll = i == 0;
          final id = isAll ? null : categories[i - 1]['id'] as String;
          final label = isAll ? 'Todos' : categories[i - 1]['nombre'] as String;
          final emoji = isAll ? '' : (categories[i - 1]['emoji'] ?? '');
          final isSelected = selectedId == id;
          return GestureDetector(
            onTap: () => onSelect(id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: AppRadius.chip,
                border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: 0.5),
              ),
              child: Text(
                (emoji as String).isNotEmpty ? '$emoji $label' : label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pagePadding, vertical: 8),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.gradientStart, AppColors.gradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: AppRadius.card,
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius:
                          BorderRadius.circular(AppRadius.full),
                    ),
                    child: const Text(
                      'Delivery GRATIS',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Productos frescos\ndirectos del mercado',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.3),
                  ),
                ],
              ),
            ),
            const Icon(Icons.local_grocery_store_rounded,
                color: Colors.white54, size: 48),
          ],
        ),
      ),
    );
  }
}

class _NearbyStores extends StatelessWidget {
  const _NearbyStores({required this.tiendas});
  final List<VendedoraModel> tiendas;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
        itemCount: tiendas.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: _StoreCard(
            vendedora: tiendas[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BuyerStoreDetailPage(vendedora: tiendas[i])),
            ),
          ),
        ),
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({required this.vendedora, required this.onTap});
  final VendedoraModel vendedora;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.card,
      child: SizedBox(
        width: 190,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 80,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.7),
                    AppColors.secondary.withValues(alpha: 0.5),
                  ],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.lg),
                  topRight: Radius.circular(AppRadius.lg),
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                      child: Icon(Icons.storefront_rounded,
                          color: Colors.white, size: 34)),
                  if (!vendedora.estaActiva)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.4),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(AppRadius.lg),
                          topRight: Radius.circular(AppRadius.lg),
                        ),
                      ),
                      child: const Center(
                        child: Text('Cerrado',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vendedora.nombreTienda ?? vendedora.nombreCompleto,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 13, color: AppColors.warning),
                      const SizedBox(width: 3),
                      Text(
                        vendedora.calificacionProm.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      if (vendedora.distanciaKm != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '${vendedora.distanciaKm!.toStringAsFixed(1)} km',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.producto, required this.onTap, required this.onAdd});
  final ProductoModel producto;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
              ),
              child: Container(
                width: double.infinity,
                color: AppColors.primaryLight,
                child: producto.fotoUrl != null
                    ? CachedNetworkImage(
                        imageUrl: '$baseUrl${producto.fotoUrl}',
                        fit: BoxFit.cover,
                        placeholder: (_, _) => const Center(
                            child: Icon(Icons.eco_rounded,
                                size: 52, color: AppColors.primary)),
                        errorWidget: (_, _, _) => const Center(
                            child: Icon(Icons.eco_rounded,
                                size: 52, color: AppColors.primary)),
                      )
                    : const Icon(Icons.eco_rounded,
                        size: 52, color: AppColors.primary),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(producto.nombreTienda ?? '',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'S/ ${producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary),
                        ),
                        Text(
                          'por ${producto.unidad}',
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
