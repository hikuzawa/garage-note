import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/services/cost_aggregator.dart';

CostEntry entry(CostCategory category, DateTime at, int amount) =>
    CostEntry(category: category, at: at, amount: amount);

void main() {
  group('CostAggregator.summarize', () {
    final entries = [
      entry(CostCategory.fuel, DateTime(2026, 6, 5), 6000),
      entry(CostCategory.fuel, DateTime(2026, 7, 3), 5500),
      entry(CostCategory.maintenance, DateTime(2026, 7, 20), 12000),
      entry(CostCategory.tax, DateTime(2026, 5, 25), 39500),
      // 期間外
      entry(CostCategory.fuel, DateTime(2025, 12, 1), 99999),
    ];

    test('期間外の支出は除外する', () {
      final summary = CostAggregator.summarize(
        entries: entries,
        from: DateTime(2026, 5, 1),
        to: DateTime(2026, 7, 31, 23, 59, 59),
      );

      expect(summary.total, 6000 + 5500 + 12000 + 39500);
    });

    test('カテゴリ別は金額の降順', () {
      final summary = CostAggregator.summarize(
        entries: entries,
        from: DateTime(2026, 5, 1),
        to: DateTime(2026, 7, 31, 23, 59, 59),
      );

      expect(summary.byCategory.keys.toList(), [
        CostCategory.tax,
        CostCategory.maintenance,
        CostCategory.fuel,
      ]);
      expect(summary.byCategory[CostCategory.fuel], 11500);
    });

    test('支出のない月も0で埋めてグラフが途切れないようにする', () {
      final summary = CostAggregator.summarize(
        entries: [entry(CostCategory.fuel, DateTime(2026, 5, 5), 5000)],
        from: DateTime(2026, 4, 1),
        to: DateTime(2026, 7, 31, 23, 59, 59),
      );

      expect(summary.byMonth.keys.toList(), [
        DateTime(2026, 4),
        DateTime(2026, 5),
        DateTime(2026, 6),
        DateTime(2026, 7),
      ]);
      expect(summary.byMonth[DateTime(2026, 6)], 0);
    });

    test('走行距離があれば km単価を出す', () {
      final summary = CostAggregator.summarize(
        entries: [entry(CostCategory.fuel, DateTime(2026, 6, 1), 10000)],
        from: DateTime(2026, 6, 1),
        to: DateTime(2026, 6, 30, 23, 59, 59),
        distanceKm: 500,
      );

      expect(summary.costPerKm, 20);
    });

    test('走行距離が不明なら km単価は出さない', () {
      final summary = CostAggregator.summarize(
        entries: [entry(CostCategory.fuel, DateTime(2026, 6, 1), 10000)],
        from: DateTime(2026, 6, 1),
        to: DateTime(2026, 6, 30, 23, 59, 59),
      );

      expect(summary.costPerKm, isNull);
    });

    test('走行距離0で割らない', () {
      final summary = CostAggregator.summarize(
        entries: [entry(CostCategory.fuel, DateTime(2026, 6, 1), 10000)],
        from: DateTime(2026, 6, 1),
        to: DateTime(2026, 6, 30, 23, 59, 59),
        distanceKm: 0,
      );

      expect(summary.costPerKm, isNull);
    });

    test('支出がなければ合計0', () {
      final summary = CostAggregator.summarize(
        entries: [],
        from: DateTime(2026, 6, 1),
        to: DateTime(2026, 6, 30, 23, 59, 59),
      );

      expect(summary.isEmpty, isTrue);
      expect(summary.total, 0);
    });
  });

  group('年間維持費', () {
    test('直近12ヶ月の合計', () {
      final today = DateTime(2026, 8, 11);
      final entries = [
        entry(CostCategory.fuel, DateTime(2026, 1, 1), 10000),
        entry(CostCategory.fuel, DateTime(2025, 9, 1), 20000),
        // 12ヶ月より前
        entry(CostCategory.fuel, DateTime(2025, 7, 1), 50000),
      ];

      expect(CostAggregator.annualTotal(entries, today), 30000);
    });

    test('直近24ヶ月を2で割った値は車検のような隔年支出をならす', () {
      final today = DateTime(2026, 8, 11);
      final entries = [
        entry(CostCategory.fuel, DateTime(2026, 1, 1), 60000),
        entry(CostCategory.shaken, DateTime(2025, 4, 1), 100000),
        entry(CostCategory.fuel, DateTime(2025, 1, 1), 60000),
      ];

      expect(CostAggregator.smoothedAnnualTotal(entries, today), 110000);
    });
  });
}
