import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/session_model.dart';
import '../providers/session_provider.dart';
import '../providers/session_extras_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import 'player_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionExtrasProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final extras = context.watch<SessionExtrasProvider>();
    final sessions = context.watch<SessionProvider>().sessions;
    final sessionMap = {for (final s in sessions) s.id: s};

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: extras.allBookmarks.isEmpty
          ? Center(
              child: Text(
                'No bookmarks yet',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: extras.allBookmarks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final bookmark = extras.allBookmarks[index];
                final session = sessionMap[bookmark.sessionId];
                if (session == null) {
                  return const SizedBox.shrink();
                }
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () =>
                        _openAtWord(context, session, bookmark.wordIndex),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.bookmark),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Word ${bookmark.wordIndex + 1}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                extras.deleteBookmark(bookmark.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _openAtWord(BuildContext context, SessionModel session, int index) {
    final playerProvider = context.read<PlayerProvider>();
    final settingsProvider = context.read<SettingsProvider>();
    final sessionProvider = context.read<SessionProvider>();

    playerProvider.loadSession(
      session,
      startingWpm: settingsProvider.defaultWpm,
    );
    playerProvider.jumpTo(index);
    sessionProvider.markAsPlayed(session.id);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlayerScreen()),
    );
  }
}
