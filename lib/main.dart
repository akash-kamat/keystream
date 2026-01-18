import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/services/local_storage_service.dart';
import 'data/repositories/session_repository.dart';
import 'data/models/session_model.dart';
import 'data/models/highlight_model.dart';
import 'data/models/bookmark_model.dart';
import 'data/models/note_model.dart';

import 'presentation/providers/session_provider.dart';
import 'presentation/providers/player_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/session_extras_provider.dart';
import 'presentation/providers/folders_provider.dart';
import 'presentation/providers/home_actions_provider.dart';
import 'presentation/screens/main_tabs_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(SessionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(HighlightModelAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(BookmarkModelAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(NoteModelAdapter());
  }

  final storageService = LocalStorageService();
  await storageService.init();

  final sessionRepository = SessionRepository(storageService: storageService);

  runApp(
    KeyStreamApp(
      storageService: storageService,
      sessionRepository: sessionRepository,
    ),
  );
}

class KeyStreamApp extends StatelessWidget {
  final LocalStorageService storageService;
  final SessionRepository sessionRepository;

  const KeyStreamApp({
    super.key,
    required this.storageService,
    required this.sessionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(storage: storageService),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionProvider(repository: sessionRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => SessionExtrasProvider(storage: storageService),
        ),
        ChangeNotifierProvider(
          create: (_) => FoldersProvider(storage: storageService),
        ),
        ChangeNotifierProvider(create: (_) => HomeActionsProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'KeyStream',
            debugShowCheckedModeBanner: false,
            theme: settings.getTheme(Brightness.light),
            darkTheme: settings.getTheme(Brightness.dark),
            themeMode: settings.themeMode,
            home: const MainTabsScreen(),
          );
        },
      ),
    );
  }
}
