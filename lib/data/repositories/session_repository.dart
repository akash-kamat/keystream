import 'package:uuid/uuid.dart';
import '../models/session_model.dart';
import '../services/local_storage_service.dart';
import '../services/summary_service.dart';

/// Simple repository for managing reading sessions
class SessionRepository {
  final LocalStorageService _storageService;
  final SummaryService _summaryService = SummaryService();
  final Uuid _uuid = const Uuid();

  SessionRepository({required LocalStorageService storageService})
    : _storageService = storageService;

  List<SessionModel> getAllSessions() => _storageService.getAllSessions();

  SessionModel? getSession(String id) => _storageService.getSession(id);

  Future<SessionModel> createSession({
    required String text,
    String? title,
    String density = 'medium',
  }) async {
    // Summarize the text first
    final summarizedText = await _summaryService.summarize(text);

    final session = SessionModel(
      id: _uuid.v4(),
      title: title?.isNotEmpty == true
          ? title!
          : _generateTitle(summarizedText),
      originalText: summarizedText, // Store summarized text
      createdAt: DateTime.now(),
    );

    await _storageService.saveSession(session);
    return session;
  }

  String _generateTitle(String text) {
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
