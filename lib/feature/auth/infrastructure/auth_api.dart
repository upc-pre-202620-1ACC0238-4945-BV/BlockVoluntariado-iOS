import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:http/http.dart' as http;

class AuthApi {
  final SessionManager sessionManager;
  final http.Client client;

  AuthApi({required this.sessionManager, http.Client? client})
      : client = client ?? http.Client();

  Future<UserSession> signIn({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/authentication/sign-in');
    final response = await client.post(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email.trim(), 'password': password}),
    );

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception('Authentication failed (${response.statusCode})');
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
      email: json['email']?.toString() ?? email.trim(),
      fullName: json['fullName']?.toString() ??
          json['username']?.toString() ??
          email.trim(),
      role: role,
    );
    await sessionManager.save(session);
    return session;
  }

  Future<UserSession> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    final isOrg = role.toUpperCase().contains('ORGANIZATION');
    final endpoint = isOrg
        ? '${ApiConfig.baseUrl}/v1/authentication/register-organization'
        : '${ApiConfig.baseUrl}/v1/authentication/register-student';

    final parts = fullName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Volunteer';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : 'BlockV';

    final payload = isOrg
        ? {
            'email': email.trim(),
            'password': password,
            'organizationName': fullName.trim(),
            'ruc': '20555666777',
          }
        : {
            'email': email.trim(),
            'password': password,
            'firstName': firstName,
            'lastName': lastName,
            'universityName': 'UPC',
          };

    final response = await client.post(
      Uri.parse(endpoint),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );

    if (response.statusCode != HttpStatus.ok &&
        response.statusCode != HttpStatus.created) {
      throw Exception('Registration failed (${response.statusCode})');
    }

    return signIn(email: email, password: password);
  }

  Future<void> signOut() => sessionManager.clear();
}
