import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import 'processing_screen.dart';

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
          onPressed: () => Navigator.pop(context),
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
                              ? () => _textController.clear()
                              : null,
                          child: const Text('Clear'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: hasText ? _startProcessing : null,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start Reading'),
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

  void _startProcessing() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProcessingScreen(text: text)),
    );
  }
}
