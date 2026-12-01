/// Central API configuration.
/// Update [baseUrl] with your deployed Azure backend URL before release.
class ApiConfig {
  static const String baseUrl = 'http://localhost:8080/api';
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
