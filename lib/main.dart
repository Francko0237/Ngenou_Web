import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_strings.dart';
import 'core/supabase/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Activer des URLs sans le préfixe '#' pour que /admin et /nouveautes fonctionnent proprement
  usePathUrlStrategy();

  // Initialisation en parallèle des formats de dates et de Supabase
  await Future.wait([
    initializeDateFormatting('fr_FR', null).catchError((_) {}),
    initializeDateFormatting('en_US', null).catchError((_) {}),
    SupabaseConfig.initialize(),
  ]);

  runApp(
    const ProviderScope(
      child: NgenouWebApp(),
    ),
  );
}

class NgenouWebApp extends ConsumerStatefulWidget {
  const NgenouWebApp({super.key});

  @override
  ConsumerState<NgenouWebApp> createState() => _NgenouWebAppState();
}

class _NgenouWebAppState extends ConsumerState<NgenouWebApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    ref.read(appLanguageProvider.notifier).handleSystemLocalesChanged(locales);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final lang = ref.watch(appLanguageProvider);
    final strings = ref.watch(appStringsProvider);

    return MaterialApp.router(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(lang.code),
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
