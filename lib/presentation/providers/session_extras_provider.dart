import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/highlight_model.dart';
import '../../data/models/bookmark_model.dart';
import '../../data/models/note_model.dart';
import '../../data/services/local_storage_service.dart';

class SessionExtrasProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  final Uuid _uuid = const Uuid();

  List<HighlightModel> _highlights = [];
  List<BookmarkModel> _bookmarks = [];
  List<NoteModel> _notes = [];
  String? _activeSessionId;
  List<BookmarkModel> _allBookmarks = [];
  List<HighlightModel> _allHighlights = [];
  List<NoteModel> _allNotes = [];

  SessionExtrasProvider({required LocalStorageService storage})
      : _storage = storage;

  List<HighlightModel> get highlights => _highlights;
  List<BookmarkModel> get bookmarks => _bookmarks;
  List<NoteModel> get notes => _notes;
  List<BookmarkModel> get allBookmarks => _allBookmarks;
  List<HighlightModel> get allHighlights => _allHighlights;
  List<NoteModel> get allNotes => _allNotes;

  void loadForSession(String sessionId) {
    _activeSessionId = sessionId;
    _highlights = _storage.getHighlights(sessionId);
    _bookmarks = _storage.getBookmarks(sessionId);
    _notes = _storage.getNotes(sessionId);
    notifyListeners();
  }

  void loadAll() {
    _allBookmarks = _storage.getAllBookmarks();
    _allHighlights = _storage.getAllHighlights();
    _allNotes = _storage.getAllNotes();
    notifyListeners();
  }

  void _ensureSessionLoaded(String sessionId) {
    if (_activeSessionId != sessionId) {
      loadForSession(sessionId);
    }
  }

  Future<void> addHighlight({
    required String sessionId,
    required int startIndex,
    required int endIndex,
    required int color,
  }) async {
    _ensureSessionLoaded(sessionId);
    final highlight = HighlightModel(
      id: _uuid.v4(),
      sessionId: sessionId,
      startIndex: startIndex,
      endIndex: endIndex,
      color: color,
      createdAt: DateTime.now(),
    );
    await _storage.saveHighlight(highlight);
    _highlights.insert(0, highlight);
    _allHighlights.insert(0, highlight);
    notifyListeners();
  }

  Future<void> deleteHighlight(String id) async {
    await _storage.deleteHighlight(id);
    _highlights.removeWhere((h) => h.id == id);
    _allHighlights.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  Future<void> addBookmark({
    required String sessionId,
    required int wordIndex,
    String? label,
  }) async {
    _ensureSessionLoaded(sessionId);
    final bookmark = BookmarkModel(
      id: _uuid.v4(),
      sessionId: sessionId,
      wordIndex: wordIndex,
      label: label,
      createdAt: DateTime.now(),
    );
    await _storage.saveBookmark(bookmark);
    _bookmarks.insert(0, bookmark);
    _allBookmarks.insert(0, bookmark);
    notifyListeners();
  }

  Future<void> deleteBookmark(String id) async {
    await _storage.deleteBookmark(id);
    _bookmarks.removeWhere((b) => b.id == id);
    _allBookmarks.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  Future<void> addNote({
    required String sessionId,
    required String text,
  }) async {
    _ensureSessionLoaded(sessionId);
    final note = NoteModel(
      id: _uuid.v4(),
      sessionId: sessionId,
      text: text,
      createdAt: DateTime.now(),
    );
    await _storage.saveNote(note);
    _notes.insert(0, note);
    _allNotes.insert(0, note);
    notifyListeners();
  }

  Future<void> updateNote({
    required String id,
    required String sessionId,
    required String text,
  }) async {
    _ensureSessionLoaded(sessionId);
    final note = NoteModel(
      id: id,
      sessionId: sessionId,
      text: text,
      createdAt: DateTime.now(),
    );
    await _storage.saveNote(note);
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notes[index] = note;
      final allIndex = _allNotes.indexWhere((n) => n.id == id);
      if (allIndex != -1) {
        _allNotes[allIndex] = note;
      }
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    await _storage.deleteNote(id);
    _notes.removeWhere((n) => n.id == id);
    _allNotes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}
