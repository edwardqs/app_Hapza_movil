class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://johann-dev.runasp.net/api/v1/web';

  static const String login = '$baseUrl/auth/login';
  static const String dataInit = '$baseUrl/auth/data-init';
  static const String logout = '$baseUrl/auth/logout';

  static String getFases(String unidadMineraId) =>
      '$baseUrl/$unidadMineraId/fase';
  static String getNiveles(String unidadMineraId, String faseId) =>
      '$baseUrl/$unidadMineraId/$faseId/nivel';
  static String getMallas(
    String unidadMineraId,
    String faseId,
    String nivelId,
  ) => '$baseUrl/$unidadMineraId/$faseId/$nivelId/malla-perforacion';

  static String getTaladros(
    String unidadMineraId,
    String faseId,
    String nivelId,
    String mallaId,
  ) =>
      '$baseUrl/$unidadMineraId/$faseId/$nivelId/malla-perforacion/$mallaId/taladros';
}
