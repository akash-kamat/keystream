import 'package:uuid/uuid.dart';
import '../models/session_model.dart';
import '../services/local_storage_service.dart';
import '../../core/utils/haptics_service.dart';

/// Simple repository for managing reading sessions
class SessionRepository {
  final LocalStorageService _storageService;
  final Uuid _uuid = const Uuid();

  SessionRepository({required LocalStorageService storageService})
    : _storageService = storageService;

  List<SessionModel> getAllSessions() => _storageService.getAllSessions();

  SessionModel? getSession(String id) => _storageService.getSession(id);

  Future<SessionModel> createSession({
    required String text,
    String? title,
    String density = 'medium',
    HapticsStrength hapticsStrength = HapticsStrength.subtle,
  }) async {
    // Return pending session immediately - processing happens in background
    final session = SessionModel(
      id: _uuid.v4(),
      title: title?.isNotEmpty == true
          ? title!
          : _generateTitle(text), // Use raw text for initial title
      originalText: text,
      createdAt: DateTime.now(),
      status: ProcessingStatus.pending,
      progress: 0.0,
      hapticsStrength: hapticsStrength.id,
    );

    await _storageService.saveSession(session);
    return session;
  }

  Future<void> updateSession(SessionModel session) async {
    await _storageService.saveSession(session);
  }

  String _generateTitle(String text) {
    if (text.isEmpty) return 'Untitled';
    final words = text
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2)
        .take(4)
        .toList();
    if (words.isEmpty) return 'Untitled';
    final title = words.join(' ');
    return title.length > 35 ? '${title.substring(0, 32)}...' : title;
  }

  Future<void> updateSessionTitle(String id, String newTitle) async {
    final session = _storageService.getSession(id);
    if (session != null) {
      await _storageService.saveSession(session.copyWith(title: newTitle));
    }
  }

  Future<void> updateSessionTagsAndFolder(
    String id, {
    List<String>? tags,
    String? folder,
  }) async {
    final session = _storageService.getSession(id);
    if (session != null) {
      await _storageService.saveSession(
        session.copyWith(
          tags: tags ?? session.tags,
          folder: folder ?? session.folder,
        ),
      );
    }
  }

  Future<void> updateSessionHaptics(String id, HapticsStrength strength) async {
    final session = _storageService.getSession(id);
    if (session != null) {
      await _storageService.saveSession(
        session.copyWith(hapticsStrength: strength.id),
      );
    }
  }

  Future<void> markAsPlayed(String id) async {
    await _storageService.updateLastPlayed(id);
  }

  Future<void> deleteSession(String id) async {
    await _storageService.deleteSession(id);
  }

  Future<void> clearAllSessions() async {
    await _storageService.clearAllSessions();
  }
}
