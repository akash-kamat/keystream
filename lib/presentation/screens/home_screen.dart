import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/session_card.dart';
import '../widgets/branded_title.dart';
import '../widgets/expandable_fab.dart';
import '../../data/services/file_parsing_service.dart';
import '../../data/services/share_handler_service.dart';
import '../../data/services/firecrawl_service.dart';
import '../../core/utils/haptics_service.dart';
import 'new_session_screen.dart';
import 'player_screen.dart';
import '../../data/models/session_model.dart';
import '../providers/player_provider.dart';
import 'settings_screen.dart';

/// Home screen showing saved sessions library with multi-select support
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSelectionMode = false;
  final Set<String> _selectedIds = {};
  final ShareHandlerService _shareHandlerService = ShareHandlerService();

  @override
  void initState() {
    super.initState();
    // Load sessions when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionProvider>().loadSessions();
      context.read<SessionProvider>().requestPermissions();
      _initShareHandler();
    });
  }

  @override
  void dispose() {
    _shareHandlerService.dispose();
    super.dispose();
  }

  Future<void> _initShareHandler() async {
    await _shareHandlerService.init(
      onText: (text) async {
        if (!mounted) return;
        await _handleTextProcessing(context, text);
      },
      onFile: (path) async {
        if (!mounted) return;
        await _handleSharedFile(context, path);
      },
    );
  }

  Future<void> _handleSharedFile(BuildContext context, String path) async {
    try {
      final fileService = FileParsingService();
      final text = await fileService.parseFileFromPath(path);

      if (text != null && text.isNotEmpty && context.mounted) {
        await _handleTextProcessing(context, text);
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unsupported or empty shared file')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error parsing shared file: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedIds.clear();
      }
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      // Exit selection mode if nothing selected
      if (_selectedIds.isEmpty) {
        _isSelectionMode = false;
      }
    });
  }

  void _selectAll(List<String> allIds) {
    setState(() {
      _selectedIds.addAll(allIds);
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty) return;

    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $count session${count > 1 ? 's' : ''}?'),
        content: Text(
          'Are you sure you want to delete ${count > 1 ? 'these $count sessions' : 'this session'}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<SessionProvider>();
      for (final id in _selectedIds) {
        await provider.deleteSession(id);
      }
      setState(() {
        _selectedIds.clear();
        _isSelectionMode = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted $count session${count > 1 ? 's' : ''}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  HapticsService.tap();
                  _toggleSelectionMode();
                },
              )
            : null,
        title: _isSelectionMode
            ? Text('${_selectedIds.length} selected')
            : const BrandedTitle(),
        actions: _isSelectionMode
            ? [
                Consumer<SessionProvider>(
                  builder: (context, provider, _) => IconButton(
                    icon: const Icon(Icons.select_all),
                    tooltip: 'Select all',
                    onPressed: () {
                      HapticsService.selection();
                      _selectAll(
                        provider.sessions.map((s) => s.id).toList(),
                      );
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: theme.colorScheme.error),
                  tooltip: 'Delete selected',
                  onPressed: _selectedIds.isNotEmpty
                      ? () {
                          HapticsService.tap();
                          _deleteSelected();
                        }
                      : null,
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: 'Settings',
                  onPressed: () {
                    HapticsService.tap();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
      ),
      body: Consumer<SessionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.isEmpty) {
            return _buildEmptyState(context);
          }

          return _buildSessionList(provider, settings.accentColor);
        },
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : ExpandableFab(
              onText: () => _navigateToNewSession(context),
              onUpload: () => _uploadFile(context),
              onUrl: () => _promptForUrl(context),
            ),
    );
  }

  Future<void> _uploadFile(BuildContext context) async {
    try {
      final fileService = FileParsingService();
      final text = await fileService.pickAndParseFile();

      if (text != null && text.isNotEmpty && context.mounted) {
        // Direct processing logic instead of navigating to NewSessionScreen
        await _handleTextProcessing(context, text);
      } else if (text == null) {
        // User canceled, do nothing
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not extract text from file')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error parsing file: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleTextProcessing(BuildContext context, String text) async {
    const kBackgroundThreshold = 10000;
    final sessionProvider = context.read<SessionProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final hapticsStrength = HapticsStrengthX.fromId(
      settingsProvider.readerHapticsStrength,
    );

    if (_isLikelyUrl(text)) {
      await _handleUrlImport(context, text);
      return;
    }

    // Case 1: Long text - Process in background
    if (text.length >= kBackgroundThreshold) {
      await sessionProvider.createSession(
        text: text,
        notify: true,
        hapticsStrength: hapticsStrength,
      );
      if (context.mounted) {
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

    // Case 2: Short text - Process immediately with blocking dialog
    // Show loading dialog
    if (!context.mounted) return;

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
                Text('Preparing session...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final session = await sessionProvider.createSession(
        text: text,
        notify: false,
        hapticsStrength: hapticsStrength,
      );

      if (session == null) throw Exception('Failed to create session');

      if (context.mounted) {
        await _waitForCompletion(context, session.id);
      }
    } catch (e) {
      if (context.mounted) {
        // Close loading dialog if open
        Navigator.of(context, rootNavigator: true).pop();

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
      await _handleUrlImport(
        context,
        url,
      );
    }
  }

  Future<void> _handleUrlImport(
    BuildContext context,
    String url,
  ) async {
    try {
      final service = FirecrawlService();

      if (!context.mounted) return;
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
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      await _handleTextProcessing(context, cleanedText);
    } catch (e) {
      if (context.mounted) {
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

  bool _isLikelyUrl(String text) {
    final trimmed = text.trim();
    final uri = Uri.tryParse(trimmed);
    return uri != null && (uri.isScheme('http') || uri.isScheme('https'));
  }

  Future<void> _waitForCompletion(
    BuildContext context,
    String sessionId,
  ) async {
    final sessionProvider = context.read<SessionProvider>();

    // Poll for completion
    while (context.mounted) {
      await Future.delayed(const Duration(milliseconds: 100));

      try {
        final session = sessionProvider.sessions.firstWhere(
          (s) => s.id == sessionId,
        );

        if (session.status == ProcessingStatus.completed) {
          if (!context.mounted) return;

          // Close loading dialog
          Navigator.of(context, rootNavigator: true).pop();

          // Prepare player
          final playerProvider = context.read<PlayerProvider>();
          final settingsProvider = context.read<SettingsProvider>();

          playerProvider.loadSession(
            session,
            startingWpm: settingsProvider.defaultWpm,
          );

          // Navigate to player
          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PlayerScreen()),
            );
          }
          return;
        } else if (session.status == ProcessingStatus.failed) {
          if (!context.mounted) return;

          // Close loading dialog
          Navigator.of(context, rootNavigator: true).pop();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(session.errorMessage ?? 'Processing failed'),
            ),
          );
          return;
        }
      } catch (e) {
        // Session might not be in the list yet or other error
        continue;
      }
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 80,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No sessions yet',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(
              'Paste any text to extract key ideas\nand start speed reading',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _navigateToNewSession(context),
              icon: const Icon(Icons.add),
              label: const Text('Create your first session'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionList(SessionProvider provider, Color accentColor) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: provider.sessions.length,
      itemBuilder: (context, index) {
        final session = provider.sessions[index];
        final isSelected = _selectedIds.contains(session.id);

        return GestureDetector(
          onLongPress: () {
            if (!_isSelectionMode) {
              HapticsService.selection();
              setState(() {
                _isSelectionMode = true;
                _selectedIds.add(session.id);
              });
            }
          },
          child: _isSelectionMode
              ? _buildSelectableCard(session, isSelected, accentColor)
              : SessionCard(
                  session: session,
                  onDelete: () =>
                      _confirmDelete(context, session.id, session.title),
                ),
        );
      },
    );
  }

  Widget _buildSelectableCard(
    dynamic session,
    bool isSelected,
    Color accentColor,
  ) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: isSelected
          ? accentColor.withValues(alpha: 0.15)
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: accentColor, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          HapticsService.selection();
          _toggleSelection(session.id);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? accentColor : Colors.transparent,
                  border: Border.all(
                    color: isSelected ? accentColor : theme.dividerColor,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.originalText.split(RegExp(r'\\s+')).length} words',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToNewSession(BuildContext context) {
    HapticsService.tap();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewSessionScreen()),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String id,
    String title,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text('Are you sure you want to delete "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<SessionProvider>().deleteSession(id);
    }
  }
}
