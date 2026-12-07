import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the popular music library covers every decade with at least 35 distinct hits and multiple genres', () {
    final data = jsonDecode(
      File('assets/quizipedia/music_popular.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final tracks = (data['entries'] as List).cast<Map<String, dynamic>>();
    final byDecade = <int, int>{};
    final ids = <String>{};
    final genres = <String>{};
    final videos = <String>{};
    final recordings = <(String, String)>{};
    for (final track in tracks) {
      final year = track['year'] as int;
      genres.add(track['genre'] as String);
      final decade = year ~/ 10 * 10;
      byDecade.update(decade, (count) => count + 1, ifAbsent: () => 1);
      final video = Uri.parse(track['url'] as String);
      expect(video.origin, 'https://www.youtube.com');
      expect(video.path, '/watch');
      expect(video.queryParameters['v'], matches(r'^[a-zA-Z0-9_-]{11}$'));
      expect(videos.add(video.queryParameters['v']!), isTrue);
      expect(ids.add(track['id'] as String), isTrue);
      expect(
        recordings.add((track['artist'] as String, track['title'] as String)),
        isTrue,
      );
    }
    expect(
      byDecade.keys,
      unorderedEquals([1960, 1970, 1980, 1990, 2000, 2010, 2020]),
    );
    expect(byDecade.values, everyElement(greaterThanOrEqualTo(35)));
    expect(tracks.length, greaterThanOrEqualTo(320));
    expect(
      genres,
      unorderedEquals([
        'rock',
        'pop',
        'soul',
        'hiphop',
        'electronic',
        'world',
        'country',
      ]),
    );
    expect(
      tracks.where((track) => (track['year'] as int) >= 2025).length,
      greaterThanOrEqualTo(3),
    );
  });
}
