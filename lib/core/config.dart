/// Адрес API задаётся при сборке:
/// `flutter build web --dart-define=API_BASE_URL=https://example.com/api`
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080/api',
);
