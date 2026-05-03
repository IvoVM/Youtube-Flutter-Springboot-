/// URLs y constantes de entorno para el backend Spring Boot.
///
/// En desarrollo puedes sobrescribir la base sin tocar código:
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`
/// (10.0.2.2 es el host de tu PC visto desde el emulador Android).
class Environment {
  Environment._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  /// Prefijo común de API (ajusta si tu controlador usa otro path).
  static const String apiPrefix = '/api';

  /// Ruta relativa a [apiBaseUrl][apiPrefix] (p. ej. para [Dio.options.baseUrl]).
  static const String registerPath = '/auth/register';

  static String get registerUrl => '$apiBaseUrl$apiPrefix$registerPath';
}
