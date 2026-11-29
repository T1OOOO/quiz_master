import 'dart:js_interop';

@JS('navigator.userAgent')
external JSString get _browserUserAgent;

String get browserUserAgent => _browserUserAgent.toDart;

@JS('document.createElement')
external _DownloadLink _createElement(JSString tag);

extension type _DownloadLink(JSObject _) implements JSObject {
  external set href(JSString value);
  external set download(JSString value);
  external void click();
}

void downloadAndroidApk(String url, String filename) {
  _createElement('a'.toJS)
    ..href = url.toJS
    ..download = filename.toJS
    ..click();
}
