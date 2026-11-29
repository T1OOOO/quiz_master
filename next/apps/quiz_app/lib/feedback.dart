part of 'main.dart';

String feedbackRoute(Uri uri) {
  if (uri.path.startsWith('/join/')) return '/join/[invite]';
  // Send only known public routes; arbitrary paths may contain credentials.
  final path = uri.path;
  if (RegExp(
        r'^/(library|gallery|history|quizipedia|study|atlas/map-preview|atlas/history-map)?$',
      ).hasMatch(path) ||
      RegExp(r'^/(quiz|study)/[a-zA-Z0-9_.-]+(/practice)?$').hasMatch(path)) {
    return path;
  }
  return '/';
}

class _FeedbackOverlay extends ConsumerStatefulWidget {
  const _FeedbackOverlay({
    required this.router,
    required this.child,
    this.atlas = false,
  });
  final GoRouter router;
  final Widget child;
  final bool atlas;
  @override
  ConsumerState<_FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends ConsumerState<_FeedbackOverlay> {
  final _boundary = GlobalKey();
  bool _opening = false;

  Future<Uint8List?> _capture() async {
    try {
      final boundary = _boundary.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary || boundary.debugNeedsPaint) {
        return null;
      }
      final area = boundary.size.width * boundary.size.height;
      if (area <= 0) return null;
      // Keep PNG screenshots compact so detailed maps stay under the 2 MiB API limit.
      final ratio = min(
        MediaQuery.devicePixelRatioOf(context),
        min(1.5, sqrt(2200000 / area)),
      );
      final shot = await boundary.toImage(pixelRatio: ratio);
      try {
        final bytes = await shot.toByteData(format: ui.ImageByteFormat.png);
        if (bytes == null || bytes.lengthInBytes > 2 * 1024 * 1024) return null;
        return bytes.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        );
      } finally {
        shot.dispose();
      }
    } catch (_) {
      return null;
    }
  }

  Future<void> _open({
    String? atlasRoute,
    List<String> mapDetails = const [],
  }) async {
    if (_opening) return;
    final uri = widget.router.routeInformationProvider.value.uri;
    if (uri.path == '/feedback') return;
    final navContext = widget.router.routerDelegate.navigatorKey.currentContext;
    if (navContext == null) return;
    setState(() => _opening = true);
    final route = atlasRoute ?? feedbackRoute(uri);
    final size = MediaQuery.sizeOf(context);
    final details = <String, Object>{
      'route': route,
      'viewport': <String, num>{
        'width': size.width,
        'height': size.height,
        'dpr': MediaQuery.devicePixelRatioOf(context),
      },
      'locale': Localizations.localeOf(context).toLanguageTag(),
      'theme': Theme.of(context).brightness == Brightness.dark
          ? 'dark'
          : 'light',
      'platform': kIsWeb ? 'web' : Theme.of(context).platform.name,
      'app_version': const String.fromEnvironment(
        'QM_BUILD_ID',
        defaultValue: '1.0.0+1',
      ),
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
    final items = <String>['screen:$route', ...mapDetails];
    final journey = ref.read(journeyProvider);
    final quiz = journey.catalog?.quiz;
    if (quiz != null && route == '/quiz/${quiz.id}' && !journey.loading) {
      details['quiz_id'] = quiz.id;
      items.add('quiz:${quiz.id}');
      final attempt = journey.attempt;
      if (attempt != null &&
          journey.finish == null &&
          journey.index >= 0 &&
          journey.index < attempt.snapshots.length) {
        final id = attempt.snapshots[journey.index].questionId;
        final questions = quiz.questions.where((question) => question.id == id);
        if (questions.isNotEmpty) {
          details['question_id'] = id;
          details['attempt_id'] = attempt.id;
          details['question_text'] = String.fromCharCodes(
            questions.first.stem.runes.take(4000),
          );
          items.add('question:$id');
        }
      }
    }
    final client = ref.read(quizApiProvider);
    // Capture before adding a modal, and never capture the operator page.
    final png = route == '/join/[invite]'
        ? null
        : await _capture().timeout(
            const Duration(seconds: 3),
            onTimeout: () => null,
          );
    if (!mounted) return;
    if (widget.router.routeInformationProvider.value.uri != uri) {
      setState(() => _opening = false);
      return;
    }
    try {
      if (!navContext.mounted) return;
      final sent = await showDialog<bool>(
        context: navContext,
        barrierDismissible: false,
        builder: (_) => PointerInterceptor(
          intercepting: widget.atlas,
          child: _GlobalFeedbackDialog(
            client: client,
            details: details,
            items: items,
            screenshot: png,
          ),
        ),
      );
      if (sent == true && navContext.mounted) {
        ScaffoldMessenger.of(navContext).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(navContext)!.feedbackThankYouForYourFeedback,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.atlas) {
      return AtlasFeedbackScope(
        onFeedback: (history, mapDetails) => _open(
          atlasRoute: history ? '/atlas/history-map' : '/atlas/map-preview',
          mapDetails: mapDetails,
        ),
        child: RepaintBoundary(key: _boundary, child: widget.child),
      );
    }
    final finished = ref.watch(
      journeyProvider.select((journey) => journey.finish != null),
    );
    return ListenableBuilder(
      listenable: widget.router.routeInformationProvider,
      builder: (context, _) {
        final route = widget.router.routeInformationProvider.value.uri.path;
        final show =
            route != '/feedback' &&
            !(finished && (route == '/' || route.startsWith('/quiz/')));
        final button = FloatingActionButton.small(
          heroTag: 'feedback',
          tooltip: AppLocalizations.of(context)!.feedbackSendFeedback,
          onPressed: _opening ? null : _open,
          child: const Icon(Icons.support_agent),
        );
        if (route != '/quizipedia') {
          return Stack(
            children: [
              RepaintBoundary(key: _boundary, child: widget.child),
              if (show)
                PositionedDirectional(
                  end: 12,
                  bottom: 88 + MediaQuery.viewInsetsOf(context).bottom,
                  child: SafeArea(child: button),
                ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(
              child: RepaintBoundary(key: _boundary, child: widget.child),
            ),
            if (show && MediaQuery.viewInsetsOf(context).bottom == 0)
              ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    key: const Key('feedback-footer'),
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: button,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GlobalFeedbackDialog extends StatefulWidget {
  const _GlobalFeedbackDialog({
    required this.client,
    required this.details,
    required this.items,
    this.screenshot,
  });
  final QuizApiClient client;
  final Map<String, Object> details;
  final List<String> items;
  final Uint8List? screenshot;
  @override
  State<_GlobalFeedbackDialog> createState() => _GlobalFeedbackDialogState();
}

class _GlobalFeedbackDialogState extends State<_GlobalFeedbackDialog> {
  final _comment = TextEditingController();
  String _type = 'ui';
  bool _attach = true;
  bool _sending = false;
  bool _failed = false;
  Map<String, Object>? _payload;
  void _changed() => setState(() {
    _payload = null;
    _failed = false;
  });
  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final comment = _comment.text.trim();
    if (comment.isEmpty || comment.runes.length > 5000) return;
    _payload ??= <String, Object>{
      'request_id':
          'frq_${List.generate(16, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0')).join()}',
      'type': _type,
      'comment': comment,
      'item_ids': widget.items,
      'context': widget.details,
      if (_attach && widget.screenshot != null)
        'screenshot': base64Encode(widget.screenshot!),
    };
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      await widget.client.submitReport(_payload!);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = dark ? const Color(0xff202b25) : const Color(0xfffcf8ef);
    final ink = dark ? const Color(0xffe2efe5) : const Color(0xff233b31);
    final accent = dark ? const Color(0xffb4d4bd) : const Color(0xff315644);
    final field = dark ? const Color(0xff2b3a31) : const Color(0xfff1eee3);
    final border = dark ? const Color(0xff53665a) : const Color(0xffd7d9ca);
    final colors = theme.colorScheme.copyWith(
      primary: accent,
      onPrimary: dark ? const Color(0xff173323) : Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: ink,
    );
    final categories = {
      'ui': labels.feedbackApplicationProblem,
      'content': labels.feedbackQuestionProblem,
      'idea': labels.feedbackSuggestion,
    };
    final comment = _comment.text.trim();

    return PopScope(
      canPop: !_sending,
      child: Theme(
        data: theme.copyWith(
          colorScheme: colors,
          inputDecorationTheme: InputDecorationThemeData(
            filled: true,
            fillColor: field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: border),
            ),
          ),
        ),
        child: AlertDialog(
          backgroundColor: surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: border),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          titlePadding: const EdgeInsets.fromLTRB(18, 14, 8, 8),
          contentPadding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
          actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          scrollable: true,
          title: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: field,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.chat_bubble_outline_rounded, color: accent),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  labels.feedbackFeedback,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: labels.feedbackClose,
                onPressed: _sending
                    ? null
                    : () => Navigator.of(context).pop(false),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          content: SizedBox(
            width: 412,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.label_outline_rounded),
                  ),
                  items: [
                    for (final category in categories.entries)
                      DropdownMenuItem(
                        value: category.key,
                        child: Text(
                          category.value,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _sending
                      ? null
                      : (value) {
                          _type = value!;
                          _changed();
                        },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _comment,
                  enabled: !_sending,
                  maxLength: 5000,
                  minLines: 3,
                  maxLines: 6,
                  onChanged: (_) => _changed(),
                  decoration: InputDecoration(
                    alignLabelWithHint: true,
                    labelText: labels.feedbackComment,
                  ),
                ),
                CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 2),
                  value: _attach,
                  onChanged: _sending || widget.screenshot == null
                      ? null
                      : (value) {
                          _attach = value ?? false;
                          _changed();
                        },
                  secondary: const Icon(Icons.photo_outlined, size: 20),
                  title: Text(labels.feedbackAttachScreenshot),
                ),
                if (widget.screenshot == null)
                  Text(
                    labels.feedbackScreenshotUnavailableYouCanSendAComment,
                    style: theme.textTheme.bodySmall?.copyWith(color: ink),
                  ),
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      labels.feedbackCouldNotSendYourTextIsSavedPleaseRetry,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    _sending || comment.isEmpty || comment.runes.length > 5000
                    ? null
                    : _send,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_sending)
                      const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(Icons.arrow_upward_rounded, size: 19),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _sending ? labels.feedbackSending : labels.feedbackSend,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
