import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/discovery/infrastructure/volunteering_dto.dart';
import 'package:http/http.dart' as http;

class VolunteeringApi {
  final SessionManager sessionManager;
  final http.Client client;

  VolunteeringApi({required this.sessionManager, http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> _headers() {
    final token = sessionManager.current?.token ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  String _extractError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final msg = decoded['message'] ?? decoded['error'] ?? decoded['detail'];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          return '${msg.toString()} (${response.statusCode})';
        }
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  Future<List<VolunteeringDto>> getVolunteering() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/convocatorias');
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(_extractError(response, 'Failed to load volunteering'));
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => VolunteeringDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<VolunteeringDto> createAndPublishVolunteering({
    required int organizationId,
    required String title,
    required String description,
    required String causeType,
    required int totalVacancies,
    required String startDate,
    required String endDate,
    required String startTime,
    required String endTime,
    required String addressLine,
    required String district,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/convocatorias');
    final response = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            if (organizationId > 0) 'organizationId': organizationId,
            'title': title,
            'description': description,
            'causeType': causeType,
            'totalVacancies': totalVacancies,
            'horario': {
              'startDate': startDate,
              'endDate': endDate,
              'startTime': startTime,
              'endTime': endTime,
            },
            'ubicacion': {
              'district': district,
              'addressLine': addressLine,
              'latitude': latitude ?? -12.1041,
              'longitude': longitude ?? -76.9630,
            },
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception(_extractError(response, 'Failed to create opportunity'));
    }

    final created = VolunteeringDto.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );

    final publishUri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/${created.id}/publicar',
    );
    final publishResp = await client
        .patch(publishUri, headers: _headers())
        .timeout(const Duration(seconds: 30));
    if (publishResp.statusCode != HttpStatus.ok &&
        publishResp.statusCode != HttpStatus.created) {
      throw Exception(
        _extractError(publishResp, 'Failed to publish opportunity'),
      );
    }

    return VolunteeringDto.fromJson(
      jsonDecode(publishResp.body) as Map<String, dynamic>,
    );
  }

  Future<List<VolunteeringDto>> getOrganizationVolunteering(
    int organizationId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/organization/$organizationId',
    );
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        _extractError(response, 'Failed to load organization opportunities'),
      );
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => VolunteeringDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<VolunteeringDto> updateVolunteering({
    required int convocatoriaId,
    required String title,
    required String description,
    required String causeType,
    required int totalVacancies,
    required String startDate,
    required String endDate,
    required String startTime,
    required String endTime,
    required String addressLine,
    required String district,
    double? latitude,
    double? longitude,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/$convocatoriaId',
    );
    final response = await client
        .put(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'title': title,
            'description': description,
            'causeType': causeType,
            'totalVacancies': totalVacancies,
            'horario': {
              'startDate': startDate,
              'endDate': endDate,
              'startTime': startTime,
              'endTime': endTime,
            },
            'ubicacion': {
              'district': district,
              'addressLine': addressLine,
              'latitude': latitude ?? -12.1041,
              'longitude': longitude ?? -76.9630,
            },
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(_extractError(response, 'Failed to update opportunity'));
    }

    return VolunteeringDto.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<VolunteeringDto> publishVolunteering(int convocatoriaId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/$convocatoriaId/publicar',
    );
    final response = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        _extractError(response, 'Failed to publish opportunity'),
      );
    }

    return VolunteeringDto.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<VolunteeringDto> closeVolunteering(int convocatoriaId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/$convocatoriaId/cerrar',
    );
    final response = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(_extractError(response, 'Failed to close opportunity'));
    }

    return VolunteeringDto.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
