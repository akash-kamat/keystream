import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/session_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import 'player_screen.dart';

/// Processing screen - summarizes text and creates session
class ProcessingScreen extends StatefulWidget {
  final String text;
  final String? title;

  const ProcessingScreen({super.key, required this.text, this.title});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  String _status = 'Summarizing text...';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _processText();
    });
  }

  Future<void> _processText() async {
    final sessionProvider = context.read<SessionProvider>();
    final playerProvider = context.read<PlayerProvider>();
    final settingsProvider = context.read<SettingsProvider>();

    try {
      setState(() => _status = 'Summarizing text...');

      final session = await sessionProvider.createSession(
        text: widget.text,
        title: widget.title,
      );

      if (!mounted) return;

      if (session != null) {
        playerProvider.loadSession(
          session,
          startingWpm: settingsProvider.defaultWpm,
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const PlayerScreen()),
          (route) => route.isFirst,
        );
      } else {
        _showError(sessionProvider.error ?? 'Failed to create session');
      }
    } catch (e) {
      if (!mounted) return;
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: settings.accentColor),
            const SizedBox(height: 24),
            Text(
              _status,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
