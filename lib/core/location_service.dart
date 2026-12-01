import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:block_voluntariado/core/api_config.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class GeoCoordinates {
  final double latitude;
  final double longitude;
  final bool isLiveGps;

  const GeoCoordinates({
    required this.latitude,
    required this.longitude,
    required this.isLiveGps,
  });
}

class DistanceCalculator {
  static const double _earthRadiusKm = 6371.0;

  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _toRadians(double deg) => deg * (math.pi / 180.0);
}

class LocationService {
  static const GeoCoordinates defaultLima = GeoCoordinates(
    latitude: -12.1041,
    longitude: -76.9630,
    isLiveGps: false,
  );

  Future<GeoCoordinates> getCurrentCoordinates() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return defaultLima;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return defaultLima;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
      return GeoCoordinates(
        latitude: pos.latitude,
        longitude: pos.longitude,
        isLiveGps: true,
      );
    } catch (_) {
      return defaultLima;
    }
  }
}

class NominatimPlace {
  final double latitude;
  final double longitude;
  final String displayName;

  const NominatimPlace({
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });
}

class NominatimGeocoder {
  final http.Client client;

  NominatimGeocoder({http.Client? client}) : client = client ?? http.Client();

  Future<NominatimPlace?> geocodeAddress(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.parse('${ApiConfig.nominatimBaseUrl}/search').replace(
      queryParameters: {
        'q': '$trimmed, Lima, Peru',
        'format': 'json',
        'limit': '1',
      },
    );

    final response = await client.get(
      uri,
      headers: const {'User-Agent': 'BlockVoluntariado-iOS/1.0 (UPC)'},
    );

    if (response.statusCode != HttpStatus.ok) return null;
    final list = jsonDecode(response.body) as List<dynamic>;
    if (list.isEmpty) return null;

    final first = list.first as Map<String, dynamic>;
    final lat = double.tryParse(first['lat']?.toString() ?? '');
    final lon = double.tryParse(first['lon']?.toString() ?? '');
    if (lat == null || lon == null) return null;

    return NominatimPlace(
      latitude: lat,
      longitude: lon,
      displayName: first['display_name']?.toString() ?? trimmed,
    );
  }
}
