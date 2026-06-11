class ProductoModel {
  const ProductoModel({
    required this.id,
    required this.vendedoraId,
    required this.nombre,
    required this.precio,
    required this.unidad,
    required this.estaActivo,
    required this.veceVendido,
    this.descripcion,
    this.categoriaId,
    this.fotoUrl,
    this.stockDisponible = 0,
    this.nombreCategoria,
    this.nombreTienda,
    this.nombreVendedora,
    this.whatsappNumero,
    this.estaActivaTienda,
  });

  final String id;
  final String vendedoraId;
  final String nombre;
  final double precio;
  final String unidad;
  final bool estaActivo;
  final int veceVendido;
  final String? descripcion;
  final String? categoriaId;
  final String? fotoUrl;
  final double stockDisponible;
  final String? nombreCategoria;
  final String? nombreTienda;
  final String? nombreVendedora;
  final String? whatsappNumero;
  final bool? estaActivaTienda;

  factory ProductoModel.fromJson(Map<String, dynamic> j) => ProductoModel(
        id: j['id'],
        vendedoraId: j['vendedora_id'],
        nombre: j['nombre'],
        precio: (j['precio'] as num).toDouble(),
        unidad: j['unidad'] ?? 'unidad',
        estaActivo: j['esta_activo'] ?? true,
        veceVendido: j['veces_vendido'] ?? 0,
        descripcion: j['descripcion'],
        categoriaId: j['categoria_id'],
        fotoUrl: j['foto_url'],
        stockDisponible: (j['stock_disponible'] as num?)?.toDouble() ?? 0,
        nombreCategoria: j['nombre_categoria'],
        nombreTienda: j['nombre_tienda'],
        nombreVendedora: j['nombre_vendedora'],
        whatsappNumero: j['whatsapp_numero'],
        estaActivaTienda: j['esta_activa_tienda'],
      );
}
