import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:http/http.dart' as http;

class AttendanceEntry {
  final int id;
  final int actividadId;
  final int postulacionId;
  final int volunteerId;
  final String? volunteerName;
  final String? volunteerUsername;
  final bool isPresent;
  final int certifiedHours;
  final String? supervisorNotes;

  const AttendanceEntry({
    required this.id,
    required this.actividadId,
    required this.postulacionId,
    required this.volunteerId,
    this.volunteerName,
    this.volunteerUsername,
    required this.isPresent,
    required this.certifiedHours,
    this.supervisorNotes,
  });

  String get displayVolunteerTitle {
    final name = volunteerName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    final username = volunteerUsername?.trim() ?? '';
    if (username.isNotEmpty) return username;
    return 'Voluntario #$volunteerId';
  }

  AttendanceEntry copyWith({
    bool? isPresent,
    int? certifiedHours,
    String? supervisorNotes,
  }) {
    return AttendanceEntry(
      id: id,
      actividadId: actividadId,
      postulacionId: postulacionId,
      volunteerId: volunteerId,
      volunteerName: volunteerName,
      volunteerUsername: volunteerUsername,
      isPresent: isPresent ?? this.isPresent,
      certifiedHours: certifiedHours ?? this.certifiedHours,
      supervisorNotes: supervisorNotes ?? this.supervisorNotes,
    );
  }

  factory AttendanceEntry.fromJson(Map<String, dynamic> json) {
    final rawName = json['volunteerName']?.toString().trim();
    final rawUser = json['volunteerUsername']?.toString().trim();
    return AttendanceEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      actividadId: (json['actividadId'] as num?)?.toInt() ?? 0,
      postulacionId: (json['postulacionId'] as num?)?.toInt() ?? 0,
      volunteerId: (json['volunteerId'] as num?)?.toInt() ?? 0,
      volunteerName: (rawName != null && rawName.isNotEmpty) ? rawName : null,
      volunteerUsername:
          (rawUser != null && rawUser.isNotEmpty) ? rawUser : null,
      isPresent: json['isPresent'] as bool? ?? false,
      certifiedHours: (json['certifiedHours'] as num?)?.toInt() ?? 0,
      supervisorNotes: json['supervisorNotes']?.toString(),
    );
  }
}

class OrganizationActivity {
  final int id;
  final int convocatoriaId;
  final String titulo;
  final String status;
  final String fechaActividad;
  final List<AttendanceEntry> asistencias;

  const OrganizationActivity({
    required this.id,
    required this.convocatoriaId,
    required this.titulo,
    required this.status,
    required this.fechaActividad,
    required this.asistencias,
  });

  factory OrganizationActivity.fromJson(Map<String, dynamic> json) {
    final list = json['asistencias'] as List<dynamic>? ?? const [];
    return OrganizationActivity(
      id: (json['id'] as num?)?.toInt() ?? 0,
      convocatoriaId: (json['convocatoriaId'] as num?)?.toInt() ?? 0,
      titulo: json['titulo']?.toString() ?? '',
      status: json['status']?.toString() ?? 'PLANIFICADA',
      fechaActividad: json['fechaActividad']?.toString() ?? '',
      asistencias: list
          .map((e) => AttendanceEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OrganizationActivityApi {
  final SessionManager sessionManager;
  final http.Client client;

  OrganizationActivityApi({
    required this.sessionManager,
    http.Client? client,
  }) : client = client ?? http.Client();

  Map<String, String> _headers() {
    final token = sessionManager.current?.token ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<OrganizationActivity> getOrCreateByConvocatoria({
    required int convocatoriaId,
    required String titulo,
    required String fechaActividad,
  }) async {
    final getUri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/actividades/convocatoria/$convocatoriaId',
    );
    final getResp = await client
        .get(getUri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (getResp.statusCode == HttpStatus.ok) {
      return OrganizationActivity.fromJson(
        jsonDecode(getResp.body) as Map<String, dynamic>,
      );
    }

    if (getResp.statusCode != HttpStatus.notFound) {
      throw Exception('Failed to load activity (${getResp.statusCode})');
    }

    final createUri = Uri.parse('${ApiConfig.baseUrl}/v1/actividades');
    final createResp = await client
        .post(
          createUri,
          headers: _headers(),
          body: jsonEncode({
            'convocatoriaId': convocatoriaId,
            'titulo': titulo,
            'fechaActividad': fechaActividad,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (createResp.statusCode != HttpStatus.ok &&
        createResp.statusCode != HttpStatus.created) {
      throw Exception(
        'Failed to initialize activity (${createResp.statusCode})',
      );
    }

    return OrganizationActivity.fromJson(
      jsonDecode(createResp.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationActivity?> getByConvocatoria(int convocatoriaId) async {
    final getUri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/actividades/convocatoria/$convocatoriaId',
    );
    final getResp = await client
        .get(getUri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (getResp.statusCode == HttpStatus.notFound) {
      return null;
    }
    if (getResp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to load activity (${getResp.statusCode})');
    }

    return OrganizationActivity.fromJson(
      jsonDecode(getResp.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationActivity> startActivity(int actividadId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/actividades/$actividadId/iniciar',
    );
    final resp = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to start activity (${resp.statusCode})');
    }

    return OrganizationActivity.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationActivity> completeActivity(int actividadId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/actividades/$actividadId/finalizar',
    );
    final resp = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to complete activity (${resp.statusCode})');
    }

    return OrganizationActivity.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationActivity> recordBulkAttendance(
    int actividadId,
    List<AttendanceEntry> items,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/actividades/$actividadId/asistencias',
    );
    final resp = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'attendances': items
                .map(
                  (e) => {
                    'postulacionId': e.postulacionId,
                    'volunteerId': e.volunteerId,
                    'isPresent': e.isPresent,
                    'certifiedHours': e.certifiedHours,
                    if (e.supervisorNotes != null)
                      'supervisorNotes': e.supervisorNotes,
                  },
                )
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to record attendance (${resp.statusCode})');
    }

    return OrganizationActivity.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }
}
