import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/android_install.dart';

void main() {
  final origin = Uri.parse('https://quiz.kotopedia.org/#/atlas/map-preview');
  final manifest = {
    'versionCode': 12,
    'versionName': '1.2.0',
    'file': 'quizipedia-12.apk',
    'size': 10500000,
    'sha256': List.filled(64, 'a').join(),
  };

  test('only Android browsers can see the install offer', () {
    const android = 'Mozilla/5.0 (Linux; Android 13) Chrome/130 Mobile';
    expect(isAndroidInstallBrowser(android), isTrue);
    expect(
      isAndroidInstallBrowser('Mozilla/5.0 (Linux; Android 13; wv)'),
      isFalse,
    );
    expect(
      isAndroidInstallBrowser('$android QuizipediaAndroidShell/1'),
      isFalse,
    );
    expect(isAndroidInstallBrowser('Mozilla/5.0 (iPhone) Safari'), isFalse);
    expect(isAndroidInstallBrowser('Mozilla/5.0 (Windows) Chrome'), isFalse);
  });

  test('APK must match the release manifest and stay on the atlas origin', () {
    final release = AndroidInstallRelease.parse(origin, manifest);
    expect(release?.versionCode, 12);
    expect(
      release?.url,
      Uri.parse(
        'https://quiz.kotopedia.org/app-bundle/android/quizipedia-12.apk',
      ),
    );
    for (final invalid in [
      {...manifest, 'file': 'https://example.org/quizipedia-12.apk'},
      {...manifest, 'file': '../quizipedia-12.apk'},
      {...manifest, 'file': 'quizipedia-11.apk'},
      {...manifest, 'size': 0},
      {...manifest, 'sha256': 'unverified'},
      '<html>Web app fallback</html>',
      null,
    ]) {
      expect(AndroidInstallRelease.parse(origin, invalid), isNull);
    }
    expect(
      AndroidInstallRelease.parse(
        Uri.parse('http://quiz.kotopedia.org'),
        manifest,
      ),
      isNull,
    );
    expect(
      AndroidInstallRelease.parse(
        Uri.parse('http://127.0.0.1:8898'),
        manifest,
      )?.preview,
      isTrue,
    );
  });
}
