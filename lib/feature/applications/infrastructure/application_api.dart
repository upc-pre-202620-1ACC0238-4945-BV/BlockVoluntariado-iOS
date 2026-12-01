import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/applications/domain/application_item.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

class ApplicationApi {
  final SessionManager sessionManager;
  final AppDatabase appDatabase;
  final http.Client client;

  ApplicationApi({
    required this.sessionManager,
    required this.appDatabase,
    http.Client? client,
  }) : client = client ?? http.Client();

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

  Future<List<ApplicationItem>> getVolunteerApplications(int volunteerId) async {
    Object? remoteError;
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/postulaciones',
      );
      final response = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 25));
      if (response.statusCode == HttpStatus.ok) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final items = list
            .map((e) => ApplicationItem.fromJson(e as Map<String, dynamic>))
            .toList();
        await _cacheApplications(items);
        return items;
      }
      remoteError = Exception(
        _extractError(response, 'Failed to load applications'),
      );
    } catch (e) {
      remoteError = e;
    }

    final cached = await _getCachedApplications();
    if (cached.isNotEmpty) return cached;
    throw remoteError ?? Exception('Failed to load applications');
  }

  Future<ApplicationItem> apply({
    required int convocatoriaId,
    required String convocatoriaTitle,
    required String motivation,
  }) async {
    final volunteerId = sessionManager.current?.volunteerId;
    if (volunteerId == null || volunteerId <= 0) {
      throw Exception(
        'Only registered volunteer accounts can apply to opportunities.',
      );
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/$convocatoriaId/postulaciones',
    );
    final response = await client
        .post(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'volunteerId': volunteerId,
            if (motivation.trim().isNotEmpty)
              'motivationMessage': motivation.trim(),
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception(
        _extractError(response, 'Failed to submit application'),
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final parsed = ApplicationItem.fromJson(decoded);
    final created = ApplicationItem(
      id: parsed.id,
      convocatoriaId: parsed.convocatoriaId,
      convocatoriaTitle: decoded['convocatoriaTitle'] != null
          ? parsed.convocatoriaTitle
          : convocatoriaTitle,
      organizationName: parsed.organizationName,
      status: parsed.status,
      motivation: parsed.motivation.isNotEmpty ? parsed.motivation : motivation,
      appliedAt: parsed.appliedAt,
    );
    await _upsertApplication(created);
    return created;
  }

  Future<void> cancelApplication(int id) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/postulaciones/$id/cancelar');
    final response = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.noContent) {
      throw Exception(
        _extractError(response, 'Failed to cancel application'),
      );
    }

    final db = await appDatabase.database;
    await db.update(
      'applications',
      {'status': 'CANCELADA'},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<ApplicationItem>> getConvocatoriaApplicants(
    int convocatoriaId,
  ) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/convocatorias/$convocatoriaId/postulantes',
    );
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        _extractError(response, 'Failed to load applicants'),
      );
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((e) => ApplicationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ApplicationItem> acceptApplication(int postulacionId) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/postulaciones/$postulacionId/aceptar',
    );
    final response = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        _extractError(response, 'Failed to accept application'),
      );
    }

    return ApplicationItem.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<ApplicationItem> rejectApplication(
    int postulacionId, {
    String? reason,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/postulaciones/$postulacionId/rechazar',
    );
    final response = await client
        .patch(
          uri,
          headers: _headers(),
          body: jsonEncode({
            if (reason != null && reason.trim().isNotEmpty)
              'reason': reason.trim(),
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        _extractError(response, 'Failed to reject application'),
      );
    }

    return ApplicationItem.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> _cacheApplications(List<ApplicationItem> items) async {
    final db = await appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete('applications');
      for (final item in items) {
        await txn.insert(
          'applications',
          item.toDbMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> _upsertApplication(ApplicationItem item) async {
    final db = await appDatabase.database;
    await db.insert(
      'applications',
      item.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ApplicationItem>> _getCachedApplications() async {
    final db = await appDatabase.database;
    final rows = await db.query('applications', orderBy: 'id DESC');
    return rows.map(ApplicationItem.fromDbMap).toList();
  }
}
