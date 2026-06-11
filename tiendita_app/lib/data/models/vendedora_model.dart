class VendedoraModel {
  const VendedoraModel({
    required this.id,
    required this.nombreCompleto,
    required this.celular,
    required this.correo,
    required this.whatsappNumero,
    required this.estaActiva,
    required this.calificacionProm,
    required this.totalVentas,
    this.fotoPerfil,
    this.nombreTienda,
    this.descripcionTienda,
    this.direccionTienda,
    this.latitud,
    this.longitud,
    this.horarioApertura,
    this.horarioCierre,
    this.distanciaKm,
    this.totalProductos = 0,
  });

  final String id;
  final String nombreCompleto;
  final String celular;
  final String correo;
  final String whatsappNumero;
  final bool estaActiva;
  final double calificacionProm;
  final double totalVentas;
  final String? fotoPerfil;
  final String? nombreTienda;
  final String? descripcionTienda;
  final String? direccionTienda;
  final double? latitud;
  final double? longitud;
  final String? horarioApertura;
  final String? horarioCierre;
  final double? distanciaKm;
  final int totalProductos;

  factory VendedoraModel.fromJson(Map<String, dynamic> j) => VendedoraModel(
        id: j['id'],
        nombreCompleto: j['nombre_completo'],
        celular: j['celular'] ?? '',
        correo: j['correo'] ?? '',
        whatsappNumero: j['whatsapp_numero'] ?? '',
        estaActiva: j['esta_activa'] ?? true,
        calificacionProm: (j['calificacion_prom'] as num?)?.toDouble() ?? 0.0,
        totalVentas: (j['total_ventas'] as num?)?.toDouble() ?? 0.0,
        fotoPerfil: j['foto_perfil'],
        nombreTienda: j['nombre_tienda'],
        descripcionTienda: j['descripcion_tienda'],
        direccionTienda: j['direccion_tienda'],
        latitud: (j['latitud'] as num?)?.toDouble(),
        longitud: (j['longitud'] as num?)?.toDouble(),
        horarioApertura: j['horario_apertura'],
        horarioCierre: j['horario_cierre'],
        distanciaKm: (j['distancia_km'] as num?)?.toDouble(),
        totalProductos: j['total_productos'] ?? 0,
      );
}
