abstract final class AppConfig {
  static const apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
  static const timeout = Duration(seconds: 12);
  static const syncEvery = Duration(minutes: 1);
  static const offlineDays = 7;
  static const shortCode = '8080';
  static const radiusKm = 5;
  static const defaultLat = -1.9497;
  static const defaultLng = 30.1265;
}
