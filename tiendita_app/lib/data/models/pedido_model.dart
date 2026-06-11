class DetallePedidoModel {
  const DetallePedidoModel({
    required this.id,
    required this.nombreProducto,
    required this.precioUnitario,
    required this.cantidad,
    required this.subtotal,
    this.productoId,
  });

  final String id;
  final String nombreProducto;
  final double precioUnitario;
  final double cantidad;
  final double subtotal;
  final String? productoId;

  factory DetallePedidoModel.fromJson(Map<String, dynamic> j) => DetallePedidoModel(
        id: j['id'],
        nombreProducto: j['nombre_producto'],
        precioUnitario: (j['precio_unitario'] as num).toDouble(),
        cantidad: (j['cantidad'] as num).toDouble(),
        subtotal: (j['subtotal'] as num).toDouble(),
        productoId: j['producto_id'],
      );
}

class PedidoModel {
  const PedidoModel({
    required this.id,
    required this.numeroPedido,
    required this.compradorId,
    required this.vendedoraId,
    required this.estado,
    required this.metodoPago,
    required this.total,
    required this.creadoEn,
    required this.detalles,
    this.direccionEntrega,
    this.referencia,
    this.fechaEntregaProg,
    this.horaInicio,
    this.horaFin,
    this.repartidorNombre,
    this.notas,
    this.calificacion,
    this.nombreComprador,
    this.nombreVendedora,
    this.nombreTienda,
  });

  final String id;
  final String numeroPedido;
  final String compradorId;
  final String vendedoraId;
  final String estado;
  final String metodoPago;
  final double total;
  final DateTime creadoEn;
  final List<DetallePedidoModel> detalles;
  final String? direccionEntrega;
  final String? referencia;
  final String? fechaEntregaProg;
  final String? horaInicio;
  final String? horaFin;
  final String? repartidorNombre;
  final String? notas;
  final int? calificacion;
  final String? nombreComprador;
  final String? nombreVendedora;
  final String? nombreTienda;

  factory PedidoModel.fromJson(Map<String, dynamic> j) => PedidoModel(
        id: j['id'],
        numeroPedido: j['numero_pedido'],
        compradorId: j['comprador_id'],
        vendedoraId: j['vendedora_id'],
        estado: j['estado'],
        metodoPago: j['metodo_pago'],
        total: (j['total'] as num).toDouble(),
        creadoEn: DateTime.parse(j['creado_en']),
        detalles: (j['detalles'] as List? ?? []).map((d) => DetallePedidoModel.fromJson(d)).toList(),
        direccionEntrega: j['direccion_entrega'],
        referencia: j['referencia'],
        fechaEntregaProg: j['fecha_entrega_prog'],
        horaInicio: j['hora_inicio'],
        horaFin: j['hora_fin'],
        repartidorNombre: j['repartidor_nombre'],
        notas: j['notas'],
        calificacion: j['calificacion'],
        nombreComprador: j['nombre_comprador'],
        nombreVendedora: j['nombre_vendedora'],
        nombreTienda: j['nombre_tienda'],
      );
}
