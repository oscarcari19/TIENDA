class NotificacionModel {
  const NotificacionModel({
    required this.id,
    required this.titulo,
    required this.cuerpo,
    required this.leida,
    required this.creadoEn,
    this.usuarioId,
    this.rol,
  });

  final String id;
  final String titulo;
  final String cuerpo;
  final bool leida;
  final DateTime creadoEn;
  final String? usuarioId;
  final String? rol;

  factory NotificacionModel.fromJson(Map<String, dynamic> j) => NotificacionModel(
        id: j['id'],
        titulo: j['titulo'],
        cuerpo: j['cuerpo'],
        leida: j['leida'] ?? false,
        creadoEn: DateTime.parse(j['creado_en']),
        usuarioId: j['usuario_id'],
        rol: j['rol'],
      );
}
