import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/producto_model.dart';
import '../../../../data/remote/api_client.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/empty_state.dart';
import 'add_product_page.dart';

final _productosVendedoraProvider = FutureProvider.autoDispose<List<ProductoModel>>((ref) async {
  final usuarioId = ref.read(authProvider).usuarioId;
  if (usuarioId == null) return [];
  final res = await api.get('/productos', params: {'vendedora_id': usuarioId, 'solo_activos': false});
  return (res.data as List).map((j) => ProductoModel.fromJson(j)).toList();
});

class SellerProductsPage extends HookConsumerWidget {
  const SellerProductsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productos = ref.watch(_productosVendedoraProvider);
    final search = useState('');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mis productos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductPage()));
              ref.invalidate(_productosVendedoraProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Container(
              height: 44,
              decoration: BoxDecoration(color: AppColors.borderLight, borderRadius: AppRadius.input),
              child: TextField(
                onChanged: (v) => search.value = v,
                decoration: const InputDecoration(
                  hintText: 'Buscar producto...',
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Expanded(
            child: productos.when(
              loading: () => const AppLoading(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) {
                final filtered = search.value.isEmpty
                    ? list
                    : list.where((p) => p.nombre.toLowerCase().contains(search.value.toLowerCase())).toList();
                if (filtered.isEmpty) {
                  return EmptyState(
                    title: 'Sin productos',
                    subtitle: 'Agrega tu primer producto',
                    icon: Icons.storefront_outlined,
                    actionLabel: 'Agregar producto',
                    onAction: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductPage()));
                      ref.invalidate(_productosVendedoraProvider);
                    },
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _ProductTile(
                    producto: filtered[i],
                    onToggle: () async {
                      await api.put('/productos/${filtered[i].id}', data: {'esta_activo': !filtered[i].estaActivo});
                      ref.invalidate(_productosVendedoraProvider);
                    },
                    onEdit: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductPage(producto: filtered[i])));
                      ref.invalidate(_productosVendedoraProvider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddProductPage()));
          ref.invalidate(_productosVendedoraProvider);
        },
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Agregar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.producto, required this.onToggle, required this.onEdit});

  final ProductoModel producto;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: _ProductThumb(fotoUrl: producto.fotoUrl, activo: producto.estaActivo),
        title: Text(
          producto.nombre,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: producto.estaActivo ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          'S/ ${producto.precio.toStringAsFixed(2)} × ${producto.unidad}  ·  Stock: ${producto.stockDisponible.toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: producto.estaActivo ? AppColors.primaryLight : AppColors.borderLight,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                producto.estaActivo ? 'Activo' : 'Inactivo',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: producto.estaActivo ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: onEdit,
                  child: const Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 8), Text('Editar')]),
                ),
                PopupMenuItem(
                  onTap: onToggle,
                  child: Row(children: [
                    Icon(producto.estaActivo ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                    const SizedBox(width: 8),
                    Text(producto.estaActivo ? 'Desactivar' : 'Activar'),
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  const _ProductThumb({required this.fotoUrl, required this.activo});
  final String? fotoUrl;
  final bool activo;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 48,
        color: activo ? AppColors.primaryLight : AppColors.borderLight,
        child: fotoUrl != null
            ? CachedNetworkImage(
                imageUrl: '$baseUrl$fotoUrl',
                fit: BoxFit.cover,
                placeholder: (_, _) => const Icon(Icons.eco_rounded, color: AppColors.primary, size: 24),
                errorWidget: (_, _, _) => Icon(Icons.eco_rounded, color: activo ? AppColors.primary : AppColors.textSecondary, size: 24),
              )
            : Icon(Icons.eco_rounded, color: activo ? AppColors.primary : AppColors.textSecondary, size: 24),
      ),
    );
  }
}
