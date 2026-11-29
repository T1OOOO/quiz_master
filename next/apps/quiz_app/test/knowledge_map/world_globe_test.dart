import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/world_globe.dart';

void main() {
  testWidgets('world globe loads and opens city details in both orientations', (
    tester,
  ) async {
    var loads = 0;
    var citiesEnabled = false;
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        home: WorldGlobe(
          features: const [],
          names: const {'US': 'United States'},
          russian: false,
          showGeographyLines: true,
          onCitiesChanged: (value) => citiesEnabled = value,
          loadMajorCities: () async {
            loads++;
            return [
              {
                'properties': {
                  'name_en': 'Example city',
                  'country_id': 'US',
                  'population_approx': 1230000,
                  'rank': 0,
                },
                'geometry': {
                  'coordinates': [15, 30],
                },
              },
            ];
          },
        ),
      ),
    );
    expect(loads, 0);
    await tester.tap(find.byTooltip('Map layers'));
    await tester.pump();
    await tester.tap(find.text('Major cities'));
    await tester.pump();
    expect(loads, 1);
    expect(citiesEnabled, isTrue);
    await tester.tap(find.byTooltip('Close layers'));
    await tester.pump();
    await tester.tap(find.byTooltip('Example city'));
    await tester.pump();
    expect(find.text('Example city'), findsOneWidget);
    expect(find.textContaining('United States'), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(844, 390));
    await tester.pump();
    expect(find.textContaining('United States'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
