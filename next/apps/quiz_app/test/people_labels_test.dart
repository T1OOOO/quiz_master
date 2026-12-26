import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/fact_practice_models.dart';

void main() {
  test('a title that carries its author is recognised', () {
    expect(namedAfter('Архимед', 'Закон Архимеда'), isTrue);
    expect(namedAfter('Нильс Бор', 'Модель атома Бора'), isTrue);
    expect(namedAfter('Alessandro Volta', 'Voltaic pile'), isTrue);
    expect(namedAfter('Мария Кюри', 'Радий'), isFalse);
    expect(namedAfter('Клод Моне', '«Кувшинки»'), isFalse);
  });

  test('birth dates read naturally in English', () {
    expect(bornInEnglish('около 287 до н. э.'), 'c. 287 BCE');
    expect(bornInEnglish('около VIII века до н. э.'), 'c. 8th century BCE');
    expect(bornInEnglish('IV–V века'), '4th–5th century');
    expect(bornInEnglish('XV век'), '15th century');
    expect(bornInEnglish('1867'), '1867');
  });
}
