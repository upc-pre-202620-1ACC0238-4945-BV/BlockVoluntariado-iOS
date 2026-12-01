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

  Future<List<VolunteeringDto>> getVolunteering() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/volunteering/convocatorias');
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception('Failed to load volunteering (${response.statusCode})');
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
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/volunteering/convocatorias');
    final response = await client.post(
      uri,
      headers: _headers(),
      body: jsonEncode({
        'organizationId': organizationId,
        'title': title,
        'description': description,
        'causeType': causeType,
        'totalVacancies': totalVacancies,
        'startDate': startDate,
        'endDate': endDate,
        'startTime': startTime,
        'endTime': endTime,
        'addressLine': addressLine,
        'district': district,
        'latitude': latitude ?? -12.1041,
        'longitude': longitude ?? -76.9630,
      }),
    );

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception('Failed to create opportunity (${response.statusCode})');
    }

    final created = VolunteeringDto.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );

    final publishUri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/volunteering/convocatorias/${created.id}/publish',
    );
    final publishResp = await client.post(publishUri, headers: _headers());
    if (publishResp.statusCode == HttpStatus.ok) {
      return VolunteeringDto.fromJson(
        jsonDecode(publishResp.body) as Map<String, dynamic>,
      );
    }
    return created;
  }
}
