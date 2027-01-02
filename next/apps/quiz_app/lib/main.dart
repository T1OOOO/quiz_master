import 'after_midnight.dart';
import 'contents_layout.dart';
import 'family_explorer.dart';
import 'quiz_emblem.dart';

import 'package:quiz_app/quiz_outcome.dart';

import 'team_profile.dart';
// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use

import 'catalog_tags.dart';
import 'downloads.dart';
import 'album_frame.dart';
import 'glass.dart';
import 'quiz_theme.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:maplibre_gl/maplibre_gl.dart'
    show MapLibreJsSource, MapLibreMap;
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
import 'web_update.dart';
import 'atlas_media.dart';
import 'fact_practice.dart';
import 'fact_practice_models.dart';
import 'quiz_chapters.dart';
import 'periodic_table.dart';
import 'science_page.dart';
import 'screen_catalog.dart';
import 'literature_catalog.dart';
import 'topic_collections.dart';
import 'learning_topic.dart';
import 'topic_essay.dart';
import 'picture_quiz.dart';
import 'playable_counts.dart';
import 'music_video_stub.dart'
    if (dart.library.js_interop) 'music_video_web.dart';
import 'anatomy_practice.dart';
import 'human_atlas.dart';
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
import 'category_labels.dart';
import 'study_titles.dart';
import 'ui_text.dart';

part 'api_models.dart';
part 'appearance.dart';
part 'api_repository.dart';
part 'journey.dart';
part 'journey_pages.dart';
part 'discovery.dart';
part 'play_home.dart';
part 'home_index.dart';
part 'cut_trainer.dart';
part 'variety_expansion.dart';
part 'greens_additions.dart';
part 'branding_additions.dart';
part 'recipe_ingredients.dart';
part 'variety_page.dart';
part 'superhero_directory.dart';
part 'variety_index.dart';
part 'variety_nature.dart';
part 'variety_reader.dart';
part 'variety_guide.dart';
part 'guide_index.g.dart';
part 'variety_identifiers.dart';
part 'collection_round.dart';
part 'variety_extra.dart';
part 'variety_additions.dart';
part 'variety_meats.dart';
part 'variety_media.dart';
part 'variety_verified.dart';
part 'variety_notes.dart';
part 'variety_practice.dart';
part 'home_cards.g.dart';
part 'quiz_visits.dart';
part 'topic_art.dart';
part 'series_page.dart';
part 'source_style.dart';
part 'study_pages.dart';
part 'study_question_art.dart';
part 'popular_music.dart';
part 'band_catalog.dart';
part 'cinema_music.dart';
part 'quiz_preparation.dart';
part 'feedback.dart';
part 'feedback_admin.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runtime.reportBuild(const String.fromEnvironment('QM_BUILD_ID'));
  if (kIsWeb) {
    // The map engine ships with the app: the atlas must not depend on a
    // third-party CDN being reachable.
    MapLibreMap.webLibrarySource = MapLibreJsSource.urls(
      scriptUrl: Uri.base.resolve('maplibre/maplibre-gl.js').toString(),
      styleUrl: Uri.base.resolve('maplibre/maplibre-gl.css').toString(),
    );
  }
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 2),
    );
  } catch (_) {
    // A private browser may not provide persistent storage.
  }
  runApp(
    ProviderScope(
      overrides: [_preferences.overrideWithValue(prefs)],
      child: const QuizApp(defaultLocale: null),
    ),
  );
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
      theme: quizTheme(Brightness.light),
      darkTheme: quizTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(localeProvider) ?? widget.defaultLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: (requested, supported) {
        for (final preferred in requested ?? const <Locale>[]) {
          for (final choice in supported) {
            if (preferred.languageCode == choice.languageCode) return choice;
          }
        }
        return const Locale('ru');
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      builder: (context, child) {
        uiLanguage = Localizations.localeOf(context).languageCode;
        return NotificationListener<OverscrollNotification>(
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
          child: WebUpdateGate(child: child!),
        );
      },
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        // Answering flows remain scrollable, but their scroll indicators are
        // visual noise on both touch devices and desktop.
        scrollbars: false,
        dragDevices: {
          ...const MaterialScrollBehavior().dragDevices,
          PointerDeviceKind.mouse,
        },
      ),
    );
  }
}

GoRouter createRouter({String initialLocation = '/'}) {
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final contentNavigator = GlobalKey<NavigatorState>();
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (_, _) => const _MissingPage(),
    routes: [
      ShellRoute(
        builder: (context, state, child) => _MainNavigation(
          path: state.uri.path,
          resetPages: () {},
          child: Theme(data: quizTheme(Brightness.dark), child: child),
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
              onHome: () =>
                  context.canPop() ? context.pop() : context.go('/quizipedia'),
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
              onExit: () => context.canPop()
                  ? context.pop()
                  : context.go('/atlas/map-preview'),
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
        builder: (context, state, child) => _TrackQuizVisit(
          uri: state.uri,
          child: _MainNavigation(
            path: state.uri.path,
            resetPages: () => contentNavigator.currentState?.popUntil(
              (route) => route.isFirst,
            ),
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: '/downloads',
            builder: (_, __) => const DownloadsPage(),
          ),
          GoRoute(
            path: '/quizipedia',
            builder: (context, state) => QuizipediaPage(
              simpleHome: true,
              onSettings: () => showAppearanceSheet(context),
              homeTopic: state.uri.queryParameters['topic'],
              homeBuilder: (cards) => _PlayHome(
                atlasCards: cards,
                key: ValueKey(state.uri.queryParameters['topic']),
                topic: state.uri.queryParameters['topic'],
                mode: state.uri.queryParameters['mode'],
                section: state.uri.queryParameters['section'],
              ),
              onOpenMap: () => context.push('/atlas/map-preview'),
            ),
          ),
          GoRoute(
            path: '/quizipedia/tags',
            builder: (context, state) {
              final query = state.uri.queryParameters;
              return CatalogTagsPage(
                key: ValueKey(state.uri),
                collection: query['collection'],
                initialTag: switch ((query['facet'], query['value'])) {
                  (final String facet, final String value) => (
                    facet: facet,
                    value: value,
                  ),
                  _ => null,
                },
                quiz: (questions) =>
                    PictureQuizPage.tagRound(context, questions),
              );
            },
          ),
          GoRoute(
            path: '/series/:kind/:id',
            builder: (_, state) => _ChapterPage(
              key: ValueKey(state.uri),
              kind: state.pathParameters['kind']!,
              readMode: state.uri.queryParameters['read'] == '1',
              id: state.pathParameters['id']!,
              part: int.tryParse(state.uri.queryParameters['part'] ?? ''),
            ),
          ),
          GoRoute(
            path: '/play/:id',
            redirect: (_, state) => _validGameId(state.pathParameters['id']!)
                ? null
                : '/quizipedia',
            builder: (context, state) => KeyedSubtree(
              key: ValueKey(state.uri),
              child: _directGame(
                context,
                state.pathParameters['id']!,
                read: state.uri.queryParameters['read'] == '1',
                group: state.uri.queryParameters['group'],
                fields: state.uri.queryParameters['fields'],
              )!,
            ),
          ),
          GoRoute(
            path: '/lesson/play/:id',
            redirect: (_, state) =>
                const {'find', 'outline'}.contains(state.pathParameters['id'])
                ? '/atlas/map-preview'
                : '/quizipedia',
          ),
          GoRoute(
            path: '/varieties/superheroes',
            builder: (_, s) => SuperheroDirectory(
              initialQuery: s.uri.queryParameters['find'] ?? '',
            ),
          ),
          GoRoute(path: '/varieties', builder: (_, _) => const VarietyPage()),
          GoRoute(
            path: '/varieties/:kind/card/:number',
            redirect: (_, s) {
              final kind = s.pathParameters['kind'];
              final item = _varietyItems
                  .where((i) => i.slug == kind)
                  .firstOrNull;
              if (item == null) return '/varieties';
              // These open cards over the gallery and have no page of their own.
              return item.guideOnly ? '/varieties/$kind' : null;
            },
            builder: (_, s) => _VarietyReader(
              item: _varietyItems.firstWhere(
                (i) => i.slug == s.pathParameters['kind'],
              ),
              start: int.tryParse(s.pathParameters['number']!) ?? 0,
              continent: s.uri.queryParameters['continent'] ?? '',
              initialQuery: s.uri.queryParameters['q'] ?? '',
            ),
          ),
          GoRoute(
            path: '/varieties/:kind',
            redirect: (_, s) =>
                _varietyItems.any((i) => i.slug == s.pathParameters['kind'])
                ? null
                : '/varieties',
            builder: (context, s) {
              final item = _varietyItems.firstWhere(
                (i) => i.slug == s.pathParameters['kind'],
              );
              if ((s.uri.queryParameters['guide'] == '1' || item.guideOnly) &&
                  _guideIndex.containsKey(item.slug)) {
                return _GuidePage(
                  key: ValueKey(s.uri),
                  item: item,
                  initialQuery: s.uri.queryParameters['find'] ?? '',
                  play: s.uri.queryParameters['play'] == '1',
                );
              }
              if (s.uri.queryParameters['trainer'] == '1' &&
                  const {'beef', 'pork'}.contains(item.slug)) {
                return KeyedSubtree(
                  key: ValueKey(item.slug),
                  child: _CutTrainer(
                    kind: item.slug,
                    ru: Localizations.localeOf(context).languageCode == 'ru',
                  ),
                );
              }
              return KeyedSubtree(
                key: ValueKey(s.uri),
                child: item.kind == null
                    ? _VarietyReader(
                        item: item,
                        playing: s.uri.queryParameters['play'] == '1',
                        continent: s.uri.queryParameters['continent'] ?? '',
                        initialQuery: s.uri.queryParameters['find'] ?? '',
                      )
                    : VarietyPractice(
                        kind: item.slug,
                        initialQuery: s.uri.queryParameters['find'] ?? '',
                        play: s.uri.queryParameters['play'] == '1',
                      ),
              );
            },
          ),
          GoRoute(
            path: '/atlases/anatomy',
            builder: (_, _) => const HumanAtlasPage(),
          ),
          GoRoute(
            path: '/atlases/elements',
            builder: (_, _) => const PeriodicTablePage(),
          ),
          GoRoute(
            path: '/atlases',
            builder: (context, _) => QuizipediaPage(
              simpleHome: true,
              onExit: () =>
                  context.canPop() ? context.pop() : context.go('/quizipedia'),
              onOpenMap: () => context.push('/atlas/map-preview'),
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
          GoRoute(
            path: '/after-midnight',
            builder: (_, _) => const MidnightParty(),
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
            builder: (_, state) => CatalogPage(
              key: ValueKey(state.uri.toString()),
              quizId: state.pathParameters['quizId']!,
              round: state.uri.queryParameters.containsKey('round')
                  ? int.tryParse(state.uri.queryParameters['round']!) ?? -1
                  : null,
              difficulty: difficultyBandFromWire(
                state.uri.queryParameters['difficulty'],
              ),
            ),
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

/// Shown for an address the app does not know, such as an outdated link.
class _MissingPage extends StatelessWidget {
  const _MissingPage();
  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Theme(
      data: quizTheme(Brightness.dark),
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.explore_off_outlined, size: 56),
                  const SizedBox(height: 12),
                  Text(
                    ru ? 'Такой страницы нет' : 'There is no such page'.tr,
                    textAlign: TextAlign.center,
                    style: quizTheme(Brightness.dark).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ru
                        ? 'Возможно, ссылка устарела или в адресе опечатка.'
                        : 'The link may be old or the address mistyped.'.tr,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('missing-page-home'),
                    onPressed: () => context.go('/quizipedia'),
                    child: Text(ru ? 'К темам' : 'To the topics'.tr),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
  Widget build(BuildContext context) => NightBackdrop(child: _page(context));

  Widget _page(BuildContext context) {
    final glass = Glass.of(context);
    final strings = AppLocalizations.of(context)!;
    final map = path.startsWith('/atlas/');
    final body = _FeedbackOverlay(
      router: GoRouter.of(context),
      atlas: map,
      child: child,
    );
    if (map && MediaQuery.sizeOf(context).width < 1120) return body;
    final inQuiz = [
      '/play/',
      '/quiz/',
      '/study/',
      '/series/',
    ].any(path.startsWith);
    final inCollection = path.startsWith('/varieties/');
    final inLibrary = path == '/study' || path.startsWith('/study/');
    final inAtlases = path == '/atlases' || path.startsWith('/atlases/');
    if (!map &&
        !inCollection &&
        !inQuiz &&
        !inLibrary &&
        !inAtlases &&
        !{
          '/quizipedia',
          '/history',
          '/quizipedia/tags',
          '/varieties',
        }.contains(path)) {
      return Scaffold(body: body);
    }

    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final selected = switch (path) {
      '/history' => null,
      '/varieties' => 2,
      _ when inCollection => 2,
      _ when inLibrary => 1,
      _ when inAtlases || map => null,
      _ => 0,
    };
    final sections = [
      ('/quizipedia', 'quizipedia/lesson-cat-globe', strings.uiTopics),
      (
        '/study',
        'quizipedia/lesson-cat-book',
        ru ? 'Библиотека' : 'Library'.tr,
      ),
      (
        '/varieties',
        'quizipedia/lesson-cat-pasta',
        ru ? 'Виды' : 'Varieties'.tr,
      ),
    ];
    Widget navigationArt(String art, double size) => ClipRRect(
      borderRadius: BorderRadius.circular(size * .28),
      child: Image.asset(
        'assets/$art.webp',
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        excludeFromSemantics: true,
      ),
    );
    final shortcutStyle = TextButton.styleFrom(
      minimumSize: const Size(88, 0),
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
    void select(int index) {
      resetPages();
      context.go(sections[index].$1);
    }

    if (MediaQuery.sizeOf(context).width >= 1120) {
      return Scaffold(
        body: Row(
          // Like bottom navigation, paint the rail after the route so it stays
          // visible to assistive technology while the route is active.
          textDirection: Directionality.of(context) == TextDirection.ltr
              ? TextDirection.rtl
              : TextDirection.ltr,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(size: constraints.biggest),
                  child: body,
                ),
              ),
            ),
            SafeArea(
              right: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                child: Material(
                  clipBehavior: Clip.antiAlias,
                  color: glass.core,
                  shape: GlassBorder.of(glass),
                  child: NavigationRail(
                    backgroundColor: glass.core,
                    useIndicator: false,
                    labelType: NavigationRailLabelType.all,
                    groupAlignment: -1,
                    minWidth: 96,
                    scrollable: true,
                    selectedIndex: selected,
                    onDestinationSelected: select,
                    trailing: Column(
                      children: [
                        const SizedBox(width: 44, child: Divider()),
                        for (final (url, art, label) in [
                          (
                            '/atlas/map-preview',
                            'categories/cat-atlas/geography',
                            strings.uiMap,
                          ),
                          (
                            '/atlases/anatomy',
                            'categories/cat-atlas/biology',
                            ru ? 'Анатомия' : 'Anatomy'.tr,
                          ),
                          (
                            '/play/greek-family',
                            'categories/cat-atlas/mythology',
                            ru ? 'Боги\nДревней Греции' : 'Greek gods'.tr,
                          ),
                          (
                            '/varieties/beef?trainer=1',
                            'quizipedia/lesson-cat-pan',
                            ru ? 'Разделка' : 'Meat cuts'.tr,
                          ),
                          (
                            '/atlases/elements',
                            'categories/cat-atlas/science',
                            ru ? 'Элементы' : 'Elements'.tr,
                          ),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: TextButton(
                              style:
                                  path == url ||
                                      (art == 'quizipedia/lesson-cat-pan' &&
                                          const {
                                            '/varieties/beef',
                                            '/varieties/pork',
                                          }.contains(path) &&
                                          GoRouter.of(context)
                                                  .routeInformationProvider
                                                  .value
                                                  .uri
                                                  .queryParameters['trainer'] ==
                                              '1') ||
                                      (map && url == '/atlas/map-preview')
                                  ? shortcutStyle.copyWith(
                                      backgroundColor: WidgetStatePropertyAll(
                                        glass.header,
                                      ),
                                      side: WidgetStatePropertyAll(
                                        BorderSide(color: glass.accent),
                                      ),
                                    )
                                  : shortcutStyle,
                              onPressed: () {
                                if (path == url) return;
                                // Only one interactive scene should own the canvas or iframe.
                                if (map || inAtlases) {
                                  if (context.canPop()) {
                                    context.pushReplacement(url);
                                  } else {
                                    context.go(url);
                                  }
                                } else {
                                  context.push(url);
                                }
                              },
                              child: Column(
                                children: [
                                  navigationArt(art, 36),
                                  const SizedBox(height: 3),
                                  Text(
                                    label,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          height: 1.1,
                                          fontWeight: FontWeight.w700,
                                          color: glass.text,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    destinations: [
                      for (final (_, art, label) in sections)
                        NavigationRailDestination(
                          icon: Padding(
                            padding: const EdgeInsets.all(5.5),
                            child: navigationArt(art, 44),
                          ),
                          selectedIcon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: glass.header,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: glass.accent,
                                width: 1.5,
                              ),
                            ),
                            child: navigationArt(art, 44),
                          ),
                          label: Text(label),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: inAtlases || map
          ? null
          : NavigationBar(
              height: 63,
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              selectedIndex: selected ?? 0,
              onDestinationSelected: select,
              destinations: [
                for (final (_, art, label) in sections)
                  NavigationDestination(
                    icon: navigationArt(art, 32),
                    label: label,
                  ),
              ],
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
          tooltip: languageName(const Locale('tr')),
          onPressed: () =>
              ref.read(localeProvider.notifier).select(const Locale('tr')),
          icon: const Icon(Icons.g_translate),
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
    this.answerFeedback,
  });
  final PublicQuestion question;
  final ValueChanged<Object> onAnswer;
  final bool submitting;
  final Reveal? reveal;
  final bool showExplanation;
  final StagedAnswer? initialAnswer;
  final Widget? answerFeedback;
  @override
  State<QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<QuestionCard> {
  String? single;
  final multiple = <String>{};
  final text = TextEditingController();
  // The selectable stem must not steal the first Tab stop from the answers.
  final _stemFocus = FocusNode(
    debugLabel: 'question stem',
    skipTraversal: true,
  );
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
    _stemFocus.dispose();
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
    final glass = Glass.of(context);
    // Six answers must fit a small phone without scrolling.
    final tight = compact && widget.question.options.length > 4;
    final density = VisualDensity(
      vertical: tight
          ? -4
          : compact
          ? -1
          : 0,
    );
    Widget answer(int index, String text) => Row(
      children: [
        GlassLetter(index, size: tight ? 28 : 36),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: glass.text,
            ),
          ),
        ),
      ],
    );
    final choices = widget.question.options.indexed.map((
      (int, PublicOption) row,
    ) {
      final (index, option) = row;
      return switch (widget.question.kind) {
        AnswerKind.singleChoice => _ChoiceControl(
          label: option.text,
          stableId: option.id,
          selected: single == option.id,
          disabled: disabled,
          correct: widget.reveal?.correctOptionIds.contains(option.id),
          onActivate: () => _selectSingle(option.id),
          child: RadioListTile<String>(
            dense: compact,
            visualDensity: density,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            value: option.id,
            groupValue: single,
            onChanged: disabled ? null : (id) => _selectSingle(id!),
            controlAffinity: ListTileControlAffinity.trailing,
            title: answer(index, option.text),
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
            visualDensity: density,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10),
            value: multiple.contains(option.id),
            onChanged: disabled ? null : (_) => _toggleMultiple(option.id),
            controlAffinity: ListTileControlAffinity.trailing,
            title: answer(index, option.text),
          ),
        ),
        AnswerKind.normalizedText => const SizedBox.shrink(),
      };
    }).toList();
    final inset = tight
        ? 8.0
        : compact
        ? 12.0
        : 18.0;
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: inset + 4,
              vertical: tight ? 4 : inset,
            ),
            decoration: BoxDecoration(
              color: glass.header,
              border: Border(bottom: BorderSide(color: glass.border)),
            ),
            child: SelectionArea(
              focusNode: _stemFocus,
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
          ),
          Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (questionImage != null) ...[
                  const SizedBox(height: 12),
                  _QuestionMedia(media: questionImage),
                ],
                ?widget.answerFeedback,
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
                      padding: EdgeInsets.only(
                        bottom: tight
                            ? 2
                            : compact
                            ? 6
                            : 9,
                      ),
                      child: choice,
                    ),
                if (widget.reveal != null && widget.showExplanation)
                  ExplanationPanel(reveal: widget.reveal!),
              ],
            ),
          ),
        ],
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
        ? (russian ? 'Изображение вопроса' : 'Question image'.tr)
        : alt;
    final unavailable = russian
        ? 'Изображение недоступно'
        : 'Image unavailable'.tr;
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
              : Glass.of(context).tile,
          border: Border.all(
            color: widget.correct == true
                ? Theme.of(context).colorScheme.tertiary
                : widget.correct == false && widget.selected
                ? Theme.of(context).colorScheme.error
                : _focused || widget.selected
                ? Theme.of(context).colorScheme.primary
                : Glass.of(context).border,
            width: widget.selected || widget.correct == true ? 2 : 1.2,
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
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: Theme.of(context).colorScheme.tertiary,
              width: 4,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.tertiary,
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
            if (reveal.quizId != null)
              _MoreAfterAnswer(reveal, onBeforeArticleOpen),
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
