import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/design_system/app_theme.dart';
import 'core/navigation/app_router.dart';
import 'features/quakes/presentation/providers/quake_providers.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // The one async dependency, resolved before the first frame so no
      // widget has to deal with a "not ready yet" state.
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const QuakeWatchApp(),
    ),
  );
}

class QuakeWatchApp extends StatefulWidget {
  const QuakeWatchApp({super.key});

  @override
  State<QuakeWatchApp> createState() => _QuakeWatchAppState();
}

class _QuakeWatchAppState extends State<QuakeWatchApp> {
  late final _router = createRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Quake Watch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
