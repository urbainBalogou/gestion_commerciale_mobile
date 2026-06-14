class AppConfig {
  static const appName = 'Commerce Mobile';
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.79:8000/api/mobile/v1',
  );
}
