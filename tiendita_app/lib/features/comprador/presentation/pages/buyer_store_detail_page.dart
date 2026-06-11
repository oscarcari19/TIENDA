import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/providers/cart_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/producto_model.dart';
import '../../../../data/models/vendedora_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';

final _storeProductosProvider =
    FutureProvider.autoDispose.family<List<ProductoModel>, String>((ref, vendedoraId) async {
  final res = await api.get('/productos',
      params: {'vendedora_id': vendedoraId, 'solo_activos': true});
  return (res.data as List)
      .map((j) => ProductoModel.fromJson(j as Map<String, dynamic>))
      .toList();
});

class BuyerStoreDetailPage extends ConsumerWidget {
  const BuyerStoreDetailPage({super.key, required this.vendedora});

  final VendedoraModel vendedora;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productosAsync = ref.watch(_storeProductosProvider(vendedora.id));
    final cartNotifier = ref.read(cartProvider.notifier);
    final cartItems = ref.watch(cartProvider);
    final cartCount = ref.watch(cartCountProvider);

    Future<void> onRefresh() async {
      ref.invalidate(_storeProductosProvider(vendedora.id));
      try {
        await ref.read(_storeProductosProvider(vendedora.id).future);
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: onRefresh,
        color: AppColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.gradientStart, AppColors.gradientEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                      child: Icon(Icons.storefront_rounded,
                          size: 64, color: Colors.white54)),
                ),
                title: Text(vendedora.nombreTienda ?? vendedora.nombreCompleto),
                titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      onPressed: () => Navigator.pop(context),
                    ),
                    if (cartCount > 0)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                              color: AppColors.error, shape: BoxShape.circle),
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            SliverToBoxAdapter(child: _StoreInfo(vendedora: vendedora)),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding, 16, AppSpacing.pagePadding, 10),
                child: Text(
                  'Productos disponibles',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
              ),
            ),
            productosAsync.when(
              loading: () => const SliverToBoxAdapter(child: AppLoading()),
              error: (e, _) =>
                  SliverToBoxAdapter(child: Center(child: Text('Error: $e'))),
              data: (productos) {
                if (productos.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: EmptyState(
                      title: 'Sin productos',
                      subtitle: 'Esta tienda no tiene productos activos',
                      icon: Icons.eco_outlined,
                    ),
                  );
                }
                return SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final p = productos[i];
                        final enCarrito = cartItems
                            .where((c) => c.productoId == p.id)
                            .fold(0, (s, c) => s + c.cantidad);
                        return _ProductoTile(
                          producto: p,
                          cantidad: enCarrito,
                          onAdd: () => _addToCart(context, ref, cartNotifier, p),
                          onRemove: () => cartNotifier.decreaseItem(p.id),
                        );
                      },
                      childCount: productos.length,
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
      bottomNavigationBar: cartCount > 0
          ? Container(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: SafeArea(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.button),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Ver carrito ($cartCount) · S/ ${cartNotifier.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  void _addToCart(
      BuildContext context, WidgetRef ref, CartNotifier notifier, ProductoModel p) {
    if (!notifier.canAddFromStore(vendedora.id)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('¿Cambiar tienda?'),
          content: const Text(
              'Tienes productos de otra tienda en el carrito. ¿Quieres empezar un nuevo pedido?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar')),
            TextButton(
              onPressed: () {
                notifier.clearCart();
                notifier.addItem(_buildCartItem(p));
                Navigator.pop(context);
              },
              child: const Text('Sí, cambiar',
                  style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      );
      return;
    }
    notifier.addItem(_buildCartItem(p));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${p.nombre} agregado al carrito'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  CartItem _buildCartItem(ProductoModel p) => CartItem(
        productoId: p.id,
        nombre: p.nombre,
        precio: p.precio,
        unidad: p.unidad,
        vendedoraId: vendedora.id,
        nombreTienda: vendedora.nombreTienda ?? vendedora.nombreCompleto,
        whatsappNumero: vendedora.whatsappNumero,
      );
}

class _StoreInfo extends StatelessWidget {
  const _StoreInfo({required this.vendedora});
  final VendedoraModel vendedora;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.pagePadding),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
              const SizedBox(width: 4),
              Text(vendedora.calificacionProm.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: vendedora.estaActiva
                      ? AppColors.primaryLight
                      : AppColors.borderLight,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  vendedora.estaActiva ? 'Abierto' : 'Cerrado',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: vendedora.estaActiva
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (vendedora.direccionTienda != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                  child: Text(vendedora.direccionTienda!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary))),
            ]),
          ],
          if (vendedora.horarioApertura != null && vendedora.horarioCierre != null) ...[
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.schedule_outlined,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                '${vendedora.horarioApertura} - ${vendedora.horarioCierre}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ]),
          ],
          if (vendedora.descripcionTienda != null) ...[
            const SizedBox(height: 6),
            Text(vendedora.descripcionTienda!,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class _ProductoTile extends StatelessWidget {
  const _ProductoTile(
      {required this.producto,
      required this.cantidad,
      required this.onAdd,
      required this.onRemove});
  final ProductoModel producto;
  final int cantidad;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 56,
              height: 56,
              color: AppColors.primaryLight,
              child: producto.fotoUrl != null
                  ? CachedNetworkImage(
                      imageUrl: '$baseUrl${producto.fotoUrl}',
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const Icon(Icons.eco_rounded,
                          color: AppColors.primary, size: 28),
                      errorWidget: (_, _, _) => const Icon(Icons.eco_rounded,
                          color: AppColors.primary, size: 28),
                    )
                  : const Icon(Icons.eco_rounded,
                      color: AppColors.primary, size: 28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(producto.nombre,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                if (producto.descripcion != null)
                  Text(
                    producto.descripcion!,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Text(
                  'S/ ${producto.precio.toStringAsFixed(2)} / ${producto.unidad}',
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          cantidad == 0
              ? GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 20),
                  ),
                )
              : Row(
                  children: [
                    GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                            color: AppColors.primaryLight, shape: BoxShape.circle),
                        child: const Icon(Icons.remove_rounded,
                            color: AppColors.primary, size: 16),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('$cantidad',
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}
