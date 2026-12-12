import 'dart:convert';

import 'package:dio/dio.dart';

import 'android_install_stub.dart'
    if (dart.library.js_interop) 'android_install_web.dart';

const _releasePath = '/app-bundle/android/';

bool isAndroidInstallBrowser(String userAgent) {
  final agent = userAgent.toLowerCase();
  return agent.contains('android') &&
      !agent.contains('; wv') &&
      !agent.contains('quizipediaandroidshell');
}

class AndroidInstallRelease {
  const AndroidInstallRelease._(
    this.versionCode,
    this.url,
    this.preview,
    this.versionName,
    this.sizeBytes,
  );
  final String versionName;
  final int sizeBytes;

  final int versionCode;
  final Uri url;
  final bool preview;

  void download() => downloadAndroidApk(url.toString(), url.pathSegments.last);

  static bool _localPreview(Uri origin) =>
      const {'localhost', '127.0.0.1', '::1'}.contains(origin.host);

  static bool _canLoad(Uri origin) =>
      origin.scheme == 'https' && origin.host.isNotEmpty ||
      origin.scheme == 'http' && _localPreview(origin);

  static AndroidInstallRelease? parse(Uri origin, Object? manifest) {
    if (!_canLoad(origin) || manifest is! Map) return null;
    final version = manifest['versionCode'];
    final name = manifest['versionName'];
    final file = manifest['file'];
    final size = manifest['size'];
    final digest = manifest['sha256'];
    if (version is! int ||
        version <= 0 ||
        version > 2100000000 ||
        name is! String ||
        name.trim().isEmpty ||
        file != 'quizipedia-$version.apk' ||
        size is! int ||
        size <= 0 ||
        size > 100 * 1024 * 1024 ||
        digest is! String ||
        !RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(digest)) {
      return null;
    }
    return AndroidInstallRelease._(
      version,
      origin.resolve('$_releasePath$file'),
      _localPreview(origin),
      name.trim(),
      size,
    );
  }

  static bool get canDownloadFromBrowser {
    final agent = browserUserAgent.toLowerCase();
    return agent.isNotEmpty &&
        !agent.contains('; wv') &&
        !agent.contains('quizipediaandroidshell');
  }

  static Future<AndroidInstallRelease?> published() => _fetch(
    Uri.base.scheme == 'https' || _localPreview(Uri.base)
        ? Uri.base
        : Uri.parse('https://quiz.kotopedia.org/'),
  );

  static Future<AndroidInstallRelease?> check({bool anyBrowser = false}) async {
    final origin = Uri.base;
    if (!(anyBrowser
            ? canDownloadFromBrowser
            : isAndroidInstallBrowser(browserUserAgent)) ||
        !_canLoad(origin)) {
      return null;
    }
    return _fetch(origin);
  }

  static Future<AndroidInstallRelease?> _fetch(Uri origin) async {
    final client = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
      ),
    );
    try {
      final response = await client.getUri<Object>(
        origin
            .resolve('${_releasePath}latest.json')
            .replace(
              queryParameters: {
                't': DateTime.now().millisecondsSinceEpoch.toString(),
              },
            ),
      );
      final data = response.data;
      return parse(origin, data is String ? jsonDecode(data) : data);
    } on DioException {
      return null;
    } on FormatException {
      return null;
    } finally {
      client.close();
    }
  }
}
