import 'package:flutter_test/flutter_test.dart';
import 'package:fitymi/data/word_data.dart';
import 'package:fitymi/models/enums.dart';

void main() {
  test('all categories present in wordData', () {
    for (final cat in Category.values) {
      expect(wordData.containsKey(cat), true, reason: '$cat missing');
    }
  });

  test('each category has at least 100 words', () {
    for (final entry in wordData.entries) {
      expect(entry.value.length, greaterThanOrEqualTo(100),
          reason: '${entry.key} has too few words');
    }
  });

  test('every WordEntry has non-empty word and hint', () {
    for (final entries in wordData.values) {
      for (final e in entries) {
        expect(e.word.isNotEmpty, true);
        expect(e.hint.isNotEmpty, true);
      }
    }
  });
}
