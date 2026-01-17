import 'dart:async';
import 'package:share_handler/share_handler.dart';

/// Handles incoming share intents (text/files) via share_handler.
class ShareHandlerService {
  final ShareHandlerPlatform _handler = ShareHandlerPlatform.instance;
  StreamSubscription<SharedMedia>? _subscription;
  String? _lastSignature;

  Future<void> init({
    required Future<void> Function(String text) onText,
    required Future<void> Function(String path) onFile,
  }) async {
    final initial = await _handler.getInitialSharedMedia();
    if (initial != null) {
      await _processSharedMedia(initial, onText: onText, onFile: onFile);
    }

    _subscription = _handler.sharedMediaStream.listen((media) {
      _processSharedMedia(media, onText: onText, onFile: onFile);
    });
  }

  Future<void> _processSharedMedia(
    SharedMedia media, {
    required Future<void> Function(String text) onText,
    required Future<void> Function(String path) onFile,
  }) async {
    final signature = _buildSignature(media);
    if (signature == _lastSignature) return;
    _lastSignature = signature;

    final content = media.content?.trim();
    if (content != null && content.isNotEmpty) {
      await onText(content);
    }

    final attachments = media.attachments ?? [];
    for (final attachment in attachments) {
      final path = attachment?.path;
      if (path != null && path.isNotEmpty) {
        await onFile(path);
      }
    }
  }

  String _buildSignature(SharedMedia media) {
    final buffer = StringBuffer();
    buffer.write(media.content ?? '');
    final attachments = media.attachments ?? [];
    for (final attachment in attachments) {
      buffer.write('|');
      buffer.write(attachment?.path ?? '');
    }
    return buffer.toString();
  }

  void dispose() {
    _subscription?.cancel();
  }
}
