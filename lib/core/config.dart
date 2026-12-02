/// Configuración fija en compilación. Se cambia con --dart-define=API_BASE=...
class AppConfig {
  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://api-passc.neiath.com',
  );
}