part of 'main.dart';

final _preferences = Provider<SharedPreferences?>((_) => null);

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.read(_preferences)?.getString('quiz.theme');
    return ThemeMode.values.where((e) => e.name == saved).firstOrNull ??
        ThemeMode.dark;
  }

  void select(ThemeMode value) {
    state = value;
    ref.read(_preferences)?.setString('quiz.theme', value.name);
  }
}

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final saved = ref.read(_preferences)?.getString('quiz.language');
    return AppLocalizations.supportedLocales
        .where((e) => e.toLanguageTag() == saved)
        .firstOrNull;
  }

  void select(Locale? value) {
    state = value;
    final prefs = ref.read(_preferences);
    if (value == null) {
      prefs?.remove('quiz.language');
    } else {
      prefs?.setString('quiz.language', value.toLanguageTag());
    }
  }
}

Future<void> showAppearanceSheet(
  BuildContext context,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  builder: (sheet) => Consumer(
    builder: (inner, ref, _) {
      final strings = AppLocalizations.of(context)!;
      final language = Localizations.localeOf(context);
      final selectedTheme = ref.watch(themeModeProvider);
      return SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(
                strings.uiLanguageAndTheme,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: Text(
                language.languageCode == 'ru'
                    ? 'Скачать приложение'
                    : 'Download app'.tr,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push('/downloads');
              },
            ),
            for (final locale in AppLocalizations.supportedLocales)
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(switch (locale.languageCode) {
                  'ru' => 'Русский',
                  'en' => 'English',
                  'tr' => 'Türkçe',
                  _ => locale.toLanguageTag(),
                }),
                selected: locale == language,
                trailing: locale == language ? const Icon(Icons.check) : null,
                onTap: () => ref.read(localeProvider.notifier).select(locale),
              ),
            const Divider(),
            for (final (mode, label, icon) in [
              (
                ThemeMode.system,
                strings.systemTheme,
                Icons.brightness_auto_outlined,
              ),
              (ThemeMode.light, strings.lightTheme, Icons.light_mode_outlined),
              (ThemeMode.dark, strings.darkTheme, Icons.dark_mode_outlined),
            ])
              ListTile(
                leading: Icon(icon),
                title: Text(label),
                selected: mode == selectedTheme,
                trailing: mode == selectedTheme
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => ref.read(themeModeProvider.notifier).select(mode),
              ),
          ],
        ),
      );
    },
  ),
);
