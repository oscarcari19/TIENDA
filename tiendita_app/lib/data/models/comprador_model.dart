class CompradorModel {
  const CompradorModel({
    required this.id,
    required this.nombreCompleto,
    required this.celular,
    required this.estaActivo,
    required this.totalPedidos,
    this.correo,
    this.fotoPerfil,
    this.direccionDefault,
    this.referenciaDefault,
    this.whatsappNumero,
    this.latitud,
    this.longitud,
  });

  final String id;
  final String nombreCompleto;
  final String celular;
  final bool estaActivo;
  final int totalPedidos;
  final String? correo;
  final String? fotoPerfil;
  final String? direccionDefault;
  final String? referenciaDefault;
  final String? whatsappNumero;
  final double? latitud;
  final double? longitud;

  factory CompradorModel.fromJson(Map<String, dynamic> j) => CompradorModel(
        id: j['id'],
        nombreCompleto: j['nombre_completo'],
        celular: j['celular'],
        estaActivo: j['esta_activo'] ?? true,
        totalPedidos: j['total_pedidos'] ?? 0,
        correo: j['correo'],
        fotoPerfil: j['foto_perfil'],
        direccionDefault: j['direccion_default'],
        referenciaDefault: j['referencia_default'],
        whatsappNumero: j['whatsapp_numero'],
        latitud: (j['latitud'] as num?)?.toDouble(),
        longitud: (j['longitud'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toUpdateJson() => {
        'nombre_completo': nombreCompleto,
        if (correo != null) 'correo': correo,
        if (direccionDefault != null) 'direccion_default': direccionDefault,
        if (referenciaDefault != null) 'referencia_default': referenciaDefault,
        if (whatsappNumero != null) 'whatsapp_numero': whatsappNumero,
      };
}
