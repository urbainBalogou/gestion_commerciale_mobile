import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/models/auth_models.dart';

class SessionStorage {
  static const _sessionKey = 'mobile_auth_session';

  Future<AuthSessionModel?> readSession() async {
    final preferences = await SharedPreferences.getInstance();
    final rawSession = preferences.getString(_sessionKey);

    if (rawSession == null || rawSession.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(rawSession);

    if (decoded is! Map) {
      return null;
    }

    return AuthSessionModel.fromStorage(
      Map<String, dynamic>.from(decoded),
    );
  }

  Future<void> writeSession(AuthSessionModel session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_sessionKey, jsonEncode(session.toStorage()));
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionKey);
  }
}
