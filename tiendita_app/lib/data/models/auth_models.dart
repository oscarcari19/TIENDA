class TokenResponse {
  const TokenResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.rol,
    required this.usuarioId,
    required this.nombreCompleto,
  });

  final String accessToken;
  final String refreshToken;
  final String rol;
  final String usuarioId;
  final String nombreCompleto;

  factory TokenResponse.fromJson(Map<String, dynamic> j) => TokenResponse(
        accessToken: j['access_token'],
        refreshToken: j['refresh_token'],
        rol: j['rol'],
        usuarioId: j['usuario_id'],
        nombreCompleto: j['nombre_completo'],
      );
}
