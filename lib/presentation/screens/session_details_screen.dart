import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../data/models/session_model.dart';
import '../providers/session_extras_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import 'player_screen.dart';
import '../../core/utils/haptics_service.dart';
import '../providers/session_provider.dart';

class SessionDetailsScreen extends StatefulWidget {
  final SessionModel session;

  const SessionDetailsScreen({super.key, required this.session});

  @override
  State<SessionDetailsScreen> createState() => _SessionDetailsScreenState();
}

class _SessionDetailsScreenState extends State<SessionDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionExtrasProvider>().loadForSession(widget.session.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final extras = context.watch<SessionExtrasProvider>();
    final theme = Theme.of(context);
    final words = _words(widget.session.originalText);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: 'Export summary + notes',
            onPressed: () => _exportSummary(context, extras),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionHeader('Folder & Tags', theme),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.session.folder?.isNotEmpty == true
                      ? widget.session.folder!
                      : 'No folder',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: () => _editFolder(context),
                child: const Text('Edit folder'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.session.tags.isEmpty
                ? [
                    Text(
                      'No tags',
                      style: theme.textTheme.bodySmall,
                    ),
                  ]
                : widget.session.tags
                    .map(
                      (tag) => Chip(
                        label: Text(tag),
                        onDeleted: () => _removeTag(context, tag),
                      ),
                    )
                    .toList(),
          ),
          TextButton.icon(
            onPressed: () => _addTags(context),
            icon: const Icon(Icons.add),
            label: const Text('Add tags'),
          ),
          const SizedBox(height: 24),
          Text('Summary', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(widget.session.originalText),
          const SizedBox(height: 24),

          _sectionHeader('Bookmarks', theme),
          const SizedBox(height: 8),
          if (extras.bookmarks.isEmpty)
            Text('No bookmarks yet', style: theme.textTheme.bodySmall)
          else
            ...extras.bookmarks.map((b) {
              final word = b.wordIndex < words.length
                  ? words[b.wordIndex]
                  : 'Word ${b.wordIndex + 1}';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(word),
                subtitle: Text('Position ${b.wordIndex + 1}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => extras.deleteBookmark(b.id),
                ),
                onTap: () => _openAtWord(context, b.wordIndex),
              );
            }),
          const SizedBox(height: 24),

          _sectionHeader('Highlights', theme),
          const SizedBox(height: 8),
          if (extras.highlights.isEmpty)
            Text('No highlights yet', style: theme.textTheme.bodySmall)
          else
            ...extras.highlights.map((h) {
              final start = h.startIndex < words.length
                  ? words[h.startIndex]
                  : 'Word ${h.startIndex + 1}';
              final end = h.endIndex < words.length
                  ? words[h.endIndex]
                  : 'Word ${h.endIndex + 1}';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(start == end ? start : '$start … $end'),
                subtitle: Text('Words ${h.startIndex + 1}-${h.endIndex + 1}'),
                leading: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Color(h.color),
                    shape: BoxShape.circle,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => extras.deleteHighlight(h.id),
                ),
              );
            }),
          const SizedBox(height: 24),

          Row(
            children: [
              _sectionHeader('Notes', theme),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.add_comment),
                tooltip: 'Add note',
                onPressed: () => _addNote(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (extras.notes.isEmpty)
            Text('No notes yet', style: theme.textTheme.bodySmall)
          else
            ...extras.notes.map((n) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(n.text),
                subtitle: Text(_formatDate(n.createdAt)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => extras.deleteNote(n.id),
                ),
                onTap: () => _editNote(context, n.id, n.text),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _editFolder(BuildContext context) async {
    final controller = TextEditingController(text: widget.session.folder ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Folder name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (value == null) return;
    await context.read<SessionProvider>().updateSessionTagsAndFolder(
          widget.session.id,
          folder: value.isEmpty ? null : value,
        );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _addTags(BuildContext context) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add tags'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Comma separated tags',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (value == null || value.isEmpty) return;
    final newTags = value
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();

    final merged = {...widget.session.tags, ...newTags}.toList();
    await context.read<SessionProvider>().updateSessionTagsAndFolder(
          widget.session.id,
          tags: merged,
        );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _removeTag(BuildContext context, String tag) async {
    final updated = widget.session.tags.where((t) => t != tag).toList();
    await context.read<SessionProvider>().updateSessionTagsAndFolder(
          widget.session.id,
          tags: updated,
        );
    if (mounted) {
      setState(() {});
    }
  }

  Widget _sectionHeader(String title, ThemeData theme) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  List<String> _words(String text) {
    return text
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  Future<void> _openAtWord(BuildContext context, int index) async {
    final playerProvider = context.read<PlayerProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final sessionProvider = context.read<SessionProvider>();

    playerProvider.loadSession(
      widget.session,
      startingWpm: settingsProvider.defaultWpm,
    );
    playerProvider.jumpTo(index);
    sessionProvider.markAsPlayed(widget.session.id);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }

  Future<void> _addNote(BuildContext context) async {
    final controller = TextEditingController();
    final text = await _noteDialog(context, controller, 'Add note');
    if (text == null || text.trim().isEmpty) return;

    await context.read<SessionExtrasProvider>().addNote(
          sessionId: widget.session.id,
          text: text.trim(),
        );
  }

  Future<void> _editNote(
    BuildContext context,
    String id,
    String initial,
  ) async {
    final controller = TextEditingController(text: initial);
    final text = await _noteDialog(context, controller, 'Edit note');
    if (text == null || text.trim().isEmpty) return;

    await context.read<SessionExtrasProvider>().updateNote(
          id: id,
          sessionId: widget.session.id,
          text: text.trim(),
        );
  }

  Future<String?> _noteDialog(
    BuildContext context,
    TextEditingController controller,
    String title,
  ) {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'Write your note...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportSummary(
    BuildContext context,
    SessionExtrasProvider extras,
  ) async {
    final buffer = StringBuffer();
    buffer.writeln(widget.session.title);
    buffer.writeln();
    buffer.writeln('Summary:');
    buffer.writeln(widget.session.originalText);
    buffer.writeln();

    if (extras.notes.isNotEmpty) {
      buffer.writeln('Notes:');
      for (final note in extras.notes) {
        buffer.writeln('- ${note.text}');
      }
      buffer.writeln();
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (context.mounted) {
      HapticsService.success();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Summary + notes copied')),
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}
