import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'knowledge_map/android_install.dart';
import 'ui_text.dart';

class DownloadsPage extends StatefulWidget {
  const DownloadsPage({super.key});
  @override
  State<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends State<DownloadsPage> {
  late Future<AndroidInstallRelease?> release =
      AndroidInstallRelease.published();
  static final site = Uri.parse('https://quiz.kotopedia.org/');

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String t(String r, String e) => ru ? r : e.tr;
    void notice(String message) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> open(Uri uri) async {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {}
      notice(
        t(
          'Не удалось открыть ссылку. Скопируйте её в браузер.',
          'Could not open the link. Copy it into a browser.',
        ),
      );
    }

    Widget card(
      IconData icon,
      String title,
      String description,
      Uri url,
      String label,
      VoidCallback onTap,
    ) => Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(description),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton(onPressed: onTap, child: Text(label)),
                IconButton(
                  tooltip: t('Скопировать ссылку', 'Copy link'),
                  icon: const Icon(Icons.link),
                  onPressed: () async {
                    try {
                      await Clipboard.setData(
                        ClipboardData(text: url.toString()),
                      );
                      notice(t('Ссылка скопирована', 'Link copied'));
                    } catch (_) {
                      if (context.mounted)
                        showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(
                            content: SelectableText(url.toString()),
                          ),
                        );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/quizipedia'),
        ),
        title: Text(t('Скачать приложение', 'Download app')),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FutureBuilder<AndroidInstallRelease?>(
                  future: release,
                  builder: (c, s) {
                    if (s.connectionState != ConnectionState.done)
                      return const LinearProgressIndicator();
                    final apk = s.data;
                    if (apk == null)
                      return Card(
                        child: ListTile(
                          title: Text(
                            t(
                              'Не удалось получить версию Android Light',
                              'Android Light version unavailable',
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: t('Повторить', 'Retry'),
                            onPressed: () => setState(
                              () => release = AndroidInstallRelease.published(),
                            ),
                            icon: const Icon(Icons.refresh),
                          ),
                        ),
                      );
                    final size = (apk.sizeBytes / 1048576).toStringAsFixed(1);
                    return card(
                      Icons.android,
                      'Android Light',
                      '${apk.versionName} · APK · $size ${t('МБ', 'MB')}',
                      apk.url,
                      t('Скачать APK', 'Download APK'),
                      () => kIsWeb ? apk.download() : open(apk.url),
                    );
                  },
                ),
                card(
                  Icons.language,
                  t('Веб-версия', 'Web app'),
                  t(
                    'Играйте в браузере без установки.',
                    'Play in your browser without installing.',
                  ),
                  site,
                  t('Открыть сайт', 'Open website'),
                  () => open(site),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
