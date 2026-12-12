import 'dart:io';
import 'dart:convert';

import 'package:quiz_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const item = {'index': 0, 'question_count': 26, 'level': 3};
  const plan = {
    'quiz_id': 'example',
    'rounds': [item],
  };
  test('Reject inconsistent round identities, extra solution fields and invalid levels', () {
    for (final invalid in [
      {...plan, 'quiz_id': 'other'},
      {
        ...plan,
        'rounds': [item, item],
      },
      for (final field in [
        {'question_count': 0},
        {'level': 5},
        {'answer': 'secret'},
      ])
        {
          ...plan,
          'rounds': [
            {...item, ...field},
          ],
        },
    ]) {
      expect(
        () => QuizRoundInfo.parse(invalid, 'example'),
        throwsFormatException,
      );
    }
  });
  test(
    'Use the actual server plan and fall back when the endpoint is unavailable',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var available = true;
      server.listen((request) async {
        expect(request.uri.path, '/v1/rounds');
        expect(request.uri.queryParameters['quiz_id'], 'example');
        request.response.headers.contentType = ContentType.json;
        request.response.statusCode = available ? 200 : 404;
        request.response.write(jsonEncode(available ? plan : {}));
        await request.response.close();
      });
      final client = QuizApiClient(
        baseUri: Uri.parse('http://127.0.0.1:${server.port}'),
      );
      addTearDown(() => client.dio.close(force: true));
      const pack = CatalogPack('example', 'Quiz', 'Example', 'Quiz', 45);
      final fromServer = (await loadQuizRounds(client, pack)).single;
      expect(fromServer.level, 3);
      expect(fromServer.questionCount, 26);
      available = false;
      expect((await loadQuizRounds(client, pack)).map((e) => e.questionCount), [
        20,
        25,
      ]);
    },
  );
}
