import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/profile/domain/volunteer_profile.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';

class ProfileApi {
  final SessionManager sessionManager;
  final AppDatabase appDatabase;
  final http.Client client;

  ProfileApi({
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

  Future<VolunteerProfile> getProfile(int volunteerId) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/$volunteerId');
      final response = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 6));
      if (response.statusCode == HttpStatus.ok) {
        final profile = VolunteerProfile.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        await _saveCache(profile);
        return profile;
      }
    } catch (_) {}

    final cached = await _getCache();
    if (cached != null) return cached;

    final session = sessionManager.current;
    final parts = (session?.fullName ?? 'Student Volunteer').split(' ');
    return VolunteerProfile(
      id: volunteerId,
      userId: session?.userId ?? 1,
      firstName: parts.isNotEmpty ? parts.first : 'Student',
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : 'Volunteer',
      dniDocument: '71234567',
      universityName: 'UPC',
      studentCode: 'U202210001',
      phoneNumber: '999888777',
      accumulatedHours: 12,
      causes: const ['Environment', 'Education'],
      availability: 'Weekends',
      preferredModality: 'In person',
    );
  }

  Future<VolunteerProfile> updateProfile(VolunteerProfile profile) async {
    try {
      final uri =
          Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/${profile.id}/profile');
      final response = await client.put(
        uri,
        headers: _headers(),
        body: jsonEncode({
          'firstName': profile.firstName,
          'lastName': profile.lastName,
          'dniDocument': profile.dniDocument,
          'universityName': profile.universityName,
          'studentCode': profile.studentCode,
          'phoneNumber': profile.phoneNumber,
        }),
      );
      if (response.statusCode == HttpStatus.ok) {
        final updated = VolunteerProfile.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        await _saveCache(updated);
        return updated;
      }
    } catch (_) {}

    await _saveCache(profile);
    return profile;
  }

  Future<void> _saveCache(VolunteerProfile profile) async {
    final db = await appDatabase.database;
    await db.insert(
      'volunteer_profile',
      profile.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<VolunteerProfile?> _getCache() async {
    final db = await appDatabase.database;
    final rows = await db.query('volunteer_profile', limit: 1);
    if (rows.isEmpty) return null;
    return VolunteerProfile.fromDbMap(rows.first);
  }
}
