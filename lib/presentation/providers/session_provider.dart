import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../data/models/session_model.dart';
import '../../data/repositories/session_repository.dart';
import '../../data/services/summary_service.dart';
import '../../core/utils/logger.dart';
import '../../core/utils/haptics_service.dart';

/// Provider for managing sessions list and CRUD operations
class SessionProvider extends ChangeNotifier {
  final SessionRepository _repository;
  final SummaryService _summaryService = SummaryService();
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  List<SessionModel> _sessions = [];
  bool _isLoading = false;
  String? _error;

  SessionProvider({required SessionRepository repository})
    : _repository = repository {
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    // Basic initialization - platform specific packages handle the rest usually
    const initSettings = InitializationSettings(android: androidSettings);
    try {
      await _notifications.initialize(initSettings);
    } catch (e) {
      Logger.error('Notification init failed: $e', 'SessionProvider');
    }
  }

  Future<void> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    await androidImplementation?.requestNotificationsPermission();
  }

  Future<void> _processSession(
    SessionModel session, {
    bool notify = true,
  }) async {
    try {
      Logger.info(
        'Starting processing for session: ${session.id} (notify: $notify)',
        'SessionProvider',
      );
      _updateSessionStatus(session, ProcessingStatus.processing, 0.0);

      final summary = await _summaryService.summarizeLargeText(
        session.originalText,
        onProgress: (p) {
          _updateSessionStatus(session, ProcessingStatus.processing, p);
        },
      );

      final summaryPreview = summary.length > 100
          ? summary.substring(0, 100)
          : summary;
      Logger.info(
        'Summary length: ${summary.length}, Original length: ${session.originalText.length}. Content: $summaryPreview...',
        'SessionProvider',
      );

      final updatedSession = session.copyWith(
        originalText: summary,
        status: ProcessingStatus.completed,
        progress: 1.0,
      );

      await _repository.updateSession(updatedSession);

      // Update local list
      final index = _sessions.indexWhere((s) => s.id == session.id);
      if (index != -1) {
        _sessions[index] = updatedSession;
        notifyListeners();
      }

      if (notify) {
        await _showNotification(updatedSession.title);
      }
      Logger.success(
        'Session processing completed: ${session.id}',
        'SessionProvider',
      );
    } catch (e) {
      Logger.error(
        'Processing error for session ${session.id}: $e',
        'SessionProvider',
      );
      _updateSessionStatus(
        session,
        ProcessingStatus.failed,
        0.0,
        error: 'Summarization failed: $e',
      );
    }
  }

  Future<void> _showNotification(String title) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'processing_channel',
        'Processing Status',
        channelDescription: 'Notifications for file parsing status',
        importance: Importance.low,
      );
      const details = NotificationDetails(android: androidDetails);
      await _notifications.show(
        0,
        'Ready to Read',
        '$title is ready.',
        details,
      );
    } catch (e) {
      Logger.error('Notification failed: $e', 'SessionProvider');
    }
  }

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
    bool notify = true,
    HapticsStrength hapticsStrength = HapticsStrength.subtle,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Repository now returns a pending session immediately
      final session = await _repository.createSession(
        text: text,
        title: title,
        hapticsStrength: hapticsStrength,
      );

      _sessions.insert(0, session);
      _isLoading = false;
      notifyListeners();

      // Start background processing
      _processSession(session, notify: notify);

      return session;
    } catch (e) {
      _error = 'Failed to create session: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> updateSessionHaptics(
    String id,
    HapticsStrength strength,
  ) async {
    try {
      await _repository.updateSessionHaptics(id, strength);
      final index = _sessions.indexWhere((s) => s.id == id);
      if (index != -1) {
        _sessions[index] = _sessions[index].copyWith(
          hapticsStrength: strength.id,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update haptics: ${e.toString()}';
      notifyListeners();
    }
  }

  void _updateSessionStatus(
    SessionModel session,
    ProcessingStatus status,
    double progress, {
    String? error,
  }) {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        status: status,
        progress: progress,
        errorMessage: error,
      );
      _sessions[index] = updated;

      // Update DB less frequently? Or always?
      // For safety, save status changes.
      _repository.updateSession(updated);

      notifyListeners();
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

  Future<void> updateSessionTagsAndFolder(
    String id, {
    List<String>? tags,
    String? folder,
  }) async {
    try {
      await _repository.updateSessionTagsAndFolder(
        id,
        tags: tags,
        folder: folder,
      );
      final index = _sessions.indexWhere((s) => s.id == id);
      if (index != -1) {
        _sessions[index] = _sessions[index].copyWith(
          tags: tags ?? _sessions[index].tags,
          folder: folder ?? _sessions[index].folder,
        );
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to update tags/folder: ${e.toString()}';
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
