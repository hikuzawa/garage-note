import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/services/pace_estimator.dart';

final _now = DateTime(2026, 8, 11);

OdometerPoint point(int daysAgo, double odo) =>
    OdometerPoint(recordedAt: _now.subtract(Duration(days: daysAgo)), odometerKm: odo);

void main() {
  group('PaceEstimator', () {
    test('記録がなければ既定値を使う', () {
      final estimate = PaceEstimator.estimate(readings: [], now: _now);

      expect(estimate.source, PaceSource.fallbackDefault);
      expect(estimate.kmPerYear, closeTo(8000, 1));
      expect(estimate.isRough, isTrue);
    });

    test('直近180日の記録から算出する', () {
      // 100日で 2,000km → 20km/日
      final estimate = PaceEstimator.estimate(
        readings: [point(100, 10000), point(0, 12000)],
        now: _now,
      );

      expect(estimate.source, PaceSource.recentReadings);
      expect(estimate.kmPerDay, 20);
      expect(estimate.isRough, isFalse);
    });

    test('期間が14日未満の記録は使わず、次の手段に落ちる', () {
      // 直近の記録は10日分しかない → 全期間へフォールバック。
      final estimate = PaceEstimator.estimate(
        readings: [point(400, 5000), point(10, 11900), point(0, 12000)],
        now: _now,
      );

      expect(estimate.source, PaceSource.allReadings);
      // 400日で 7,000km → 17.5km/日
      expect(estimate.kmPerDay, closeTo(17.5, 0.01));
    });

    test('記録が足りなければ購入時からの平均を使う', () {
      final estimate = PaceEstimator.estimate(
        readings: [point(3, 12000)],
        now: _now,
        purchaseDate: _now.subtract(const Duration(days: 365)),
        purchaseOdometerKm: 2000,
        currentOdometerKm: 12000,
      );

      expect(estimate.source, PaceSource.sincePurchase);
      // 365日で 10,000km
      expect(estimate.kmPerDay, closeTo(10000 / 365, 0.01));
    });

    test('走行距離が増えていなければ推定に使わない', () {
      final estimate = PaceEstimator.estimate(
        readings: [point(100, 12000), point(0, 12000)],
        now: _now,
      );

      expect(estimate.source, PaceSource.fallbackDefault);
    });

    test('極端に小さいペースは下限にクランプされる', () {
      // 1年で 10km しか走っていない
      final estimate = PaceEstimator.estimate(
        readings: [point(365, 12000), point(0, 12010)],
        now: _now,
      );

      expect(estimate.kmPerDay, PaceEstimator.minKmPerDay);
    });

    test('極端に大きいペースは上限にクランプされる', () {
      // 15日で 100万km（入力ミス）
      final estimate = PaceEstimator.estimate(
        readings: [point(15, 0), point(0, 1000000)],
        now: _now,
      );

      expect(estimate.kmPerDay, PaceEstimator.maxKmPerDay);
    });

    test('daysToTravel は切り上げる', () {
      const estimate = PaceEstimate(
        kmPerDay: 20,
        source: PaceSource.recentReadings,
      );

      expect(estimate.daysToTravel(100), 5);
      expect(estimate.daysToTravel(101), 6);
    });
  });
}
