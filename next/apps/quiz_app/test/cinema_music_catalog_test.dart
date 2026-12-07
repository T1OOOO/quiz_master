import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Object? _asset(String filename) =>
    jsonDecode(File('assets/quizipedia/$filename').readAsStringSync());

void main() {
  test(
    'the cinema and music collection has at least 1000 original entries',
    () {
      final screen = _asset('screen_catalog.json') as Map<String, dynamic>;
      final films = (screen['films'] as List).cast<Map<String, dynamic>>();
      final actors = screen['actors'] as List;
      final bands = _asset('music_bands.json') as List;
      final tracks = (_asset('music_popular.json') as Map)['entries'] as List;

      expect(
        films.length + actors.length + bands.length + tracks.length,
        greaterThanOrEqualTo(1000),
      );
      expect(films.length, greaterThanOrEqualTo(530));
      expect(actors.length, greaterThanOrEqualTo(55));
      expect(bands.length, greaterThanOrEqualTo(75));
      expect(tracks.length, greaterThanOrEqualTo(320));
      final filmIds = <String>{};
      final filmImages = <String>{};
      final attributions = screen['image_attributions'] as Map<String, dynamic>;
      final actorPortraits = <String>{};
      for (final actor in actors.cast<Map<String, dynamic>>()) {
        final image = actor['image'] as String;
        expect(actorPortraits.add(image), isTrue);
        expect(File(image).existsSync(), isTrue);
        expect(image, isNot(contains('cinema_posters/')));
        expect(attributions, contains(image.split('/').last));
      }
      for (final film in films) {
        expect(filmIds.add(film['id'] as String), isTrue);
        expect(film['image_kind'], anyOf('poster', 'frame'));
        expect(film['year'], matches(r'^\d{4}$'));
        final image = film['image'] as String;
        expect(filmImages.add(image), isTrue);
        expect(image, startsWith('assets/quizipedia/cinema_posters/'));
        expect(File(image).existsSync(), isTrue);
        final attribution = attributions[image.split('/').last] as Map;
        expect(
          attribution['image_source'],
          startsWith('https://commons.wikimedia.org/'),
        );
        expect(attribution['image_license_url'], startsWith('https://'));
        expect(attribution['image_credit'], isNotEmpty);
        expect(attribution['image_changed'], isTrue);
        expect(
          attribution['image_license'],
          matches(RegExp(r'^(Public domain|CC0|CC BY(-SA)? \d)')),
        );
      }
    },
  );
}
