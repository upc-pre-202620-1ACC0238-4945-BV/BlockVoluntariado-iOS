import 'dart:convert';
import 'dart:io';

import 'package:block_voluntariado/core/api_config.dart';
import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/notifications/domain/notification_item.dart';
import 'package:http/http.dart' as http;

class NotificationApi {
  final SessionManager sessionManager;
  final http.Client client;

  NotificationApi({required this.sessionManager, http.Client? client})
      : client = client ?? http.Client();

  Map<String, String> _headers() {
    final token = sessionManager.current?.token ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<NotificationItem>> getUserNotifications(int userId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/usuarios/$userId/notificaciones');
    final resp = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to load notifications (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list
        .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<NotificationItem> markAsRead(int notificationId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/notificaciones/$notificationId/leer');
    final resp = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to mark notification read (${resp.statusCode})');
    }
    return NotificationItem.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<List<NotificationItem>> markAllAsRead(int userId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/usuarios/$userId/notificaciones/leer-todas');
    final resp = await client
        .patch(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to mark all notifications read (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list
        .map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<NotificationPreferencesItem> getPreferences(int userId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/usuarios/$userId/preferencias-notificaciones');
    final resp = await client
        .get(uri, headers: _headers())
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to load notification preferences (${resp.statusCode})');
    }
    return NotificationPreferencesItem.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }

  Future<NotificationPreferencesItem> updatePreferences({
    required int userId,
    required bool emailEnabled,
    required bool pushEnabled,
    required bool causeAlerts,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/v1/usuarios/$userId/preferencias-notificaciones');
    final resp = await client
        .put(
          uri,
          headers: _headers(),
          body: jsonEncode({
            'emailEnabled': emailEnabled,
            'pushEnabled': pushEnabled,
            'causeAlerts': causeAlerts,
          }),
        )
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != HttpStatus.ok) {
      throw Exception('Failed to update notification preferences (${resp.statusCode})');
    }
    return NotificationPreferencesItem.fromJson(
      jsonDecode(resp.body) as Map<String, dynamic>,
    );
  }
}
