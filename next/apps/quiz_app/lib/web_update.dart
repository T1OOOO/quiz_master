import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'web_update_platform_stub.dart'
    if (dart.library.js_interop) 'web_update_platform_web.dart'
    as platform;
import 'ui_text.dart';

/// The native Light shell owns its two channels. Browsers poll the web release.
class WebUpdateGate extends StatefulWidget {
  const WebUpdateGate({
    required this.child,
    this.buildId = const String.fromEnvironment('QM_BUILD_ID'),
    this.fetchBuildId,
    this.reload,
    super.key,
  });

  static Future<void> showVersion(BuildContext context) async {
    final state = context.findAncestorStateOfType<_WebUpdateGateState>();
    if (state == null) return;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String t(String r, String en) => ru ? r : en.tr;
    final id = state.widget.buildId.trim();
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Версия и обновления', 'Version and updates')),
        content: Text(
          [
            id.isEmpty ? t('Локальная сборка', 'Local build') : id,
            if (kIsWeb)
              t(
                'Обновления проверяются автоматически.',
                'Updates are checked automatically.',
              ),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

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
  bool _failed = false;
  bool _checking = false;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    if (!platform.androidShell &&
        (kIsWeb || widget.fetchBuildId != null) &&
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
      final response =
          await Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          ).get<Object?>(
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
    if (platform.androidShell ||
        _checking ||
        !mounted ||
        widget.buildId.trim().isEmpty ||
        (!kIsWeb && widget.fetchBuildId == null))
      return;
    _checking = true;
    try {
      final published = await _publishedBuildId();
      if (mounted && published != null && published.isNotEmpty) {
        final next = published != widget.buildId.trim() ? published : null;
        if (next != _pending) setState(() => _pending = next);
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() {
      _refreshing = true;
      _failed = false;
    });
    try {
      await (widget.reload ?? platform.reloadPublishedApp)();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    // Keep the current route mounted and interactive while a round is in progress.
    return Column(
      children: [
        if (_pending != null)
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.system_update_alt_rounded, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _failed
                            ? (ru
                                  ? 'Не удалось обновить. Повторите попытку.'
                                  : 'Update failed. Try again.'.tr)
                            : (ru
                                  ? 'Доступна новая версия'
                                  : 'A new version is ready'.tr),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    FilledButton(
                      onPressed: _refreshing ? null : _refresh,
                      child: _refreshing
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(ru ? 'Обновить' : 'Update'.tr),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(key: const ValueKey('current-app'), child: widget.child),
      ],
    );
  }
}
