import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_colors.dart';

class CartItem {
  CartItem({
    required this.productoId,
    required this.nombre,
    required this.precio,
    required this.unidad,
    required this.vendedoraId,
    required this.nombreTienda,
    required this.whatsappNumero,
    this.cantidad = 1,
  });

  final String productoId;
  final String nombre;
  final double precio;
  final String unidad;
  final String vendedoraId;
  final String nombreTienda;
  final String whatsappNumero;
  int cantidad;

  CartItem copyWith({int? cantidad}) => CartItem(
        productoId: productoId,
        nombre: nombre,
        precio: precio,
        unidad: unidad,
        vendedoraId: vendedoraId,
        nombreTienda: nombreTienda,
        whatsappNumero: whatsappNumero,
        cantidad: cantidad ?? this.cantidad,
      );
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  String? get vendedoraId => state.isEmpty ? null : state.first.vendedoraId;

  int get totalItems => state.fold(0, (s, i) => s + i.cantidad);

  double get total => state.fold(0.0, (s, i) => s + i.precio * i.cantidad);

  bool canAddFromStore(String vid) => state.isEmpty || state.first.vendedoraId == vid;

  void addItem(CartItem item) {
    final idx = state.indexWhere((e) => e.productoId == item.productoId);
    if (idx >= 0) {
      final updated = List<CartItem>.from(state);
      updated[idx] = updated[idx].copyWith(cantidad: updated[idx].cantidad + 1);
      state = updated;
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String productoId) {
    state = state.where((e) => e.productoId != productoId).toList();
  }

  void decreaseItem(String productoId) {
    final idx = state.indexWhere((e) => e.productoId == productoId);
    if (idx < 0) return;
    if (state[idx].cantidad <= 1) {
      removeItem(productoId);
    } else {
      final updated = List<CartItem>.from(state);
      updated[idx] = updated[idx].copyWith(cantidad: updated[idx].cantidad - 1);
      state = updated;
    }
  }

  void clearCart() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (_) => CartNotifier(),
);

final cartCountProvider = Provider<int>((ref) {
  return ref.watch(cartProvider.notifier).totalItems;
});

Future<void> addToCartWithPrompt(
  BuildContext context,
  CartNotifier notifier,
  CartItem item,
) async {
  if (!notifier.canAddFromStore(item.vendedoraId)) {
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Cambiar tienda?'),
        content: const Text(
            'Tienes productos de otra tienda en el carrito. ¿Quieres empezar un nuevo pedido?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              notifier.clearCart();
              notifier.addItem(item);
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
  notifier.addItem(item);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${item.nombre} agregado al carrito'),
      backgroundColor: AppColors.primary,
      duration: const Duration(seconds: 1),
    ),
  );
}
