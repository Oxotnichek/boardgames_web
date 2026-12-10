/// Адрес API задаётся при сборке:
/// `flutter build web --dart-define=API_BASE_URL=https://example.com/api`
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8080/api',
);

/// Локальный каталог + auth без HTTP (для GitHub Pages / HTTPS без бэкенда).
/// `flutter build web --dart-define=DEMO_MODE=true`
const demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
