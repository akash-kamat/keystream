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
      body: ListView.builder(
        itemCount: extras.allBookmarks.length,
        itemBuilder: (context, index) {
          final bookmark = extras.allBookmarks[index];
          final session = sessionMap[bookmark.sessionId];
          if (session == null) {
            return const SizedBox.shrink();
          }
          return ListTile(
            title: Text(session.title),
            subtitle: Text('Word ${bookmark.wordIndex + 1}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => extras.deleteBookmark(bookmark.id),
            ),
            onTap: () => _openAtWord(context, session, bookmark.wordIndex),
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
