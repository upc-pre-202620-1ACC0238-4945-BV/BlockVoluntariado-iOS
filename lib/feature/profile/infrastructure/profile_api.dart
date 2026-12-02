import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/profile/domain/organization_profile.dart';
import 'package:block_voluntariado/feature/profile/domain/volunteer_profile.dart';
import 'package:flutter/services.dart';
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
    Object? remoteError;
    try {
      final uri =
          Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/profile');
      final response = await client
          .get(uri, headers: _headers())
          .timeout(const Duration(seconds: 25));
      if (response.statusCode == HttpStatus.ok) {
        final profile = VolunteerProfile.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
        await _saveCache(profile);
        return profile;
      }

      final meUri = Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/me');
      final meResponse = await client
          .get(meUri, headers: _headers())
          .timeout(const Duration(seconds: 25));
      if (meResponse.statusCode == HttpStatus.ok) {
        final profile = VolunteerProfile.fromJson(
          jsonDecode(meResponse.body) as Map<String, dynamic>,
        );
        await _saveCache(profile);
        return profile;
      }
      remoteError = Exception(
        'Failed to load volunteer profile (${response.statusCode})',
      );
    } catch (e) {
      remoteError = e;
    }

    final cached = await _getCache();
    if (cached != null) return cached;

    throw remoteError ?? Exception('Failed to load volunteer profile');
  }

  Future<VolunteerProfile> updateProfile(VolunteerProfile profile) async {
    final uri =
        Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/${profile.id}/profile');
    final response = await client
        .put(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'firstName': profile.firstName,
            'lastName': profile.lastName,
            if (profile.dniDocument.trim().isNotEmpty)
              'dniDocument': profile.dniDocument.trim(),
            'universityName':
                profile.universityName.trim().isEmpty ? 'UPC' : profile.universityName,
            'studentCode': profile.studentCode.trim().isEmpty
                ? 'U20260000${profile.id}'
                : profile.studentCode,
            'phoneNumber': profile.phoneNumber.trim().isEmpty
                ? '+51 900000000'
                : profile.phoneNumber,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception('Failed to update profile (${response.statusCode})');
    }

    final updated = VolunteerProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    await _saveCache(updated);
    return updated;
  }

  Future<VolunteerProfile> updatePreferences({
    required int volunteerId,
    required List<String> causes,
    required String availability,
    required String preferredModality,
  }) async {
    final uri = Uri.parse(
      '${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/preferences',
    );
    final response = await client
        .put(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'causes': causes,
            'availability': availability,
            'preferredModality': preferredModality,
          }),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        'Failed to update preferences (${response.statusCode})',
      );
    }

    final updated = VolunteerProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    await _saveCache(updated);
    return updated;
  }

  Future<OrganizationProfile?> getOrganizationProfileByUserId(
    int userId,
  ) async {
    final uri =
        Uri.parse('${ApiConfig.baseUrl}/v1/organizations/$userId/profile');
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (response.statusCode == HttpStatus.notFound) {
      return null;
    }
    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        'Failed to load organization profile (${response.statusCode})',
      );
    }

    return OrganizationProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationProfile> getMyOrganizationProfile() async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/organizations/me');
    final response = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        'Failed to load organization profile (${response.statusCode})',
      );
    }

    return OrganizationProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<OrganizationProfile> updateMyOrganizationProfile(
    OrganizationProfile profile,
  ) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/organizations/me');
    final response = await client
        .put(
          uri,
          headers: _headers(),
          body: jsonEncode(profile.toUpdateJson()),
        )
        .timeout(const Duration(seconds: 25));

    if (response.statusCode != HttpStatus.ok) {
      throw Exception(
        'Failed to update organization profile (${response.statusCode})',
      );
    }

    final updated = OrganizationProfile.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    final currentSession = sessionManager.current;
    if (currentSession != null && updated.organizationName.trim().isNotEmpty) {
      await sessionManager.save(
        UserSession(
          token: currentSession.token,
          userId: currentSession.userId,
          volunteerId: currentSession.volunteerId,
          email: currentSession.email,
          fullName: updated.organizationName,
          role: currentSession.role,
        ),
      );
    }
    return updated;
  }

  Future<void> _saveCache(VolunteerProfile profile) async {
    try {
      final db = await appDatabase.database;
      await db.insert(
        'volunteer_profile',
        profile.toDbMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } on MissingPluginException {
      // sqflite is unavailable in headless unit tests.
    } on StateError {
      // sqflite databaseFactory is not initialized in headless desktop/CI tests.
    }
  }

  Future<VolunteerProfile?> _getCache() async {
    try {
      final db = await appDatabase.database;
      final rows = await db.query('volunteer_profile', limit: 1);
      if (rows.isEmpty) return null;
      return VolunteerProfile.fromDbMap(rows.first);
    } on MissingPluginException {
      return null;
    } on StateError {
      return null;
    }
  }
}
