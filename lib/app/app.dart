import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/calendar_words.dart';
import '../core/theme/app_theme.dart';
import '../domain/preferences.dart';
import '../features/backup/restore_flow.dart';
import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router.dart';

class DriveSaathiApp extends ConsumerWidget {
  const DriveSaathiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(effectiveLanguageProvider);
    final themeMode = switch (ref.watch(preferencesProvider)) {
      AsyncData(:final AppPreferences value) => value.themeMode,
      _ => ThemeMode.system,
    };

    return BackupHost(
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        routerConfig: ref.watch(routerProvider),
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          // Before Flutter's own, so that it wins.
          CalendarWordsDelegate(
            ref.watch(formattersProvider.select((f) => f.digitStyle)),
          ),
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: buildAppTheme(
          brightness: Brightness.light,
          languageCode: language,
        ),
        darkTheme: buildAppTheme(
          brightness: Brightness.dark,
          languageCode: language,
        ),
        themeMode: themeMode,
      ),
    );
  }
}
