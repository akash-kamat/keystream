import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/session_provider.dart';
import '../providers/player_provider.dart';
import '../../data/models/session_model.dart';
import 'player_screen.dart';
import '../../core/utils/haptics_service.dart';
import '../../data/services/firecrawl_service.dart';

/// Screen for creating a new reading session
class NewSessionScreen extends StatefulWidget {
  final String? initialText;

  const NewSessionScreen({super.key, this.initialText});

  @override
  State<NewSessionScreen> createState() => _NewSessionScreenState();
}

class _NewSessionScreenState extends State<NewSessionScreen> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Session'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            HapticsService.tap();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info tip
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: settings.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: settings.accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 18,
                            color: settings.accentColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your text will be summarized by AI before streaming',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: settings.accentColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Text input
                    TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        labelText: 'Text',
                        hintText: 'Paste your article or notes here…',
                        alignLabelWithHint: true,
                      ),
                      maxLines: 16,
                      minLines: 12,
                      textCapitalization: TextCapitalization.sentences,
                    ),
                    const SizedBox(height: 16),

                      // Import from URL
                      OutlinedButton.icon(
                        onPressed: () => _promptForUrl(context),
                        icon: const Icon(Icons.link_rounded),
                        label: const Text('Import from URL'),
                      ),
                      const SizedBox(height: 16),

                    // Word count
                    ValueListenableBuilder(
                      valueListenable: _textController,
                      builder: (context, value, _) {
                        final wordCount = value.text.trim().isEmpty
                            ? 0
                            : value.text.split(RegExp(r'\s+')).length;
                        return Text(
                          '$wordCount words',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Bottom actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.dividerColor, width: 1),
                ),
              ),
              child: ValueListenableBuilder(
                valueListenable: _textController,
                builder: (context, value, _) {
                  final hasText = value.text.trim().isNotEmpty;
                  return Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: hasText
                              ? () {
                                  HapticsService.tap();
                                  _textController.clear();
                                }
                              : null,
                          child: const Text('Clear'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: hasText && !_isProcessing
                              ? () {
                                  HapticsService.tap();
                                  _startProcessing();
                                }
                              : null,
                          icon: _isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.play_arrow),
                          label: Text(
                            _isProcessing ? 'Summarizing...' : 'Start Reading',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isProcessing = false;

  Future<void> _startProcessing() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    final sessionProvider = context.read<SessionProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final hapticsStrength = HapticsStrengthX.fromId(
      settingsProvider.readerHapticsStrength,
    );
    const kBackgroundThreshold = 10000;

    // For long texts, use background processing
    if (text.length >= kBackgroundThreshold) {
      // Create session with notification enabled for background processing
      await sessionProvider.createSession(
        text: text,
        notify: true,
        hapticsStrength: hapticsStrength,
      );
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Summarizing in background... You will be notified when ready.',
            ),
            duration: Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    // For short texts, process inline "instantaneously"
    setState(() => _isProcessing = true);

    try {
      // Create session without notification for foreground processing
      final session = await sessionProvider.createSession(
        text: text,
        notify: false,
        hapticsStrength: hapticsStrength,
      );

      if (session == null) {
        throw Exception('Failed to create session');
      }

      // Wait for completion
      if (mounted) {
        _waitForCompletion(session.id);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _promptForUrl(BuildContext context) async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import from URL'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'https://...'),
          keyboardType: TextInputType.url,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (url != null && url.isNotEmpty && context.mounted) {
      await _handleUrlImport(context, url);
    }
  }

  Future<void> _handleUrlImport(BuildContext context, String url) async {
    try {
      final service = FirecrawlService();
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Importing article...'),
                ],
              ),
            ),
          ),
        ),
      );

      final cleanedText = await service.scrapeToCleanText(url);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      setState(() {
        _textController.text = cleanedText;
      });
    } catch (e) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to import URL: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _waitForCompletion(String sessionId) async {
    final sessionProvider = context.read<SessionProvider>();

    // Check every 100ms
    while (mounted) {
      await Future.delayed(const Duration(milliseconds: 100));

      final session = sessionProvider.sessions.firstWhere(
        (s) => s.id == sessionId,
        orElse: () => throw Exception('Session not found'),
      );

      if (session.status == ProcessingStatus.completed) {
        if (!mounted) return;

        final playerProvider = context.read<PlayerProvider>();
        final settingsProvider = context.read<SettingsProvider>();

        playerProvider.loadSession(
          session,
          startingWpm: settingsProvider.defaultWpm,
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
          (route) => route.isFirst,
        );
        return;
      } else if (session.status == ProcessingStatus.failed) {
        if (!mounted) return;
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(session.errorMessage ?? 'Processing failed')),
        );
        return;
      }
    }
  }
}
