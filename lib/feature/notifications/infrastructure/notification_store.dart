import 'dart:async';

import 'package:block_voluntariado/core/session_manager.dart';
import 'package:block_voluntariado/feature/notifications/domain/notification_item.dart';
import 'package:block_voluntariado/feature/notifications/infrastructure/notification_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationStore extends ChangeNotifier {
  static const MethodChannel _channel =
      MethodChannel('com.bv.blockvoluntariado/notifications');

  final NotificationApi api;
  final SessionManager sessionManager;

  NotificationStore({required this.api, required this.sessionManager});

  List<NotificationItem> _items = [];
  NotificationPreferencesItem? _preferences;
  bool _isLoading = false;
  String? _error;
  Timer? _pollingTimer;

  List<NotificationItem> get items => _items;
  NotificationPreferencesItem? get preferences => _preferences;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _items.where((e) => !e.isRead).length;

  Future<void> startPolling() async {
    await requestNativePermission();
    await refresh();
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => refresh(silent: true),
    );
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _items = [];
    _preferences = null;
  }

  Future<void> requestNativePermission() async {
    try {
      await _channel.invokeMethod<bool>('requestPermission');
    } catch (_) {}
  }

  Future<void> refresh({bool silent = false}) async {
    final userId = sessionManager.current?.userId;
    if (userId == null || userId <= 0) return;

    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final list = await api.getUserNotifications(userId);
      _items = list;
      try {
        _preferences = await api.getPreferences(userId);
      } catch (_) {}
      _isLoading = false;
      notifyListeners();
      await _notifyFreshUnread(userId, list);
    } catch (e) {
      if (!silent) {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> markRead(int notificationId) async {
    await api.markAsRead(notificationId);
    _items = _items
        .map((n) => n.id == notificationId ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  Future<void> markAllRead() async {
    final userId = sessionManager.current?.userId;
    if (userId == null || userId <= 0) return;
    await api.markAllAsRead(userId);
    _items = _items.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  Future<void> updatePreferences({
    required bool emailEnabled,
    required bool pushEnabled,
    required bool causeAlerts,
  }) async {
    final userId = sessionManager.current?.userId;
    if (userId == null || userId <= 0) return;
    _preferences = await api.updatePreferences(
      userId: userId,
      emailEnabled: emailEnabled,
      pushEnabled: pushEnabled,
      causeAlerts: causeAlerts,
    );
    notifyListeners();
  }

  Future<void> _notifyFreshUnread(int userId, List<NotificationItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'bv_seen_notifications_$userId';
    final seen = (prefs.getStringList(key) ?? const <String>[]).toSet();
    final freshUnread = list.where((n) => !n.isRead && !seen.contains(n.id.toString())).toList();
    if (freshUnread.isEmpty) return;

    seen.addAll(freshUnread.map((e) => e.id.toString()));
    await prefs.setStringList(key, seen.toList());

    final pushEnabled = _preferences?.pushEnabled ?? true;
    final batch = freshUnread.take(3).toList();
    for (var i = 0; i < batch.length; i++) {
      final notif = batch[i];
      try {
        await _channel.invokeMethod('notify', {
          'id': notif.id,
          'title': notif.title,
          'body': notif.message,
          'playSound': pushEnabled && i == 0,
        });
      } catch (_) {}
    }
  }
}
