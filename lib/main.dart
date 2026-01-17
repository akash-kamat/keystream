import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/services/local_storage_service.dart';
import 'data/repositories/session_repository.dart';

import 'presentation/providers/session_provider.dart';
import 'presentation/providers/player_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
