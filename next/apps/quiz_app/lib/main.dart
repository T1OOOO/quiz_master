// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use

import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'runtime_feedback_stub.dart'
    if (dart.library.js_interop) 'runtime_feedback_web.dart'
    as runtime;
import 'quizipedia.dart';
import 'fact_practice.dart';
import 'periodic_table.dart';
import 'science_page.dart';
import 'screen_catalog.dart';
import 'literature_catalog.dart';
import 'topic_collections.dart';
import 'learning_topic.dart';
import 'picture_quiz.dart';
import 'playable_counts.dart';
import 'music_video_stub.dart'
    if (dart.library.js_interop) 'music_video_web.dart';
import 'anatomy_practice.dart';
import 'body_atlas.dart' show BodyAtlasPage, BodyLayer;
import 'body_quiz.dart';
import 'organ_atlas.dart';
import 'organ_atlas_3d.dart' show supportsAnatomy3D;
import 'question_articles.dart';
import 'knowledge_map/atlas_controls.dart';
import 'knowledge_map/knowledge_map_page.dart';
import 'knowledge_map/history_map.dart';
import 'knowledge_map/atlas_view.dart';
import 'cat_theme_art.dart';
import 'ui_theme.dart';

part 'api_models.dart';
part 'api_repository.dart';
part 'journey.dart';
part 'journey_pages.dart';
part 'discovery.dart';
part 'play_home.dart';
part 'source_style.dart';
part 'study_pages.dart';
part 'popular_music.dart';
part 'band_catalog.dart';
part 'cinema_music.dart';
part 'quiz_preparation.dart';
part 'feedback.dart';
part 'feedback_admin.dart';

void main() {
  runtime.reportBuild(const String.fromEnvironment('QM_BUILD_ID'));
  runApp(
    ProviderScope(
      child: QuizApp(
        initialLocation:
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? '/atlas/map-preview'
            : '/quizipedia',
        defaultLocale: const Locale('ru'),
      ),
    ),
  );
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;
  void select(ThemeMode value) => state = value;
}

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;
  void select(Locale? value) => state = value;
}

class QuizApp extends ConsumerStatefulWidget {
  const QuizApp({
    super.key,
    this.initialLocation = '/quizipedia',
    this.defaultLocale = const Locale('ru'),
  });
  final String initialLocation;
  final Locale? defaultLocale;

  @override
  ConsumerState<QuizApp> createState() => _QuizAppState();
}

class _QuizAppState extends ConsumerState<QuizApp> {
  final _lastBoundary = Stopwatch();
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.catalogTitle,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider) ?? widget.defaultLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      builder: (_, child) => NotificationListener<OverscrollNotification>(
        onNotification: (event) {
          if (event.dragDetails != null &&
              (!_lastBoundary.isRunning ||
                  _lastBoundary.elapsedMilliseconds > 300)) {
            _lastBoundary
              ..reset()
              ..start();
            runtime.boundaryTick();
          }
          return false;
        },
        child: child!,
      ),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          ...const MaterialScrollBehavior().dragDevices,
          PointerDeviceKind.mouse,
        },
      ),
    );
  }
}

ThemeData _theme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final palette = QmPalette.fromBrightness(brightness);
  final seeded = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1E6FD9),
    brightness: brightness,
    surface: palette.backdrop,
  );
  final colors = seeded.copyWith(
    surface: palette.backdrop,
    surfaceContainerLowest: palette.backdrop,
    surfaceContainerLow: palette.core,
    surfaceContainer: palette.tile,
    surfaceContainerHigh: palette.tile,
    surfaceContainerHighest: palette.sectionHeaderWarm,
    primary: palette.accent,
    onPrimary: dark ? const Color(0xFF0A1D36) : Colors.white,
    primaryContainer: dark ? const Color(0xFF1C3A66) : const Color(0xFFDCE8FA),
    onPrimaryContainer: palette.text,
    secondaryContainer: palette.softAccent,
    onSecondaryContainer: palette.text,
    outlineVariant: palette.coreBorder,
    onSurface: palette.text,
    onSurfaceVariant: palette.muted,
    errorContainer: dark ? const Color(0xFF4A2420) : const Color(0xFFFFDAD4),
    onErrorContainer: dark ? const Color(0xFFFFDAD4) : const Color(0xFF410002),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colors,
    scaffoldBackgroundColor: palette.backdrop,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.core,
      foregroundColor: palette.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: Border(
        bottom: BorderSide(
          color: palette.coreBorder.withValues(alpha: 0.45),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: palette.core,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.coreBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.core,
      hintStyle: TextStyle(color: palette.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.coreBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.coreBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.accent, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.core,
      selectedColor: palette.action,
      checkmarkColor: palette.onAction,
      labelStyle: TextStyle(
        color: palette.text,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: TextStyle(
        color: palette.onAction,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(color: palette.coreBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.core,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.coreBorder),
      ),
      elevation: 4,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.core,
      surfaceTintColor: Colors.transparent,
      indicatorColor: palette.softAccent,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? palette.accent
              : palette.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontWeight: FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? palette.accent
              : palette.muted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: palette.core,
      indicatorColor: palette.softAccent,
      labelType: NavigationRailLabelType.all,
      selectedIconTheme: IconThemeData(color: palette.accent),
      unselectedIconTheme: IconThemeData(color: palette.muted),
      selectedLabelTextStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: palette.accent,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: palette.muted,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: palette.coreBorder.withValues(alpha: 0.45),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.action,
        foregroundColor: palette.onAction,
        minimumSize: const Size(48, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.accent,
        side: BorderSide(color: palette.accent, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

GoRouter createRouter({String initialLocation = '/'}) {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final contentNavigator = GlobalKey<NavigatorState>();
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, _, child) => _FeedbackOverlay(
          router: GoRouter.of(context),
          atlas: true,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/atlas/map-preview',
            builder: (context, state) => KnowledgeMapPage(
              key: ValueKey(
                state.uri.path +
                    (state.uri.queryParameters['practice'] ?? '') +
                    (state.uri.queryParameters['section'] ?? ''),
              ),
              initialSection: state.uri.queryParameters['section'],
              initialPracticeMode:
                  switch (state.uri.queryParameters['practice']) {
                    'find' => 0,
                    'outline' => 2,
                    _ => null,
                  },
              onExit: state.uri.queryParameters.containsKey('practice')
                  ? () => context.canPop()
                        ? context.pop()
                        : context.go('/quizipedia')
                  : null,
              initialView: state.extra is AtlasView
                  ? state.extra as AtlasView
                  : null,
              onHome: () => context.go('/quizipedia'),
            ),
          ),
          GoRoute(
            path: '/atlas/history-map',
            builder: (context, state) => HistoryMap(
              key: ValueKey(state.uri),
              russian: Localizations.localeOf(context).languageCode == 'ru',
              initialYear:
                  int.tryParse(state.uri.queryParameters['year'] ?? '') ?? 1914,
              initialCountry: state.uri.queryParameters['country']
                  ?.toUpperCase(),
              initialGlobe: state.uri.queryParameters['view'] == 'globe',
              onExit: () => context.go('/atlas/map-preview'),
              onHome: () => context.go('/quizipedia'),
              onWorld: (view) => context.go('/atlas/map-preview', extra: view),
              onWorldSection: (section, view) => context.go(
                Uri(
                  path: '/atlas/map-preview',
                  queryParameters: {'section': section},
                ).toString(),
                extra: view,
              ),
            ),
          ),
        ],
      ),
      // Keep global controls below the navigator's already-owned overlay.
      ShellRoute(
        navigatorKey: contentNavigator,
        builder: (context, state, child) => _MainNavigation(
          path: state.uri.path,
          resetPages: () =>
              contentNavigator.currentState?.popUntil((route) => route.isFirst),
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/quizipedia',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return QuizipediaPage(
                  simpleHome: true,
                  homeContent: _PlayHome(
                    key: ValueKey(state.uri.queryParameters['topic']),
                    topic: state.uri.queryParameters['topic'],
                    mode: state.uri.queryParameters['mode'],
                    section: state.uri.queryParameters['section'],
                  ),
                  onOpenMap: () => context.push('/atlas/map-preview'),
                  onOpenSettings: () => context.push('/session'),
                  isDark: isDark,
                  onToggleTheme: () => ref
                      .read(themeModeProvider.notifier)
                      .select(isDark ? ThemeMode.light : ThemeMode.dark),
                );
              },
            ),
          ),
          GoRoute(
            path: '/play/:id',
            redirect: (_, state) => _validGameId(state.pathParameters['id']!)
                ? null
                : '/quizipedia',
            builder: (context, state) => _directGame(
              context,
              state.pathParameters['id']!,
              read: state.uri.queryParameters['read'] == '1',
              group: state.uri.queryParameters['group'],
            )!,
          ),
          GoRoute(
            path: '/atlases',
            builder: (context, _) => Consumer(
              builder: (context, ref, _) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return QuizipediaPage(
                  simpleHome: true,
                  atlasesOnly: true,
                  onOpenMap: () => context.push('/atlas/map-preview'),
                  onOpenSettings: () => context.push('/session'),
                  isDark: isDark,
                  onToggleTheme: () => ref
                      .read(themeModeProvider.notifier)
                      .select(isDark ? ThemeMode.light : ThemeMode.dark),
                );
              },
            ),
          ),
          GoRoute(
            path: '/quizipedia/collections',
            builder: (context, _) => QuizipediaPage(
              onExit: () => context.go('/library'),
              onOpenMap: () => context.go('/atlas/map-preview'),
            ),
          ),
          GoRoute(
            path: '/picture-quizzes',
            builder: (_, _) => const PictureQuizPage(),
          ),
          GoRoute(path: '/topics', builder: (_, _) => const TopicCollections()),
          GoRoute(
            path: '/topics/:collection',
            builder: (_, state) => TopicCollections(
              collection: state.pathParameters['collection'],
            ),
          ),
          GoRoute(path: '/science', builder: (_, _) => const SciencePage()),
          GoRoute(
            path: '/study',
            builder: (_, state) => StudyLibraryPage(
              key: ValueKey(state.uri),
              category: state.uri.queryParameters['category'],
            ),
          ),
          GoRoute(
            path: '/study/:moduleId/practice',
            builder: (_, state) => StudyArticlePage(
              moduleId: state.pathParameters['moduleId']!,
              startInPractice: true,
            ),
          ),
          GoRoute(
            path: '/study/:moduleId',
            builder: (_, state) =>
                StudyArticlePage(moduleId: state.pathParameters['moduleId']!),
          ),
          GoRoute(
            path: '/library',
            redirect: (_, state) =>
                state.uri.queryParameters.isEmpty ? '/quizipedia' : null,
            builder: (_, state) => DiscoveryPage(
              folder: state.uri.queryParameters['folder'] ?? '',
              query: state.uri.queryParameters['q'] ?? '',
              difficulty: difficultyBandFromWire(
                state.uri.queryParameters['difficulty'],
              ),
            ),
          ),
          GoRoute(
            path: '/library/topic/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'];
              final entry = _libraryTopics(context)
                  .where((topic) => topic.id == id)
                  .firstOrNull;
              return entry?.open(context) ??
                  const DiscoveryPage(folder: '', query: '');
            },
          ),
          GoRoute(
            path: '/library/cinema-music',
            builder: (_, _) => const _CinemaMusicPage(),
          ),
          GoRoute(
            path: '/library/literature',
            builder: (context, _) => LiteratureCatalogPage(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/library'),
            ),
          ),
          GoRoute(path: '/', redirect: (_, _) => '/quizipedia'),
          GoRoute(path: '/session', builder: (_, _) => const CatalogPage()),
          GoRoute(
            path: '/quiz/:quizId/prepare',
            redirect: (_, state) {
              final id = playableQuizId(state.pathParameters['quizId']!);
              return _quizPreparations.containsKey(id)
                  ? null
                  : state.uri.replace(path: '/quiz/$id').toString();
            },
            builder: (_, state) => _QuizPreparationPage(
              key: ValueKey(state.uri),
              quizId: playableQuizId(state.pathParameters['quizId']!),
              location: state.uri,
            ),
          ),
          GoRoute(
            path: '/quiz/:quizId',
            redirect: (_, state) {
              final id = playableQuizId(state.pathParameters['quizId']!);
              if (state.uri.queryParameters['play'] == '1' ||
                  !_quizPreparations.containsKey(id)) {
                return null;
              }
              return state.uri.replace(path: '/quiz/$id/prepare').toString();
            },
            builder: (_, state) {
              final rawId = state.pathParameters['quizId']!;
              final id = playableQuizId(rawId);
              if (_quizPreparations.containsKey(id)) {
                return _QuizPreparationPage(
                  key: ValueKey(state.uri.toString()),
                  quizId: id,
                  location: state.uri,
                );
              }
              return CatalogPage(
                key: ValueKey(state.uri.toString()),
                quizId: rawId,
                round: state.uri.queryParameters.containsKey('round')
                    ? int.tryParse(state.uri.queryParameters['round']!) ?? -1
                    : null,
                difficulty: difficultyBandFromWire(
                  state.uri.queryParameters['difficulty'],
                ),
              );
            },
          ),
          GoRoute(path: '/gallery', builder: (_, _) => const GalleryPage()),
          GoRoute(path: '/history', builder: (_, _) => const HistoryPage()),
          GoRoute(
            path: '/feedback',
            builder: (_, _) => const FeedbackAdminPage(),
          ),
          GoRoute(
            path: '/join/:inviteToken',
            builder: (_, state) =>
                JoinPage(token: state.pathParameters['inviteToken']!),
          ),
        ],
      ),
    ],
  );
}

class _MainNavigation extends StatelessWidget {
  const _MainNavigation({
    required this.path,
    required this.child,
    required this.resetPages,
  });
  final VoidCallback resetPages;
  final String path;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final body = _FeedbackOverlay(router: GoRouter.of(context), child: child);
    if (path == '/feedback' || path.startsWith('/join/')) {
      return Scaffold(body: body);
    }

    final selected = path == '/atlases' || path.startsWith('/atlas/') ? 1 : 0;
    final sections = [
      (
        '/quizipedia',
        'assets/categories/cat-atlas/geography.webp',
        Icons.dashboard_outlined,
        ru ? 'Темы' : 'Topics',
      ),
      (
        '/atlases',
        'assets/quizipedia/home-earth.webp',
        Icons.explore_outlined,
        ru ? 'Атласы' : 'Atlases',
      ),
    ];
    void select(int index) {
      resetPages();
      context.go(sections[index].$1);
    }

    final palette = QmPalette.of(context);
    if (MediaQuery.sizeOf(context).width >= 1120) {
      return Scaffold(
        body: Row(
          // Like bottom navigation, paint the rail after the route so it stays
          // visible to assistive technology while the route is active.
          textDirection: Directionality.of(context) == TextDirection.ltr
              ? TextDirection.rtl
              : TextDirection.ltr,
          children: [
            Expanded(child: body),
            VerticalDivider(
              width: 1,
              color: palette.coreBorder.withValues(alpha: 0.45),
            ),
            SafeArea(
              right: false,
              child: NavigationRail(
                labelType: NavigationRailLabelType.all,
                groupAlignment: -1,
                selectedIndex: selected,
                onDestinationSelected: select,
                destinations: [
                  for (final (_, image, fallbackIcon, label) in sections)
                    NavigationRailDestination(
                      icon: QmMiniArt(
                        image,
                        size: 26,
                        radius: 8,
                        fallbackIcon: fallbackIcon,
                      ),
                      selectedIcon: QmMiniArt(
                        image,
                        size: 26,
                        radius: 8,
                        highlighted: true,
                        fallbackIcon: fallbackIcon,
                      ),
                      label: Text(label),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: palette.coreBorder.withValues(alpha: 0.45),
            ),
          ),
        ),
        child: NavigationBar(
          height: 64,
          selectedIndex: selected,
          onDestinationSelected: select,
          destinations: [
            for (final (_, image, fallbackIcon, label) in sections)
              NavigationDestination(
                icon: QmMiniArt(
                  image,
                  size: 26,
                  radius: 8,
                  fallbackIcon: fallbackIcon,
                ),
                selectedIcon: QmMiniArt(
                  image,
                  size: 26,
                  radius: 8,
                  highlighted: true,
                  fallbackIcon: fallbackIcon,
                ),
                label: label,
              ),
          ],
        ),
      ),
    );
  }
}

class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.title, required this.body});
  final String title;
  final Widget body;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context)!.feedbackReports,
          onPressed: () => context.go('/feedback'),
          icon: const Icon(Icons.feedback_outlined),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.english,
          onPressed: () =>
              ref.read(localeProvider.notifier).select(const Locale('en')),
          icon: const Icon(Icons.language),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.russian,
          onPressed: () =>
              ref.read(localeProvider.notifier).select(const Locale('ru')),
          icon: const Icon(Icons.translate),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.lightTheme,
          onPressed: () =>
              ref.read(themeModeProvider.notifier).select(ThemeMode.light),
          icon: const Icon(Icons.light_mode),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.darkTheme,
          onPressed: () =>
              ref.read(themeModeProvider.notifier).select(ThemeMode.dark),
          icon: const Icon(Icons.dark_mode),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context)!.systemTheme,
          onPressed: () =>
              ref.read(themeModeProvider.notifier).select(ThemeMode.system),
          icon: const Icon(Icons.brightness_auto),
        ),
      ],
    ),
    body: SafeArea(child: body),
  );
}

class JoinPage extends StatelessWidget {
  const JoinPage({super.key, required this.token});
  final String token;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: AppScaffold(
        title: l10n.joinTitle,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              '${l10n.inviteToken(token)}\n${l10n.joinAdmissionOnly}',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  late final List<PublicQuestion> questions = fixtures;
  @override
  Widget build(BuildContext context) => AppScaffold(
    title: AppLocalizations.of(context)!.galleryTitle,
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final question in questions)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: QuestionCard(question: question, onAnswer: (_) {}),
          ),
      ],
    ),
  );
}

class PackTile extends StatelessWidget {
  const PackTile({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Semantics(
    label: title,
    child: Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        leading: const Icon(Icons.quiz),
      ),
    ),
  );
}

class QuestionCard extends StatefulWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.onAnswer,
    this.submitting = false,
    this.reveal,
    this.showExplanation = true,
    this.initialAnswer,
  });
  final PublicQuestion question;
  final ValueChanged<Object> onAnswer;
  final bool submitting;
  final Reveal? reveal;
  final bool showExplanation;
  final StagedAnswer? initialAnswer;
  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  String? single;
  final multiple = <String>{};
  final text = TextEditingController();
  @override
  void initState() {
    super.initState();
    switch (widget.initialAnswer) {
      case SingleChoiceAnswer(:final optionId):
        single = optionId;
      case MultipleChoiceAnswer(:final optionIds):
        multiple.addAll(optionIds);
      case NormalizedTextAnswer(:final text):
        this.text.text = text;
      case null:
        break;
    }
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  bool get _disabled => widget.submitting || widget.reveal != null;

  void _selectSingle(String id) {
    if (_disabled) return;
    setState(() => single = id);
    widget.onAnswer(id);
  }

  void _toggleMultiple(String id) {
    if (_disabled) return;
    setState(() {
      multiple.contains(id) ? multiple.remove(id) : multiple.add(id);
    });
    widget.onAnswer(multiple.toSet());
  }

  void _submitText() {
    if (_disabled) return;
    final answer = _normalize(text.text);
    if (answer.isNotEmpty) widget.onAnswer(answer);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = _disabled;
    final compact = MediaQuery.sizeOf(context).width < 600;
    final questionImage = _imageMedia(widget.question.media);
    final choices = widget.question.options
        .map(
          (option) => switch (widget.question.kind) {
            AnswerKind.singleChoice => _ChoiceControl(
              label: option.text,
              stableId: option.id,
              selected: single == option.id,
              disabled: disabled,
              correct: widget.reveal?.correctOptionIds.contains(option.id),
              onActivate: () => _selectSingle(option.id),
              child: RadioListTile<String>(
                dense: compact,
                visualDensity: compact
                    ? const VisualDensity(vertical: -1)
                    : null,
                contentPadding: compact
                    ? const EdgeInsets.symmetric(horizontal: 8)
                    : null,
                value: option.id,
                groupValue: single,
                onChanged: disabled ? null : (id) => _selectSingle(id!),
                title: Text(
                  option.text,
                  style: TextStyle(
                    fontSize: compact ? 16 : null,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            AnswerKind.multipleChoice => _ChoiceControl(
              label: option.text,
              stableId: option.id,
              selected: multiple.contains(option.id),
              disabled: disabled,
              correct: widget.reveal?.correctOptionIds.contains(option.id),
              onActivate: () => _toggleMultiple(option.id),
              child: CheckboxListTile(
                dense: compact,
                visualDensity: compact
                    ? const VisualDensity(vertical: -1)
                    : null,
                contentPadding: compact
                    ? const EdgeInsets.symmetric(horizontal: 8)
                    : null,
                value: multiple.contains(option.id),
                onChanged: disabled ? null : (_) => _toggleMultiple(option.id),
                title: Text(
                  option.text,
                  style: TextStyle(
                    fontSize: compact ? 16 : null,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            AnswerKind.normalizedText => const SizedBox.shrink(),
          },
        )
        .toList();
    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 14 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectionArea(
              child: MarkdownBody(
                data: widget.question.stem,
                imageBuilder: (_, _, _) => const SizedBox.shrink(),
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                    .copyWith(
                      p: compact
                          ? Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            )
                          : Theme.of(context).textTheme.titleLarge,
                    ),
              ),
            ),
            if (questionImage != null) ...[
              const SizedBox(height: 12),
              _QuestionMedia(media: questionImage),
            ],
            if (widget.question.kind == AnswerKind.normalizedText)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: text,
                    enabled: !disabled,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: disabled ? null : (_) => _submitText(),
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.yourAnswer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: disabled || _normalize(text.text).isEmpty
                        ? null
                        : _submitText,
                    child: Text(AppLocalizations.of(context)!.submitAnswer),
                  ),
                ],
              )
            else
              for (final choice in choices)
                Padding(
                  padding: EdgeInsets.only(top: compact ? 1 : 8),
                  child: choice,
                ),
            if (widget.reveal != null && widget.showExplanation)
              ExplanationPanel(reveal: widget.reveal!),
          ],
        ),
      ),
    );
  }
}

Media? _imageMedia(Iterable<Media> media) {
  for (final item in media) {
    if (item.kind == 'image') return item;
  }
  return null;
}

class _QuestionMedia extends StatelessWidget {
  const _QuestionMedia({required this.media});
  final Media media;

  Uri? get _uri {
    final uri = Uri.tryParse(media.uri);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final uri = _uri;
    final alt = media.alt?.trim();
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    final label = alt == null || alt.isEmpty
        ? (russian ? 'Изображение вопроса' : 'Question image')
        : alt;
    final unavailable = russian
        ? 'Изображение недоступно'
        : 'Image unavailable';
    return SizedBox(
      key: const Key('question-media'),
      height: 80,
      width: double.infinity,
      child: Semantics(
        container: true,
        label: label,
        image: true,
        child: uri == null
            ? _QuestionMediaError(label: unavailable)
            : Image.network(
                uri.toString(),
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : Center(
                        child: Semantics(
                          label: AppLocalizations.of(context)!.loading,
                          liveRegion: true,
                          child: CircularProgressIndicator(),
                        ),
                      ),
                errorBuilder: (_, _, _) =>
                    _QuestionMediaError(label: unavailable),
              ),
      ),
    );
  }
}

class _QuestionMediaError extends StatelessWidget {
  const _QuestionMediaError({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      key: const Key('question-media-error'),
      label: label,
      liveRegion: true,
      child: Icon(Icons.broken_image_outlined),
    ),
  );
}

class _ChoiceControl extends StatefulWidget {
  const _ChoiceControl({
    required this.label,
    required this.stableId,
    required this.selected,
    required this.disabled,
    required this.onActivate,
    required this.child,
    this.correct,
  });

  final String label;
  final String stableId;
  final bool selected;
  final bool disabled;
  final VoidCallback onActivate;
  final Widget child;
  final bool? correct;

  @override
  State<_ChoiceControl> createState() => _ChoiceControlState();
}

class _ChoiceControlState extends State<_ChoiceControl> {
  bool _focused = false;

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    if (widget.disabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space) {
      widget.onActivate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    excludeSemantics: true,
    label: widget.label,
    identifier: widget.stableId,
    button: true,
    selected: widget.selected,
    enabled: !widget.disabled,
    onTap: widget.disabled ? null : widget.onActivate,
    child: Focus(
      canRequestFocus: !widget.disabled,
      skipTraversal: widget.disabled,
      descendantsAreFocusable: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: _handleKey,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.correct == true
              ? Theme.of(context).colorScheme.tertiaryContainer
              : widget.correct == false && widget.selected
              ? Theme.of(context).colorScheme.errorContainer
              : Theme.of(context).colorScheme.surfaceContainerLow,
          border: Border.all(
            color: widget.correct == true
                ? const Color(0xff81c784)
                : widget.correct == false && widget.selected
                ? const Color(0xffcf7770)
                : _focused || widget.selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: 1.2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

String _normalize(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

class ExplanationPanel extends StatelessWidget {
  const ExplanationPanel({
    super.key,
    required this.reveal,
    this.onBeforeArticleOpen,
  });
  final Reveal reveal;
  final VoidCallback? onBeforeArticleOpen;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Inherit the host surface's text colour; no fill, so contrast stays theirs.
    final color =
        DefaultTextStyle.of(context).style.color ?? theme.colorScheme.onSurface;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.only(left: 12),
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Color(0xff81c784), width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xff81c784),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.correctAnswerLabel,
                    style: theme.textTheme.labelLarge?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            SelectionArea(
              child: Text(
                reveal.answer,
                key: const Key('reveal-answer'),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SelectionArea(
              child: MarkdownBody(
                data: reveal.explanation,
                imageBuilder: (_, _, _) => const SizedBox.shrink(),
                styleSheet: MarkdownStyleSheet.fromTheme(theme)
                    .copyWith(p: DefaultTextStyle.of(context).style),
              ),
            ),
            if (reveal.quizId != null &&
                reveal.questionId != null &&
                reveal.revision != null)
              QuestionArticleLink(
                quizId: reveal.quizId,
                questionId: reveal.questionId,
                revision: reveal.revision!.sha256,
                onBeforeOpen: onBeforeArticleOpen,
              ),
          ],
        ),
      ),
    );
  }
}

final fixtures = <PublicQuestion>[
  PublicQuestion(
    quizId: 'everyday-science',
    id: 'q-sun',
    revision: Revision(
      1,
      '2222222222222222222222222222222222222222222222222222222222222222',
    ),
    stem: 'Which option is our star?',
    kind: AnswerKind.singleChoice,
    options: const [
      PublicOption(id: 'opt-sun', text: 'The Sun'),
      PublicOption(id: 'opt-moon', text: 'The Moon'),
      PublicOption(id: 'opt-mars', text: 'Mars'),
      PublicOption(id: 'opt-venus', text: 'Venus'),
    ],
  ),
  PublicQuestion(
    quizId: 'everyday-science',
    id: 'q-water',
    revision: Revision(
      2,
      '3333333333333333333333333333333333333333333333333333333333333333',
    ),
    stem: 'Select states of water.',
    kind: AnswerKind.multipleChoice,
    options: const [
      PublicOption(id: 'opt-solid', text: 'Solid'),
      PublicOption(id: 'opt-liquid', text: 'Liquid'),
      PublicOption(id: 'opt-gas', text: 'Gas'),
      PublicOption(id: 'opt-plasma', text: 'Plasma'),
      PublicOption(id: 'opt-light', text: 'Light'),
    ],
  ),
  PublicQuestion(
    quizId: 'everyday-science',
    id: 'q-planet',
    revision: Revision(
      1,
      '4444444444444444444444444444444444444444444444444444444444444444',
    ),
    stem: 'Name the red planet.',
    kind: AnswerKind.normalizedText,
    options: const [
      PublicOption(id: 'opt-red', text: 'Red'),
      PublicOption(id: 'opt-blue', text: 'Blue'),
      PublicOption(id: 'opt-green', text: 'Green'),
      PublicOption(id: 'opt-white', text: 'White'),
      PublicOption(id: 'opt-black', text: 'Black'),
      PublicOption(id: 'opt-gold', text: 'Gold'),
    ],
  ),
];
