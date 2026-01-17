import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_model.dart';

/// Simple storage service using SharedPreferences only
class LocalStorageService {
  late SharedPreferences _prefs;

  static const String _sessionsKey = 'sessions';
  static const String _defaultWpmKey = 'default_wpm';
  static const String _themePresetKey = 'theme_preset_id';
  static const String _followSystemKey = 'follow_system_theme';

  // Reader settings keys
  static const String _readerBgKey = 'reader_background';
  static const String _typographyKey = 'typography';
  static const String _crosshairKey = 'crosshair_enabled';
  static const String _layoutKey = 'layout';
  static const String _spacingKey = 'spacing';
  static const String _readerHapticsKey = 'reader_haptics_strength';

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Sessions
  List<SessionModel> getAllSessions() {
    final jsonString = _prefs.getString(_sessionsKey);
    if (jsonString == null) return [];

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => SessionModel.fromJson(json as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  SessionModel? getSession(String id) {
    return getAllSessions().where((s) => s.id == id).firstOrNull;
  }

  Future<void> saveSession(SessionModel session) async {
    final sessions = getAllSessions();
    final index = sessions.indexWhere((s) => s.id == session.id);

    if (index >= 0) {
      sessions[index] = session;
    } else {
      sessions.insert(0, session);
    }

    await _saveSessions(sessions);
  }

  Future<void> deleteSession(String id) async {
    final sessions = getAllSessions();
    sessions.removeWhere((s) => s.id == id);
    await _saveSessions(sessions);
  }

  Future<void> clearAllSessions() async {
    await _prefs.remove(_sessionsKey);
  }

  Future<void> updateLastPlayed(String id) async {
    final session = getSession(id);
    if (session != null) {
      await saveSession(session.copyWith(lastPlayedAt: DateTime.now()));
    }
  }

  Future<void> _saveSessions(List<SessionModel> sessions) async {
    final jsonList = sessions.map((s) => s.toJson()).toList();
    await _prefs.setString(_sessionsKey, jsonEncode(jsonList));
  }

  // Theme Settings
  String getThemePresetId() =>
      _prefs.getString(_themePresetKey) ?? 'pure_white';
  Future<void> setThemePresetId(String id) =>
      _prefs.setString(_themePresetKey, id);

  bool getFollowSystemTheme() => _prefs.getBool(_followSystemKey) ?? true;
  Future<void> setFollowSystemTheme(bool follow) =>
      _prefs.setBool(_followSystemKey, follow);

  // General Settings
  int getDefaultWpm() => _prefs.getInt(_defaultWpmKey) ?? 360;
  Future<void> setDefaultWpm(int wpm) => _prefs.setInt(_defaultWpmKey, wpm);

  // Reader Settings
  int getReaderBackground() => _prefs.getInt(_readerBgKey) ?? 0xFF000000;
  Future<void> setReaderBackground(int color) =>
      _prefs.setInt(_readerBgKey, color);

  String getTypography() => _prefs.getString(_typographyKey) ?? '';
  Future<void> setTypography(String font) =>
      _prefs.setString(_typographyKey, font);

  bool getCrosshairEnabled() => _prefs.getBool(_crosshairKey) ?? false;
  Future<void> setCrosshairEnabled(bool enabled) =>
      _prefs.setBool(_crosshairKey, enabled);

  String getLayout() => _prefs.getString(_layoutKey) ?? 'horizontal';
  Future<void> setLayout(String layout) => _prefs.setString(_layoutKey, layout);

  String getSpacing() => _prefs.getString(_spacingKey) ?? 'normal';
  Future<void> setSpacing(String spacing) =>
      _prefs.setString(_spacingKey, spacing);

    String getReaderHapticsStrength() =>
      _prefs.getString(_readerHapticsKey) ?? 'subtle';
    Future<void> setReaderHapticsStrength(String strength) =>
      _prefs.setString(_readerHapticsKey, strength);
}
