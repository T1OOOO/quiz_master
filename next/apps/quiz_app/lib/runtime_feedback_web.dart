import 'dart:js_interop';

@JS('quizRuntimeBuild')
external JSFunction? get _reportBuild;
@JS('navigator.vibrate')
external JSFunction? get _vibrate;
@JS('navigator')
external JSObject get _navigator;

void reportBuild(String id) {
  if (id.isNotEmpty) _reportBuild?.callAsFunction(null, id.toJS);
}

void boundaryTick() {
  _vibrate?.callAsFunction(_navigator, 8.toJS);
}
