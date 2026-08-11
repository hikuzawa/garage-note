import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/services/shaken_calculator.dart';

void main() {
  group('ShakenCalculator.ruleFor', () {
    test('自家用乗用車は初回3年・以降2年', () {
      final rule = ShakenCalculator.ruleFor(kind: VehicleKind.car)!;
      expect(rule.firstYears, 3);
      expect(rule.subsequentYears, 2);
    });

    test('軽自動車（乗用）は初回3年・以降2年', () {
      final rule = ShakenCalculator.ruleFor(kind: VehicleKind.kei)!;
      expect(rule.firstYears, 3);
      expect(rule.subsequentYears, 2);
    });

    test('軽貨物は初回2年・以降2年', () {
      final rule = ShakenCalculator.ruleFor(
        kind: VehicleKind.kei,
        isCargo: true,
      )!;
      expect(rule.firstYears, 2);
      expect(rule.subsequentYears, 2);
    });

    test('自家用貨物は初回2年・以降1年', () {
      final rule = ShakenCalculator.ruleFor(kind: VehicleKind.truck)!;
      expect(rule.firstYears, 2);
      expect(rule.subsequentYears, 1);
    });

    test('250cc以下のバイクは車検なし', () {
      expect(
        ShakenCalculator.ruleFor(
          kind: VehicleKind.motorcycle,
          displacementCc: 250,
        ),
        isNull,
      );
    });

    test('250cc超のバイクは初回3年・以降2年', () {
      final rule = ShakenCalculator.ruleFor(
        kind: VehicleKind.motorcycle,
        displacementCc: 400,
      )!;
      expect(rule.firstYears, 3);
      expect(rule.subsequentYears, 2);
    });

    test('排気量が未入力のバイクは判定せず手入力に委ねる', () {
      expect(
        ShakenCalculator.ruleFor(kind: VehicleKind.motorcycle),
        isNull,
      );
    });
  });

  group('ShakenCalculator.nextDueDate', () {
    test('新車は初度登録の3年後', () {
      final due = ShakenCalculator.nextDueDate(
        kind: VehicleKind.car,
        firstRegistrationDate: DateTime(2024, 4, 15),
        today: DateTime(2026, 8, 11),
      );

      expect(due, DateTime(2027, 4, 15));
    });

    test('古い車は周期を進めて今日以降の満了日を返す', () {
      // 2015-04-15 登録 → 初回 2018-04-15、以降2年ごと
      // 2018 / 2020 / 2022 / 2024 / 2026-04-15 は過ぎているので 2028-04-15
      final due = ShakenCalculator.nextDueDate(
        kind: VehicleKind.car,
        firstRegistrationDate: DateTime(2015, 4, 15),
        today: DateTime(2026, 8, 11),
      );

      expect(due, DateTime(2028, 4, 15));
    });

    test('うるう年生まれは翌年の2/28になる', () {
      final due = ShakenCalculator.nextDueDate(
        kind: VehicleKind.car,
        firstRegistrationDate: DateTime(2024, 2, 29),
        today: DateTime(2026, 8, 11),
      );

      // 3年後の 2027 はうるう年ではない
      expect(due, DateTime(2027, 2, 28));
    });

    test('初度登録が未入力なら算出しない', () {
      expect(
        ShakenCalculator.nextDueDate(
          kind: VehicleKind.car,
          firstRegistrationDate: null,
          today: DateTime(2026, 8, 11),
        ),
        isNull,
      );
    });

    test('車検のない車両は算出しない', () {
      expect(
        ShakenCalculator.nextDueDate(
          kind: VehicleKind.motorcycle,
          displacementCc: 125,
          firstRegistrationDate: DateTime(2024, 1, 1),
          today: DateTime(2026, 8, 11),
        ),
        isNull,
      );
    });
  });

  group('ShakenCalculator その他', () {
    test('更新後の次回満了日は受検日ではなく前回満了日から起算する', () {
      final next = ShakenCalculator.nextDueDateAfterRenewal(
        previousDueDate: DateTime(2026, 4, 15),
        rule: const ShakenRule(firstYears: 3, subsequentYears: 2),
      );

      expect(next, DateTime(2028, 4, 15));
    });

    test('12ヶ月点検は車検の1年前を初期値にし、過ぎていたら翌年へ', () {
      // 車検 2027-04-15 → 1年前は 2026-04-15 だが今日(2026-08-11)より前
      final date = ShakenCalculator.initialInspectionDate(
        shakenDueDate: DateTime(2027, 4, 15),
        today: DateTime(2026, 8, 11),
      );

      expect(date, DateTime(2027, 4, 15));
    });

    test('自動車税は今年の5/31、過ぎていれば翌年', () {
      expect(
        ShakenCalculator.nextTaxDueDate(DateTime(2026, 3, 1)),
        DateTime(2026, 5, 31),
      );
      expect(
        ShakenCalculator.nextTaxDueDate(DateTime(2026, 8, 11)),
        DateTime(2027, 5, 31),
      );
    });
  });
}
