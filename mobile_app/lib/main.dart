import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/api_service.dart';
import 'services/audio_service.dart';
import 'services/mock_service.dart';
import 'services/preferences_service.dart';
import 'services/word_api.dart';
import 'state/notebook_provider.dart';
import 'state/search_provider.dart';
import 'state/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await PreferencesService.create();
  final WordApi api = AppConfig.useMock ? MockService() : ApiService();
  final settings = SettingsProvider(prefs);

  runApp(MultiProvider(
    providers: [
      Provider<WordApi>.value(value: api),
      Provider<AudioService>(create: (_) => AudioService(), dispose: (_, audio) => audio.dispose()),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider(create: (_) => SearchProvider(api, settings.defaultDirection)),
      ChangeNotifierProvider(create: (_) => NotebookProvider(api)),
    ],
    child: const EnTrSozlukApp(),
  ));
}

class EnTrSozlukApp extends StatelessWidget {
  const EnTrSozlukApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'EN-TR Sözlük',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      // Tarayıcıda test ederken ekran telefon genişliğinde ortalanır; Android'de etkisi yoktur.
      builder: kIsWeb
          ? (context, child) => ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Center(
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430), child: child),
                ),
              )
          : null,
      // Ad yalnızca ilk açılışta sorulur; kaydedilince ana sayfa açılır.
      home: settings.hasName ? const HomeShell() : const WelcomeScreen(),
    );
  }
}
