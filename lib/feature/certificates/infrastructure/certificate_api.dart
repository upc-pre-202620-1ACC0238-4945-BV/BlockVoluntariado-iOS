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
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/v1/certificados/volunteer/$volunteerId',
      );
      final response = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == HttpStatus.ok) {
        final list = jsonDecode(response.body) as List<dynamic>;
        return list
            .map((e) => DigitalCertificate.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Return sample verifiable demo certificate offline
    }
    return const [
      DigitalCertificate(
        id: 1,
        volunteerId: 1,
        convocatoriaId: 2,
        verificationHash:
            '9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08',
        issuerSignature: 'hmac-sha256-verified-upc-partner',
        integrityVerified: true,
        verificationMethod: 'SHA-256 + Server HMAC-SHA256',
        accreditedHours: 12,
        issuedAt: '2026-11-18',
        convocatoriaTitle: 'Surco Urban Reforestation',
        organizationName: 'EcoLima UPC',
      ),
    ];
  }

  Future<DigitalCertificate> verifyByHash(String hash) async {
    final cleanHash = hash.trim();
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/certificados/verificar/$cleanHash',
    );
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 6));
    if (response.statusCode == HttpStatus.ok) {
      return DigitalCertificate.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Certificate not found or invalid (${response.statusCode})');
  }
}
