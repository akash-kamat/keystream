import 'package:flutter/material.dart';
import '../../data/models/session_model.dart';
import '../../data/repositories/session_repository.dart';

/// Provider for managing sessions list and CRUD operations
class SessionProvider extends ChangeNotifier {
  final SessionRepository _repository;

  List<SessionModel> _sessions = [];
  bool _isLoading = false;
  String? _error;

  SessionProvider({required SessionRepository repository})
    : _repository = repository;

  // Getters
  List<SessionModel> get sessions => _sessions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _sessions.isEmpty;

  /// Load all sessions from storage
  void loadSessions() {
    _sessions = _repository.getAllSessions();
    notifyListeners();
  }

  /// Create a new session from input text
  Future<SessionModel?> createSession({
    required String text,
    String? title,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final session = await _repository.createSession(text: text, title: title);

      _sessions.insert(0, session);
      _isLoading = false;
      notifyListeners();

      return session;
    } catch (e) {
      _error = 'Failed to create session: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Delete a session
  Future<void> deleteSession(String id) async {
    try {
      await _repository.deleteSession(id);
      _sessions.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete session: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Update session title
  Future<void> updateSessionTitle(String id, String newTitle) async {
    try {
      await _repository.updateSessionTitle(id, newTitle);
      final index = _sessions.indexWhere((s) => s.id == id);
      if (index != -1) {
        _sessions[index] = _sessions[index].copyWith(title: newTitle);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update session: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Mark session as recently played
  Future<void> markAsPlayed(String id) async {
    await _repository.markAsPlayed(id);
    loadSessions(); // Reload to update sort order
  }

  /// Clear all sessions
  Future<void> clearAllSessions() async {
    try {
      await _repository.clearAllSessions();
      _sessions.clear();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear sessions: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Clear any error message
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
