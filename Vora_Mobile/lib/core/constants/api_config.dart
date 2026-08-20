/// Backend base URL resolution.
///
/// The Spring Boot server (spec §6) is assumed to run on your dev machine at
/// port 8080. Which "host" reaches your dev machine depends on where the app
/// runs:
///   - Android emulator  -> 10.0.2.2   (the emulator's alias for the host machine)
///   - iOS simulator     -> localhost / 127.0.0.1 (simulator shares the host's network)
///   - Physical device   -> your machine's LAN IP (e.g. 192.168.1.42), and the
///                          device must be on the same Wi-Fi network.
///
/// Override at build/run time without touching this file, e.g.:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.42:8080/api
abstract final class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static const String _androidEmulatorDefault = 'http://10.0.2.2:8080/api';

  /// Resolved base URL used by [DioClient].
  static String get baseUrl =>
      _override.isNotEmpty ? _override : _androidEmulatorDefault;

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  /// Real-time trip polling interval per spec §6.4 (2.5s).
  static const Duration tripPollInterval = Duration(milliseconds: 2500);
}
