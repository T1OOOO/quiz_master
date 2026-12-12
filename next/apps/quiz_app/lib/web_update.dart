import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'web_update_platform_stub.dart'
    if (dart.library.js_interop) 'web_update_platform_web.dart'
    as platform;

/// Looks for a published web bundle without disrupting an active quiz.
///
/// The check is deliberately passive. It runs when the application resumes and
/// at a modest interval, then lets the learner choose when to refresh.
class WebUpdateGate extends StatefulWidget {
  const WebUpdateGate({
    required this.child,
    this.buildId = const String.fromEnvironment('QM_BUILD_ID'),
    this.fetchBuildId,
    this.reload,
    super.key,
  });

  final Widget child;
  final String buildId;
  final Future<String?> Function()? fetchBuildId;
  final Future<void> Function()? reload;

  @override
  State<WebUpdateGate> createState() => _WebUpdateGateState();
}

class _WebUpdateGateState extends State<WebUpdateGate> {
  static const _checkInterval = Duration(minutes: 1);
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  String? _pending;
  String? _dismissed;
  bool _checking = false;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    if ((kIsWeb || widget.fetchBuildId != null) &&
        widget.buildId.trim().isNotEmpty) {
      _check();
      _timer = Timer.periodic(_checkInterval, (_) => _check());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<String?> _publishedBuildId() async {
    if (widget.fetchBuildId case final fetch?) return fetch();
    try {
      final response = await Dio().get<Object?>(
        Uri.base.resolve('version.json').toString(),
        queryParameters: {'t': DateTime.now().millisecondsSinceEpoch},
        options: Options(
          headers: const {'Cache-Control': 'no-cache'},
          responseType: ResponseType.json,
        ),
      );
      final data = response.data;
      if (data is Map) return data['build_id']?.toString().trim();
    } on DioException {
      // Offline learners continue with their current round.
    }
    return null;
  }

  Future<void> _check() async {
    if (_checking ||
        !mounted ||
        widget.buildId.trim().isEmpty ||
        (!kIsWeb && widget.fetchBuildId == null))
      return;
    _checking = true;
    try {
      final published = await _publishedBuildId();
      if (mounted && published != null && published.isNotEmpty) {
        final next =
            published != widget.buildId.trim() && published != _dismissed
            ? published
            : null;
        if (next != _pending) setState(() => _pending = next);
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    await (widget.reload ?? platform.reloadPublishedApp)();
    if (mounted) setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        widget.child,
        if (_pending != null)
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Material(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              ru
                                  ? 'Доступна новая версия'
                                  : 'A new version is ready',
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FilledButton(
                            onPressed: _refreshing ? null : _refresh,
                            child: _refreshing
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(ru ? 'Обновить' : 'Update'),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              semanticLabel: ru ? 'Позже' : 'Later',
                            ),
                            onPressed: () => setState(() {
                              _dismissed = _pending;
                              _pending = null;
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
