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

  Future<List<ApplicationItem>> getVolunteerApplications(int volunteerId) async {
    try {
      final uri = Uri.parse(
        '${ApiConfig.baseUrl}/v1/applications/volunteer/$volunteerId',
      );
      final response = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == HttpStatus.ok) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final items = list
            .map((e) => ApplicationItem.fromJson(e as Map<String, dynamic>))
            .toList();
        await _cacheApplications(items);
        return items;
      }
    } catch (_) {
      // Fallback to local SQLite cache
    }
    return _getCachedApplications();
  }

  Future<ApplicationItem> apply({
    required int convocatoriaId,
    required String convocatoriaTitle,
    required String motivation,
  }) async {
    final volunteerId = sessionManager.current?.volunteerId ?? 1;
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/v1/applications');
      final response = await client.post(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'volunteerId': volunteerId,
          'convocatoriaId': convocatoriaId,
          'motivationMessage': motivation,
        }),
      );
      if (response.statusCode == HttpStatus.ok ||
          response.statusCode == HttpStatus.created) {
        final created = ApplicationItem.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        await _upsertApplication(created);
        return created;
      }
    } catch (_) {
      // Save locally when backend is unavailable
    }

    final local = ApplicationItem(
      id: DateTime.now().millisecondsSinceEpoch % 100000,
      convocatoriaId: convocatoriaId,
      convocatoriaTitle: convocatoriaTitle,
      organizationName: 'BlockVoluntariado Partner',
      status: 'PENDIENTE',
      motivation: motivation,
      appliedAt: DateTime.now().toIso8601String().split('T').first,
    );
    await _upsertApplication(local);
    return local;
  }

  Future<void> cancelApplication(int id) async {
    try {
      final uri =
          Uri.parse('${ApiConfig.baseUrl}/v1/applications/$id/cancel');
      await client.patch(uri, headers: _headers());
    } catch (_) {}

    final db = await appDatabase.database;
    await db.update(
      'applications',
      {'status': 'CANCELADA'},
      where: 'id = ?',
      whereArgs: [id],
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
