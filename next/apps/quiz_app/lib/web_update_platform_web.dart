import 'dart:js_interop';

@JS('window.location.reload')
external void _reload();

Future<void> reloadPublishedApp() async {
  _reload();
}

@JS('window.navigator.userAgent')
external String get _userAgent;
bool get androidShell => _userAgent.contains('QuizipediaAndroidShell/');
