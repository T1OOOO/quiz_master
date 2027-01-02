import 'quiz_outcome.dart';

import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import 'anatomy_practice.dart';
import 'ui_text.dart';

const supportsAnatomy3D = true;
const _messagePrefix = 'quiz-anatomy:';

class AnatomyModelView extends StatefulWidget {
  const AnatomyModelView({
    super.key,
    required this.language,
    this.practice,
    required this.onStructure,
  });

  final String language;
  final AnatomyPractice? practice;
  final ValueChanged<String> onStructure;

  @override
  State<AnatomyModelView> createState() => _AnatomyModelViewState();
}

class _AnatomyModelViewState extends State<AnatomyModelView> {
  web.HTMLIFrameElement? _frame;
  late final JSFunction _listener = _onMessage.toJS;

  @override
  void initState() {
    super.initState();
    web.window.addEventListener('message', _listener);
  }

  void _onMessage(web.Event event) {
    final message = event as web.MessageEvent;
    final frame = _frame;
    if (frame == null ||
        message.origin != web.window.location.origin ||
        message.source != frame.contentWindow) {
      return;
    }
    final data = message.data;
    if (!data.isA<JSString>()) return;
    final value = (data as JSString).toDart;
    final score = RegExp(r'^quiz-score:(organs|skeleton):(\d+):(\d+)$')
        .firstMatch(value);
    if (score != null && score[1] == widget.practice?.name) {
      QuizOutcomeScope.report(
        context,
        int.parse(score[2]!),
        int.parse(score[3]!),
      );
      return;
    }
    if (value.startsWith(_messagePrefix)) {
      widget.onStructure(value.substring(_messagePrefix.length));
    }
  }

  @override
  void dispose() {
    web.window.removeEventListener('message', _listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      final viewerUrl = Uri.base.resolve('assets/anatomy/index.html');
      _frame = frame
        ..title = widget.language == 'ru'
            ? 'Атлас человека в 3D'
            : '3D human atlas'.tr
        // Resolve against the app's <base href>, so hosted sub-paths work too.
        ..src = viewerUrl
            .replace(
              queryParameters: {
                'lang': widget.language,
                'v': const String.fromEnvironment(
                  'QM_BUILD_ID',
                  defaultValue: 'anatomy-23',
                ),
                if (widget.practice != null) 'practice': widget.practice!.name,
              },
            )
            .toString()
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%';
    },
  );
}
