import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:http/http.dart' as http;

class ReviewItem {
  final int id;
  final int evaluadorId;
  final int evaluadoId;
  final String tipoEvaluador;
  final int score;
  final String? feedback;
  final String fecha;
  final String? evaluadorName;
  final String? evaluadorUsername;

  const ReviewItem({
    required this.id,
    required this.evaluadorId,
    required this.evaluadoId,
    required this.tipoEvaluador,
    required this.score,
    this.feedback,
    required this.fecha,
    this.evaluadorName,
    this.evaluadorUsername,
  });

  String get displayAuthor {
    final name = evaluadorName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final user = evaluadorUsername?.trim() ?? '';
    if (user.isNotEmpty) return user;
    return tipoEvaluador.toUpperCase() == 'ONG'
        ? 'Organización #$evaluadorId'
        : 'Voluntario #$evaluadorId';
  }

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['fecha']?.toString() ?? '';
    final dateText = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;
    return ReviewItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      evaluadorId: (json['evaluadorId'] as num?)?.toInt() ?? 0,
      evaluadoId: (json['evaluadoId'] as num?)?.toInt() ?? 0,
      tipoEvaluador: json['tipoEvaluador']?.toString() ?? 'VOLUNTARIO',
      score: (json['score'] as num?)?.toInt() ?? 5,
      feedback: _nonBlank(json['feedback']?.toString()),
      fecha: dateText.isNotEmpty ? dateText : 'Reciente',
      evaluadorName: _nonBlank(json['evaluadorName']?.toString()),
      evaluadorUsername: _nonBlank(json['evaluadorUsername']?.toString()),
    );
  }

  static String? _nonBlank(String? v) {
    final t = v?.trim();
    return (t != null && t.isNotEmpty) ? t : null;
  }
}

class ParticipantRatingSummary {
  final int volunteerId;
  final String volunteerName;
  final String? volunteerUsername;
  final double averageScore;
  final int totalReviews;
  final List<ReviewItem> reviews;

  const ParticipantRatingSummary({
    required this.volunteerId,
    required this.volunteerName,
    this.volunteerUsername,
    required this.averageScore,
    required this.totalReviews,
    required this.reviews,
  });

  factory ParticipantRatingSummary.fromJson(Map<String, dynamic> json) {
    final rawReviews = json['reviews'] as List<dynamic>? ?? const [];
    final volId = (json['volunteerId'] as num?)?.toInt() ?? 0;
    final rawName = json['volunteerName']?.toString().trim() ?? '';
    final rawUser = json['volunteerUsername']?.toString().trim();
    return ParticipantRatingSummary(
      volunteerId: volId,
      volunteerName: rawName.isNotEmpty ? rawName : 'Voluntario #$volId',
      volunteerUsername:
          (rawUser != null && rawUser.isNotEmpty) ? rawUser : null,
      averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      reviews: rawReviews
          .map((e) => ReviewItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EvaluacionApi {
  final SessionManager sessionManager;
  final http.Client client;

  EvaluacionApi({required this.sessionManager, http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> _headers() {
    final token = sessionManager.current?.token ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<ReviewItem>> getReviewsByTarget(int targetId) async {
    final uri =
        Uri.parse('${ApiConfig.baseUrl}/v1/evaluaciones/target/$targetId');
    final resp = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to load reviews (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list
        .map((e) => ReviewItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ParticipantRatingSummary>> getParticipantRatingsByConvocatoria(
    int convocatoriaId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/evaluaciones/convocatoria/$convocatoriaId/participantes',
    );
    final resp = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception(
        'Failed to load participant ratings (${resp.statusCode})',
      );
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list
        .map(
          (e) => ParticipantRatingSummary.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }

  Future<ReviewItem> reviewOrganization({
    required int organizationId,
    required int score,
    String? feedback,
  }) async {
    final volunteerId = sessionManager.current?.volunteerId;
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/evaluaciones/ong/$organizationId',
    );
    final resp = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            if (volunteerId != null && volunteerId > 0)
              'evaluadorId': volunteerId,
            'score': score,
            if (feedback != null && feedback.trim().isNotEmpty)
              'feedback': feedback.trim(),
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode != HttpStatus.ok &&
        resp.statusCode != HttpStatus.created) {
      throw Exception('Failed to submit NGO review (${resp.statusCode})');
    }
    return ReviewItem.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }

  Future<ReviewItem> reviewVolunteer({
    required int volunteerId,
    required int score,
    String? feedback,
  }) async {
    final orgUserId = sessionManager.current?.userId;
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/evaluaciones/voluntarios/$volunteerId',
    );
    final resp = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            if (orgUserId != null && orgUserId > 0) 'evaluadorId': orgUserId,
            'score': score,
            if (feedback != null && feedback.trim().isNotEmpty)
              'feedback': feedback.trim(),
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode != HttpStatus.ok &&
        resp.statusCode != HttpStatus.created) {
      throw Exception(
        'Failed to submit volunteer review (${resp.statusCode})',
      );
    }
    return ReviewItem.fromJson(jsonDecode(resp.body) as Map<String, dynamic>);
  }
}
