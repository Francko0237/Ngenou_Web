import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_strings.dart';
import 'core/localization/web_l10n.dart';
import 'core/supabase/supabase_config.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_theme_mode.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Activer des URLs sans le préfixe '#' pour que /admin et /nouveautes fonctionnent proprement
  usePathUrlStrategy();

  // Initialisation en parallèle des dictionnaires JSON, formats de dates et Supabase
  await Future.wait([
    WebL10n.load(),
    for (final lang in AppLanguage.values)
      initializeDateFormatting(lang.intlLocale, null).catchError((_) {}),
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
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    ref.read(appThemeProvider.notifier).handleSystemBrightnessChanged();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final lang = ref.watch(appLanguageProvider);
    final strings = ref.watch(appStringsProvider);
    final themeState = ref.watch(appThemeProvider);
    AppColors.isDark = themeState.isDark;

    return MaterialApp.router(
      title: strings.appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(lang.code),
      supportedLocales:
          AppLanguage.values.map((l) => Locale(l.code)).toList(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: themeState.materialThemeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
