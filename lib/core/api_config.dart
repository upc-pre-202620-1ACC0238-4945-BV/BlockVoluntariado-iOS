/// Central API configuration.
/// On the main deployment branch, [baseUrl] defaults to the Render production backend
/// and can still be overridden at build time via `--dart-define=API_BASE_URL=...`.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://blockvoluntariado-api.onrender.com/api',
  );
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';

  static String osmStaticMapUrl({
    required double latitude,
    required double longitude,
    int zoom = 15,
  }) {
    return 'https://staticmap.openstreetmap.de/staticmap.php'
        '?center=$latitude,$longitude&zoom=$zoom&size=600x260'
        '&markers=$latitude,$longitude,ol-marker';
  }
}
