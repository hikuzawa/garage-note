import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/core/date_utils.dart';

void main() {
  group('addMonths', () {
    test('月末は繰り上がらない', () {
      expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(addMonths(DateTime(2026, 3, 31), 1), DateTime(2026, 4, 30));
      expect(addMonths(DateTime(2026, 5, 31), 1), DateTime(2026, 6, 30));
    });

    test('うるう年の2月は29日まで', () {
      expect(addMonths(DateTime(2024, 1, 31), 1), DateTime(2024, 2, 29));
    });

    test('年をまたぐ', () {
      expect(addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
      expect(addMonths(DateTime(2026, 12, 1), 12), DateTime(2027, 12, 1));
    });

    test('負の月数で過去に戻る（年をまたぐ場合も正しい）', () {
      expect(addMonths(DateTime(2026, 1, 15), -1), DateTime(2025, 12, 15));
      expect(addMonths(DateTime(2026, 3, 15), -6), DateTime(2025, 9, 15));
      expect(addMonths(DateTime(2026, 1, 15), -13), DateTime(2024, 12, 15));
    });

    test('日にちが月末を超えない月なら維持される', () {
      expect(addMonths(DateTime(2026, 1, 15), 1), DateTime(2026, 2, 15));
    });
  });

  group('addYears', () {
    test('2/29 は非うるう年で 2/28 になる', () {
      expect(addYears(DateTime(2024, 2, 29), 1), DateTime(2025, 2, 28));
      expect(addYears(DateTime(2024, 2, 29), 4), DateTime(2028, 2, 29));
    });
  });

  group('daysBetween', () {
    test('時刻は無視する', () {
      expect(
        daysBetween(DateTime(2026, 8, 11, 23, 59), DateTime(2026, 8, 12, 0, 1)),
        1,
      );
    });

    test('過去向きは負の値', () {
      expect(daysBetween(DateTime(2026, 8, 12), DateTime(2026, 8, 11)), -1);
    });

    test('同日は0', () {
      expect(daysBetween(DateTime(2026, 8, 11, 9), DateTime(2026, 8, 11, 18)), 0);
    });
  });

  group('月・年の境界', () {
    test('startOfMonth / endOfMonth', () {
      expect(startOfMonth(DateTime(2026, 2, 15)), DateTime(2026, 2, 1));
      expect(endOfMonth(DateTime(2026, 2, 15)), DateTime(2026, 2, 28, 23, 59, 59));
      expect(endOfMonth(DateTime(2024, 2, 15)), DateTime(2024, 2, 29, 23, 59, 59));
      expect(endOfMonth(DateTime(2026, 12, 5)), DateTime(2026, 12, 31, 23, 59, 59));
    });

    test('startOfYear', () {
      expect(startOfYear(DateTime(2026, 8, 11)), DateTime(2026, 1, 1));
    });
  });
}
