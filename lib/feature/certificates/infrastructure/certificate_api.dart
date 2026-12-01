import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/certificates/domain/digital_certificate.dart';
import 'package:http/http.dart' as http;

class CertificateApi {
  final SessionManager sessionManager;
  final http.Client client;

  CertificateApi({required this.sessionManager, http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> _headers() {
    final token = sessionManager.current?.token ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<DigitalCertificate>> getVolunteerCertificates(
    int volunteerId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/certificados',
    );
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (response.statusCode == HttpStatus.ok) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => DigitalCertificate.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception(
      'Failed to load certificates (${response.statusCode})',
    );
  }

  Future<DigitalCertificate> verifyByHash(String hash) async {
    final cleanHash = hash.trim();
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/certificados/verificar/$cleanHash',
    );
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (response.statusCode == HttpStatus.ok) {
      return DigitalCertificate.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Certificate not found or invalid (${response.statusCode})');
  }

  Future<DigitalCertificate> issueCertificate({
    required int volunteerId,
    required int convocatoriaId,
    required int accreditedHours,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/certificados',
    );
    final response = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'convocatoriaId': convocatoriaId,
            'accreditedHours': accreditedHours,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception(
        'Failed to issue certificate (${response.statusCode})',
      );
    }

    return DigitalCertificate.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
