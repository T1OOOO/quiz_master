import 'dart:js_interop';

@JS('window.location.reload')
external void _reload();

Future<void> reloadPublishedApp() async {
  _reload();
}
