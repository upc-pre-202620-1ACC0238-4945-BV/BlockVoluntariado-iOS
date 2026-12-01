/// Central API configuration.
/// On the main deployment branch, [baseUrl] reads from `--dart-define=API_BASE_URL=...`
/// (update defaultValue with the Render backend URL once deployed).
class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://YOUR_RENDER_SERVICE.onrender.com/api',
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
