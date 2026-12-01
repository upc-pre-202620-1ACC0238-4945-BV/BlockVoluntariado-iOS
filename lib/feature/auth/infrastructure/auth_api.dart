import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/app_database.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:http/http.dart' as http;

class AuthApi {
  final SessionManager sessionManager;
  final AppDatabase? appDatabase;
  final http.Client client;

  AuthApi({
    required this.sessionManager,
    this.appDatabase,
    http.Client? client,
  }) : client = client ?? http.Client();

  String _extractErrorMessage(http.Response response, String fallback) {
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

  Future<UserSession> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim();
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/auth/login');
    final response = await client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'username': cleanEmail, 'password': password}),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception(
        _extractErrorMessage(response, 'Authentication failed'),
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final roles = (json['roles'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const ['ROLE_STUDENT'];
    final role = (json['role']?.toString().isNotEmpty ?? false)
        ? json['role'].toString()
        : (roles.isNotEmpty ? roles.first : 'ROLE_STUDENT');

    final session = UserSession(
      token: json['token']?.toString() ?? '',
      userId: (json['id'] as num?)?.toInt() ?? 0,
      volunteerId: (json['volunteerId'] as num?)?.toInt(),
      email: json['email']?.toString() ??
          json['username']?.toString() ??
          cleanEmail,
      fullName: json['fullName']?.toString() ??
          json['username']?.toString() ??
          cleanEmail,
      role: role,
    );
    if (session.token.isEmpty) {
      throw Exception('Authentication failed: empty token returned');
    }
    await sessionManager.save(session);
    return session;
  }

  Future<UserSession> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final cleanEmail = email.trim();
    final isOrg = role.toUpperCase().contains('ORGANIZATION');
    final endpoint = isOrg
        ? '${ApiConfig.baseUrl}/v1/auth/register/ong'
        : '${ApiConfig.baseUrl}/v1/auth/register/student';

    final response = await client
        .post(
          Uri.parse(endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': cleanEmail,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception(_extractErrorMessage(response, 'Registration failed'));
    }

    final session = await signIn(email: cleanEmail, password: password);

    final trimmedName = fullName.trim();
    if (!isOrg && trimmedName.isNotEmpty && session.volunteerId != null) {
      await _syncStudentFullName(
        token: session.token,
        volunteerId: session.volunteerId!,
        fullName: trimmedName,
      );
    }

    if (trimmedName.isNotEmpty) {
      final updatedSession = UserSession(
        token: session.token,
        userId: session.userId,
        volunteerId: session.volunteerId,
        email: session.email,
        fullName: trimmedName,
        role: session.role,
      );
      await sessionManager.save(updatedSession);
      return updatedSession;
    }

    return session;
  }

  Future<void> _syncStudentFullName({
    required String token,
    required int volunteerId,
    required String fullName,
  }) async {
    try {
      final parts = fullName.split(RegExp(r'\s+'));
      final firstName = parts.first;
      final lastName =
          parts.length > 1 ? parts.sublist(1).join(' ') : 'Volunteer';

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final profileResp = await client
          .get(
            Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/profile'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      String universityName = 'UPC';
      String studentCode = 'U20260000$volunteerId';
      String phoneNumber = '+51 900000000';
      if (profileResp.statusCode == HttpStatus.ok) {
        final existing = jsonDecode(profileResp.body) as Map<String, dynamic>;
        universityName =
            existing['universityName']?.toString().trim().isNotEmpty == true
                ? existing['universityName'].toString()
                : universityName;
        studentCode =
            existing['studentCode']?.toString().trim().isNotEmpty == true
                ? existing['studentCode'].toString()
                : studentCode;
        phoneNumber =
            existing['phoneNumber']?.toString().trim().isNotEmpty == true
                ? existing['phoneNumber'].toString()
                : phoneNumber;
      }

      await client
          .put(
            Uri.parse('${ApiConfig.baseUrl}/v1/volunteers/$volunteerId/profile'),
            headers: headers,
            body: jsonEncode({
              'firstName': firstName,
              'lastName': lastName,
              'universityName': universityName,
              'studentCode': studentCode,
              'phoneNumber': phoneNumber,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // Non-fatal: user account and default profile are already persisted in DB.
    }
  }

  Future<void> signOut() async {
    await sessionManager.clear();
    if (appDatabase != null) {
      final db = await appDatabase!.database;
      await db.transaction((txn) async {
        await txn.delete('applications');
        await txn.delete('volunteer_profile');
        await txn.delete('favorites');
      });
    }
  }
}
