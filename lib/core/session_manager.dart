import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  final String token;
  final int userId;
  final int? volunteerId;
  final String email;
  final String fullName;
  final String role;

  const UserSession({
    required this.token,
    required this.userId,
    required this.volunteerId,
    required this.email,
    required this.fullName,
    required this.role,
  });

  bool get isOrganization => role.toUpperCase().contains('ORGANIZATION');
  bool get isAuthenticated => token.isNotEmpty;
}

class SessionManager {
  static const _kToken = 'bv_token';
  static const _kUserId = 'bv_user_id';
  static const _kVolunteerId = 'bv_volunteer_id';
  static const _kEmail = 'bv_email';
  static const _kFullName = 'bv_full_name';
  static const _kRole = 'bv_role';

  UserSession? _current;
  UserSession? get current => _current;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken) ?? '';
    if (token.isEmpty) {
      _current = null;
      return;
    }
    final volunteerRaw = prefs.getInt(_kVolunteerId);
    _current = UserSession(
      token: token,
      userId: prefs.getInt(_kUserId) ?? 0,
      volunteerId: volunteerRaw != null && volunteerRaw > 0 ? volunteerRaw : null,
      email: prefs.getString(_kEmail) ?? '',
      fullName: prefs.getString(_kFullName) ?? 'Volunteer',
      role: prefs.getString(_kRole) ?? 'ROLE_STUDENT',
    );
  }

  Future<void> save(UserSession session) async {
    _current = session;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, session.token);
    await prefs.setInt(_kUserId, session.userId);
    await prefs.setInt(_kVolunteerId, session.volunteerId ?? 0);
    await prefs.setString(_kEmail, session.email);
    await prefs.setString(_kFullName, session.fullName);
    await prefs.setString(_kRole, session.role);
  }

  Future<void> clear() async {
    _current = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUserId);
    await prefs.remove(_kVolunteerId);
    await prefs.remove(_kEmail);
    await prefs.remove(_kFullName);
    await prefs.remove(_kRole);
  }
}
