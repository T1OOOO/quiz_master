import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/anatomy_hierarchy.dart';
import 'package:quiz_app/organ_atlas_models.dart';

OrganStructure _structure(String id, String en, String ru) => OrganStructure(
  id: id,
  nameEn: en,
  nameRu: ru,
  systemIds: const ['musculoskeletal'],
  kind: 'bone',
  region: 'distributed',
  positionEn: '',
  positionRu: '',
  functionEn: '',
  functionRu: '',
  secretionsEn: const [],
  secretionsRu: const [],
  facts: const [],
  noteEn: '',
  noteRu: '',
  sourceIds: const [],
);

void main() {
  test('groups both sides of one bone under its common anatomical name', () {
    final groups = anatomyCatalogueGroups([
      _structure('bone-left-humerus', 'Left humerus', 'Левая плечевая кость'),
      _structure(
        'bone-right-humerus',
        'Right humerus',
        'Правая плечевая кость',
      ),
    ]);

    expect(groups, hasLength(1));
    expect(groups.single.nameEn, 'Humerus');
    expect(groups.single.nameRu, 'Плечевая кость');
    expect(
      groups.single.items.map((item) => anatomySideLabel(item, russian: true)),
      orderedEquals(['Слева', 'Справа']),
    );
  });

  test('groups vertebrae by anatomical section and keeps unpaired records', () {
    final groups = anatomyCatalogueGroups([
      _structure('bone-cervical-1', 'C1', 'I шейный позвонок'),
      _structure('bone-cervical-2', 'C2', 'II шейный позвонок'),
      _structure('bone-sacrum', 'Sacrum', 'Крестец'),
    ]);

    final cervical = groups.singleWhere(
      (group) => group.id == 'vertebrae-cervical',
    );
    expect(
      cervical.items.map((item) => item.id),
      orderedEquals(['bone-cervical-1', 'bone-cervical-2']),
    );
    expect(
      groups.singleWhere((group) => group.id == 'bone-sacrum').items,
      hasLength(1),
    );
  });

  test(
    'groups non-bone 3D structures by left and right without changing ids',
    () {
      final groups = anatomyCatalogueGroups([
        _structure(
          'cartilage-left-auricular',
          'Left auricular cartilage',
          'Левый ушной хрящ',
        ),
        _structure(
          'cartilage-right-auricular',
          'Right auricular cartilage',
          'Правый ушной хрящ',
        ),
      ]);

      expect(groups, hasLength(1));
      expect(groups.single.nameEn, 'Auricular cartilage');
      expect(
        groups.single.items.map((item) => item.id),
        orderedEquals([
          'cartilage-left-auricular',
          'cartilage-right-auricular',
        ]),
      );
    },
  );
}
