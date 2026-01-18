import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/session_model.dart';
import '../providers/session_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import 'player_screen.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  String _selectedFolder = 'Unsorted';
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionProvider>();
    final sessions = provider.sessions;
    final folders = _foldersFromSessions(sessions);

    final displayedSessions = _sessionsForFolder(sessions, _selectedFolder);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Folders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.create_new_folder_outlined),
            onPressed: _createFolder,
          ),
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.drive_file_move_outlined),
              onPressed: _moveSelected,
            ),
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _exitSelection,
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildFolderChip('Unsorted'),
                ...folders.map(_buildFolderChip),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: displayedSessions.length,
              itemBuilder: (context, index) {
                final session = displayedSessions[index];
                final isSelected = _selectedIds.contains(session.id);

                return ListTile(
                  onLongPress: () => _enterSelection(session.id),
                  onTap: () {
                    if (_selectionMode) {
                      _toggleSelection(session.id);
                    } else {
                      _openSession(context, session);
                    }
                  },
                  leading: _selectionMode
                      ? Checkbox(
                          value: isSelected,
                          onChanged: (_) => _toggleSelection(session.id),
                        )
                      : const Icon(Icons.article_outlined),
                  title: Text(session.title),
                  subtitle: Text(
                    '${_wordCount(session.originalText)} words',
                  ),
                  trailing: Text(
                    session.folder ?? 'Unsorted',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFolderChip(String folder) {
    final selected = _selectedFolder == folder;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: ChoiceChip(
        label: Text(folder),
        selected: selected,
        onSelected: (_) {
          setState(() => _selectedFolder = folder);
        },
      ),
    );
  }

  List<String> _foldersFromSessions(List<SessionModel> sessions) {
    final set = <String>{};
    for (final session in sessions) {
      final folder = session.folder;
      if (folder != null && folder.trim().isNotEmpty) {
        set.add(folder.trim());
      }
    }
    final list = set.toList();
    list.sort();
    return list;
  }

  List<SessionModel> _sessionsForFolder(
    List<SessionModel> sessions,
    String folder,
  ) {
    if (folder == 'Unsorted') {
      return sessions.where((s) => (s.folder ?? '').isEmpty).toList();
    }
    return sessions.where((s) => s.folder == folder).toList();
  }

  int _wordCount(String text) =>
      text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  void _enterSelection(String id) {
    setState(() {
      _selectionMode = true;
      _selectedIds.add(id);
    });
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
      if (_selectedIds.isEmpty) {
        _selectionMode = false;
      }
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  Future<void> _createFolder() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create folder'),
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
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      setState(() => _selectedFolder = name);
    }
  }

  Future<void> _moveSelected() async {
    final controller = TextEditingController(text: _selectedFolder);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Move to folder'),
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
            child: const Text('Move'),
          ),
        ],
      ),
    );

    if (name == null) return;
    final folder = name.isEmpty ? null : name;
    final provider = context.read<SessionProvider>();
    for (final id in _selectedIds) {
      await provider.updateSessionTagsAndFolder(id, folder: folder);
    }
    _exitSelection();
    setState(() => _selectedFolder = folder ?? 'Unsorted');
  }

  void _openSession(BuildContext context, SessionModel session) {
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
  }
}
