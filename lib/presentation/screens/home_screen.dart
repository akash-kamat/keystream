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
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedTag = 'all';
  String _selectedFolder = 'all';
  String _sortMode = 'created';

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
    _searchController.dispose();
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
    final allSessions = provider.sessions;
    final sessions = _applyFiltersAndSort(allSessions);
    final recent = allSessions
        .where((s) => s.lastPlayedAt != null)
        .toList()
      ..sort(
        (a, b) =>
            b.lastPlayedAt!.compareTo(a.lastPlayedAt ?? DateTime(0)),
      );

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: sessions.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildLibraryHeader(recent, allSessions);
        }
        final session = sessions[index - 1];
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

  Widget _buildLibraryHeader(
    List<SessionModel> recent,
    List<SessionModel> allSessions,
  ) {
    final folders = _foldersFromSessions(allSessions);
    final tags = _tagsFromSessions(allSessions);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              hintText: 'Search sessions',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value.trim());
            },
          ),
        ),
        const SizedBox(height: 8),
        if (recent.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Continue reading',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemCount: recent.take(10).length,
              itemBuilder: (context, index) {
                final session = recent[index];
                return _RecentCard(session: session);
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                label: 'All folders',
                selected: _selectedFolder == 'all',
                onTap: () => setState(() => _selectedFolder = 'all'),
              ),
              ...folders.map(
                (folder) => _buildFilterChip(
                  label: folder,
                  selected: _selectedFolder == folder,
                  onTap: () => setState(() => _selectedFolder = folder),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                label: 'All tags',
                selected: _selectedTag == 'all',
                onTap: () => setState(() => _selectedTag = 'all'),
              ),
              ...tags.map(
                (tag) => _buildFilterChip(
                  label: tag,
                  selected: _selectedTag == tag,
                  onTap: () => setState(() => _selectedTag = tag),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(
                'Sort by',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _sortMode,
                items: const [
                  DropdownMenuItem(value: 'created', child: Text('Newest')),
                  DropdownMenuItem(value: 'lastPlayed', child: Text('Recent')),
                  DropdownMenuItem(value: 'length', child: Text('Length')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _sortMode = value);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  List<SessionModel> _applyFiltersAndSort(List<SessionModel> sessions) {
    var result = sessions;

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((s) {
        final title = s.title.toLowerCase();
        final text = s.originalText.toLowerCase();
        return title.contains(query) || text.contains(query);
      }).toList();
    }

    if (_selectedFolder != 'all') {
      result = result
          .where((s) => (s.folder ?? '').toLowerCase() ==
              _selectedFolder.toLowerCase())
          .toList();
    }

    if (_selectedTag != 'all') {
      result = result
          .where((s) => s.tags.any((t) => t == _selectedTag))
          .toList();
    }

    if (_sortMode == 'lastPlayed') {
      result.sort((a, b) {
        final aDate = a.lastPlayedAt ?? DateTime(0);
        final bDate = b.lastPlayedAt ?? DateTime(0);
        return bDate.compareTo(aDate);
      });
    } else if (_sortMode == 'length') {
      result.sort((a, b) =>
          _wordCount(b.originalText).compareTo(_wordCount(a.originalText)));
    } else {
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return result;
  }

  int _wordCount(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  List<String> _foldersFromSessions(List<SessionModel> sessions) {
    final folders = sessions
        .map((s) => s.folder)
        .where((f) => f != null && f!.trim().isNotEmpty)
        .map((f) => f!.trim())
        .toSet()
        .toList();
    folders.sort();
    return folders;
  }

  List<String> _tagsFromSessions(List<SessionModel> sessions) {
    final tags = <String>{};
    for (final session in sessions) {
      tags.addAll(session.tags);
    }
    final list = tags.toList();
    list.sort();
    return list;
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Chip(
        label: Text(label),
        backgroundColor: selected
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
            : null,
      ),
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

class _RecentCard extends StatelessWidget {
  final SessionModel session;

  const _RecentCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        final playerProvider = context.read<PlayerProvider>();
        final settingsProvider = context.read<SettingsProvider>();
        final sessionProvider = context.read<SessionProvider>();

        playerProvider.loadSession(
          session,
          startingWpm: settingsProvider.defaultWpm,
        );
        sessionProvider.markAsPlayed(session.id);

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 200,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
            const Spacer(),
            Text(
              'Last read',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
