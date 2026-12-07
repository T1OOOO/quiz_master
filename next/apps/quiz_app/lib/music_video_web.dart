import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

class MusicVideo extends StatelessWidget {
  const MusicVideo({super.key, required this.id, required this.title});
  final String id, title;

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      final frame = element as web.HTMLIFrameElement;
      frame
        ..title = title
        ..allow = 'autoplay; encrypted-media; picture-in-picture; fullscreen'
        ..allowFullscreen = true
        ..referrerPolicy = 'strict-origin-when-cross-origin'
        ..src = Uri.https('www.youtube-nocookie.com', '/embed/$id', {
          'autoplay': '1',
          'origin': Uri.base.origin,
        }).toString();
      frame.style
        ..width = '100%'
        ..height = '100%'
        ..border = '0';
    },
  );
}
