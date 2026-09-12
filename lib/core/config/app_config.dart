class AppConfig {
  static const appName = 'Commerce Mobile';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://gestioncommerciale-production.up.railway.app/api/mobile/v1',
  );
}
