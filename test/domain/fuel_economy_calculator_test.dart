import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/services/fuel_economy_calculator.dart';

FuelSample sample({
  required String id,
  required double odo,
  required double volume,
  bool full = true,
  bool missed = false,
  int day = 1,
}) => FuelSample(
  id: id,
  filledAt: DateTime(2026, 1, day),
  odometerKm: odo,
  volume: volume,
  isFullTank: full,
  missedPrevious: missed,
);

void main() {
  group('FuelEconomyCalculator', () {
    test('記録が1件以下なら区間なし', () {
      expect(FuelEconomyCalculator.calculate([]).hasData, isFalse);
      expect(
        FuelEconomyCalculator.calculate([
          sample(id: 'a', odo: 1000, volume: 30),
        ]).hasData,
        isFalse,
      );
    });

    test('満タン→満タンの区間燃費', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30, day: 1),
        sample(id: 'b', odo: 10450, volume: 30, day: 10),
      ]);

      expect(summary.segments, hasLength(1));
      expect(summary.segments.single.distanceKm, 450);
      expect(summary.segments.single.volume, 30);
      expect(summary.segments.single.kmPerLiter, 15);
      expect(summary.lifetimeKmPerLiter, 15);
    });

    test('最初の給油は区間の始点にしかならない', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30),
        sample(id: 'b', odo: 10450, volume: 30, day: 10),
      ]);

      expect(summary.segmentByEndRecordId.containsKey('a'), isFalse);
      expect(summary.segmentByEndRecordId.containsKey('b'), isTrue);
    });

    test('途中の部分給油は分母に含める', () {
      // 満タン(a) → 部分給油10L(b) → 満タン20L(c)
      // 走った距離 450km に対して、入れた燃料は 10 + 20 = 30L。
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30, day: 1),
        sample(id: 'b', odo: 10200, volume: 10, full: false, day: 5),
        sample(id: 'c', odo: 10450, volume: 20, day: 10),
      ]);

      expect(summary.segments, hasLength(1));
      expect(summary.segments.single.volume, 30);
      expect(summary.segments.single.kmPerLiter, 15);
    });

    test('部分給油を分母から落とすと燃費が過大になる（回帰テスト）', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30, day: 1),
        sample(id: 'b', odo: 10200, volume: 10, full: false, day: 5),
        sample(id: 'c', odo: 10450, volume: 20, day: 10),
      ]);

      // 最後の20Lだけで割ると 22.5km/L になってしまう。
      expect(summary.segments.single.kmPerLiter, isNot(22.5));
    });

    test('記録漏れフラグのある区間は無効', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30, day: 1),
        sample(id: 'b', odo: 10900, volume: 30, missed: true, day: 20),
        sample(id: 'c', odo: 11350, volume: 30, day: 30),
      ]);

      // a→b は無効。b→c だけが有効。
      expect(summary.segments, hasLength(1));
      expect(summary.segments.single.fromRecordId, 'b');
      expect(summary.segments.single.kmPerLiter, 15);
    });

    test('走行距離が進んでいない区間は無効', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 10000, volume: 30, day: 1),
        sample(id: 'b', odo: 10000, volume: 5, day: 1),
      ]);

      expect(summary.hasData, isFalse);
    });

    test('生涯燃費は区間燃費の単純平均ではなく総距離÷総給油量', () {
      // 区間1: 100km / 10L = 10km/L
      // 区間2: 900km / 30L = 30km/L
      // 単純平均なら 20km/L だが、正しくは 1000/40 = 25km/L。
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 0, volume: 40, day: 1),
        sample(id: 'b', odo: 100, volume: 10, day: 2),
        sample(id: 'c', odo: 1000, volume: 30, day: 3),
      ]);

      expect(summary.lifetimeKmPerLiter, 25);
      expect(summary.lifetimeKmPerLiter, isNot(20));
    });

    test('ベスト・ワーストを取る', () {
      final summary = FuelEconomyCalculator.calculate([
        sample(id: 'a', odo: 0, volume: 40, day: 1),
        sample(id: 'b', odo: 100, volume: 10, day: 2),
        sample(id: 'c', odo: 1000, volume: 30, day: 3),
      ]);

      expect(summary.bestKmPerLiter, 30);
      expect(summary.worstKmPerLiter, 10);
    });

    test('直近平均は末尾5区間のみを使う', () {
      final samples = <FuelSample>[
        sample(id: 's0', odo: 0, volume: 10, day: 1),
      ];
      // 最初の1区間だけ極端に悪い燃費（100km / 20L = 5km/L）にする。
      samples.add(sample(id: 's1', odo: 100, volume: 20, day: 2));
      // 以降は 300km / 20L = 15km/L を6区間。
      for (var i = 2; i <= 7; i++) {
        samples.add(
          sample(id: 's$i', odo: 100 + 300.0 * (i - 1), volume: 20, day: i + 1),
        );
      }

      final summary = FuelEconomyCalculator.calculate(samples);

      expect(summary.segments, hasLength(7));
      expect(summary.recentKmPerLiter, 15);
      // 生涯燃費は最初の悪い区間に引きずられて 15 未満になる。
      expect(summary.lifetimeKmPerLiter, lessThan(15));
    });
  });
}
