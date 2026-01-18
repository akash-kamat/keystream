import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/session_model.dart';
import '../models/highlight_model.dart';
import '../models/bookmark_model.dart';
import '../models/note_model.dart';

/// Storage service using Hive (migrates from SharedPreferences on first run).
class LocalStorageService {
  static const String _sessionsBoxName = 'sessions_box';
  static const String _settingsBoxName = 'settings_box';
  static const String _highlightsBoxName = 'highlights_box';
  static const String _bookmarksBoxName = 'bookmarks_box';
  static const String _notesBoxName = 'notes_box';
  static const String _foldersBoxName = 'folders_box';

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

  late Box<SessionModel> _sessionsBox;
  late Box _settingsBox;
  late Box<HighlightModel> _highlightsBox;
  late Box<BookmarkModel> _bookmarksBox;
  late Box<NoteModel> _notesBox;
  late Box<String> _foldersBox;

  Future<void> init() async {
    _sessionsBox = await Hive.openBox<SessionModel>(_sessionsBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
    _highlightsBox = await Hive.openBox<HighlightModel>(_highlightsBoxName);
    _bookmarksBox = await Hive.openBox<BookmarkModel>(_bookmarksBoxName);
    _notesBox = await Hive.openBox<NoteModel>(_notesBoxName);
    _foldersBox = await Hive.openBox<String>(_foldersBoxName);

    await _migrateFromSharedPreferencesIfNeeded();
  }

  Future<void> _migrateFromSharedPreferencesIfNeeded() async {
    if (_sessionsBox.isNotEmpty || _settingsBox.isNotEmpty) return;

    final prefs = await SharedPreferences.getInstance();

    final jsonString = prefs.getString(_sessionsKey);
    if (jsonString != null) {
      try {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        for (final json in jsonList) {
          final session = SessionModel.fromJson(
            json as Map<String, dynamic>,
          );
          await _sessionsBox.put(session.id, session);
        }
        await prefs.remove(_sessionsKey);
      } catch (_) {}
    }

    // Settings migration
    if (prefs.containsKey(_defaultWpmKey)) {
      _settingsBox.put(_defaultWpmKey, prefs.getInt(_defaultWpmKey));
    }
    if (prefs.containsKey(_themePresetKey)) {
      _settingsBox.put(_themePresetKey, prefs.getString(_themePresetKey));
    }
    if (prefs.containsKey(_followSystemKey)) {
      _settingsBox.put(_followSystemKey, prefs.getBool(_followSystemKey));
    }
    if (prefs.containsKey(_readerBgKey)) {
      _settingsBox.put(_readerBgKey, prefs.getInt(_readerBgKey));
    }
    if (prefs.containsKey(_typographyKey)) {
      _settingsBox.put(_typographyKey, prefs.getString(_typographyKey));
    }
    if (prefs.containsKey(_crosshairKey)) {
      _settingsBox.put(_crosshairKey, prefs.getBool(_crosshairKey));
    }
    if (prefs.containsKey(_layoutKey)) {
      _settingsBox.put(_layoutKey, prefs.getString(_layoutKey));
    }
    if (prefs.containsKey(_spacingKey)) {
      _settingsBox.put(_spacingKey, prefs.getString(_spacingKey));
    }
    if (prefs.containsKey(_readerHapticsKey)) {
      _settingsBox.put(_readerHapticsKey, prefs.getString(_readerHapticsKey));
    }

    await prefs.remove(_defaultWpmKey);
    await prefs.remove(_themePresetKey);
    await prefs.remove(_followSystemKey);
    await prefs.remove(_readerBgKey);
    await prefs.remove(_typographyKey);
    await prefs.remove(_crosshairKey);
    await prefs.remove(_layoutKey);
    await prefs.remove(_spacingKey);
    await prefs.remove(_readerHapticsKey);
  }

  // Sessions
  List<SessionModel> getAllSessions() {
    final sessions = _sessionsBox.values.toList();
    sessions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sessions;
  }

  SessionModel? getSession(String id) => _sessionsBox.get(id);

  Future<void> saveSession(SessionModel session) async {
    await _sessionsBox.put(session.id, session);
  }

  Future<void> deleteSession(String id) async {
    await _sessionsBox.delete(id);
    await _deleteExtrasForSession(id);
  }

  Future<void> clearAllSessions() async {
    await _sessionsBox.clear();
    await _highlightsBox.clear();
    await _bookmarksBox.clear();
    await _notesBox.clear();
  }

  Future<void> updateLastPlayed(String id) async {
    final session = getSession(id);
    if (session != null) {
      await saveSession(session.copyWith(lastPlayedAt: DateTime.now()));
    }
  }

  // Theme Settings
  String getThemePresetId() =>
      _settingsBox.get(_themePresetKey, defaultValue: 'pure_white') as String;
  Future<void> setThemePresetId(String id) =>
      _settingsBox.put(_themePresetKey, id);

  bool getFollowSystemTheme() =>
      _settingsBox.get(_followSystemKey, defaultValue: true) as bool;
  Future<void> setFollowSystemTheme(bool follow) =>
      _settingsBox.put(_followSystemKey, follow);

  // General Settings
  int getDefaultWpm() =>
      _settingsBox.get(_defaultWpmKey, defaultValue: 360) as int;
  Future<void> setDefaultWpm(int wpm) => _settingsBox.put(_defaultWpmKey, wpm);

  // Reader Settings
  int getReaderBackground() =>
      _settingsBox.get(_readerBgKey, defaultValue: 0xFF000000) as int;
  Future<void> setReaderBackground(int color) =>
      _settingsBox.put(_readerBgKey, color);

  String getTypography() =>
      _settingsBox.get(_typographyKey, defaultValue: '') as String;
  Future<void> setTypography(String font) =>
      _settingsBox.put(_typographyKey, font);

  bool getCrosshairEnabled() =>
      _settingsBox.get(_crosshairKey, defaultValue: false) as bool;
  Future<void> setCrosshairEnabled(bool enabled) =>
      _settingsBox.put(_crosshairKey, enabled);

  String getLayout() =>
      _settingsBox.get(_layoutKey, defaultValue: 'horizontal') as String;
  Future<void> setLayout(String layout) => _settingsBox.put(_layoutKey, layout);

  String getSpacing() =>
      _settingsBox.get(_spacingKey, defaultValue: 'normal') as String;
  Future<void> setSpacing(String spacing) =>
      _settingsBox.put(_spacingKey, spacing);

  String getReaderHapticsStrength() =>
      _settingsBox.get(_readerHapticsKey, defaultValue: 'subtle') as String;
  Future<void> setReaderHapticsStrength(String strength) =>
      _settingsBox.put(_readerHapticsKey, strength);

  // Highlights
  List<HighlightModel> getHighlights(String sessionId) {
    return _highlightsBox.values
        .where((h) => h.sessionId == sessionId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveHighlight(HighlightModel highlight) async {
    await _highlightsBox.put(highlight.id, highlight);
  }

  Future<void> deleteHighlight(String id) async {
    await _highlightsBox.delete(id);
  }

  List<HighlightModel> getAllHighlights() {
    return _highlightsBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Bookmarks
  List<BookmarkModel> getBookmarks(String sessionId) {
    return _bookmarksBox.values
        .where((b) => b.sessionId == sessionId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveBookmark(BookmarkModel bookmark) async {
    await _bookmarksBox.put(bookmark.id, bookmark);
  }

  Future<void> deleteBookmark(String id) async {
    await _bookmarksBox.delete(id);
  }

  List<BookmarkModel> getAllBookmarks() {
    return _bookmarksBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Notes
  List<NoteModel> getNotes(String sessionId) {
    return _notesBox.values
        .where((n) => n.sessionId == sessionId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveNote(NoteModel note) async {
    await _notesBox.put(note.id, note);
  }

  Future<void> deleteNote(String id) async {
    await _notesBox.delete(id);
  }

  List<NoteModel> getAllNotes() {
    return _notesBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Folders
  List<String> getFolders() {
    final list = _foldersBox.values.toSet().toList();
    list.sort();
    return list;
  }

  Future<void> addFolder(String name) async {
    await _foldersBox.put(name, name);
  }

  Future<void> deleteFolder(String name) async {
    await _foldersBox.delete(name);
  }

  Future<void> _deleteExtrasForSession(String sessionId) async {
    final highlights = _highlightsBox.values
        .where((h) => h.sessionId == sessionId)
        .map((h) => h.id)
        .toList();
    for (final id in highlights) {
      await _highlightsBox.delete(id);
    }

    final bookmarks = _bookmarksBox.values
        .where((b) => b.sessionId == sessionId)
        .map((b) => b.id)
        .toList();
    for (final id in bookmarks) {
      await _bookmarksBox.delete(id);
    }

    final notes = _notesBox.values
        .where((n) => n.sessionId == sessionId)
        .map((n) => n.id)
        .toList();
    for (final id in notes) {
      await _notesBox.delete(id);
    }
  }
}
