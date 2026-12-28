import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/ui_text.dart';

void main() {
  tearDown(() => uiLanguage = 'en');

  test('the three interface catalogues have the same messages', () {
    Set<String> keys(String language) =>
        (jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
                as Map<String, dynamic>)
            .keys
            .where((key) => !key.startsWith('@'))
            .toSet();
    expect(keys('ru'), keys('en'));
    expect(keys('tr'), keys('en'));
  });

  test('Turkish texts are complete and keep every placeholder', () {
    final slots = RegExp(r'\{\d\}');
    for (final MapEntry(:key, :value) in turkishText.entries) {
      expect(value.trim().isEmpty, key.trim().isEmpty, reason: key);
      expect(value, isNot(matches(RegExp('[А-Яа-яЁё]'))), reason: key);
      expect(
        slots.allMatches(value).map((m) => m[0]).toSet(),
        slots.allMatches(key).map((m) => m[0]).toSet(),
        reason: key,
      );
    }
  });

  test('Turkish is used only when it is selected', () {
    expect('All countries'.tr, 'All countries');
    uiLanguage = 'tr';
    expect('All countries'.tr, 'Tüm ülkeler');
    expect('Germany'.tr, 'Almanya');
    expect('A text without a translation'.tr, 'A text without a translation');
  });

  test('screen helpers never return the English text untranslated', () {
    // String _t(String en, String ru) => ru-check ? ru : en;  forgets Turkish.
    final helper = RegExp(
      r'String (?:_t|_text|_tr|tr)\([^)]*\)\s*(?:=>|\{\s*return)[^;]*:\s*en\s*;',
    );
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      expect(
        helper.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: file.path,
      );
    }
  });

  test('composed Turkish text keeps its values', () {
    uiLanguage = 'tr';
    expect('Round 3'.tr, 'Tur 3');
    expect('Question 2 of 10 · Score 1'.tr, 'Soru 2 / 10 · Puan 1');
    expect(
      uiText('Practice complete: {0} correct of {1}.', [7, 10]),
      'Alıştırma tamamlandı: 10 sorudan 7 doğru.',
    );
  });

  test('names are translated only as a whole', () {
    expect('Republic of Korea'.trName, 'Republic of Korea');
    uiLanguage = 'tr';
    expect('Republic of Korea'.trName, 'Güney Kore');
    expect('Round 3'.trName, 'Round 3');
  });

  test('every country in the catalogue has a Turkish name', () {
    final catalog = jsonDecode(
      File('assets/quizipedia/catalog.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final row in catalog['countries'] as List) {
      expect(turkishText, contains(row['name_en']));
    }
  });

  test('every interface language can be chosen by its own name', () {
    expect(AppLocalizations.supportedLocales.map(languageName).toSet(), {
      'Русский',
      'English',
      'Türkçe',
    });
  });

  testWidgets('Material controls support Turkish', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) =>
              Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ),
    );
    expect(find.text('İptal'), findsOneWidget);
  });
}
