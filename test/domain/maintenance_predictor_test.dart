import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/services/maintenance_predictor.dart';
import 'package:garage_note/domain/services/pace_estimator.dart';

final _today = DateTime(2026, 8, 11);

/// 20km/日 ＝ 約600km/月。
const _pace = PaceEstimate(kmPerDay: 20, source: PaceSource.recentReadings);

MaintenanceForecast forecast(
  MaintenancePlan plan, {
  required double currentOdometerKm,
  PaceEstimate pace = _pace,
}) => MaintenancePredictor.forecast(
  plan: plan,
  currentOdometerKm: currentOdometerKm,
  pace: pace,
  today: _today,
);

void main() {
  group('MaintenancePredictor', () {
    test('交換間隔が未設定なら期限なし', () {
      final result = forecast(
        const MaintenancePlan(id: 'x'),
        currentOdometerKm: 50000,
      );

      expect(result.status, MaintenanceStatus.noSchedule);
      expect(result.effectiveDueDate, isNull);
    });

    test('前回交換の記録がなければ推測せず未記録にする', () {
      final result = forecast(
        const MaintenancePlan(id: 'x', intervalKm: 5000, intervalMonths: 6),
        currentOdometerKm: 50000,
      );

      expect(result.status, MaintenanceStatus.unknown);
      expect(result.remainingKm, isNull);
    });

    test('距離基準：残り距離とペースから到達予測日を出す', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 5000,
          lastReplacedOdometerKm: 42300,
          lastReplacedDate: DateTime(2026, 4, 2),
        ),
        currentOdometerKm: 45500,
      );

      // 予定 47,300km に対し現在 45,500km → 残り 1,800km
      expect(result.remainingKm, 1800);
      // 20km/日 なので 90日後
      expect(result.etaFromDistance, DateTime(2026, 8, 11 + 90));
      expect(result.progress, closeTo(3200 / 5000, 0.0001));
    });

    test('期間基準：月末をまたぐ加算が繰り上がらない', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalMonths: 1,
          lastReplacedDate: DateTime(2026, 1, 31),
        ),
        currentOdometerKm: 0,
      );

      expect(result.dueByDate, DateTime(2026, 2, 28));
    });

    test('距離と期間の両方があれば早く来る方を採用する', () {
      // 距離基準：残り 4,000km ÷ 20km/日 = 200日後
      // 期間基準：前回から6ヶ月 → 2026-10-02（約52日後）
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 5000,
          intervalMonths: 6,
          lastReplacedOdometerKm: 40000,
          lastReplacedDate: DateTime(2026, 4, 2),
        ),
        currentOdometerKm: 41000,
      );

      expect(result.dueByDate, DateTime(2026, 10, 2));
      expect(result.effectiveDueDate, DateTime(2026, 10, 2));
      expect(result.remainingDays, 52);
    });

    test('進捗が1.0以上なら超過', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 5000,
          lastReplacedOdometerKm: 40000,
          lastReplacedDate: DateTime(2025, 1, 1),
        ),
        currentOdometerKm: 46000,
      );

      expect(result.status, MaintenanceStatus.overdue);
      expect(result.remainingKm, -1000);
    });

    test('残り1,000km以内なら間もなく', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 50000,
          lastReplacedOdometerKm: 0,
          lastReplacedDate: DateTime(2020, 1, 1),
        ),
        currentOdometerKm: 49500,
      );

      expect(result.status, MaintenanceStatus.dueSoon);
    });

    test('残り30日以内なら間もなく', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalMonths: 12,
          lastReplacedDate: DateTime(2025, 9, 1),
        ),
        currentOdometerKm: 0,
      );

      // 期日 2026-09-01、今日 2026-08-11 → 残り21日
      expect(result.remainingDays, 21);
      expect(result.status, MaintenanceStatus.dueSoon);
    });

    test('進捗80%以上なら注意', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 100000,
          lastReplacedOdometerKm: 0,
          lastReplacedDate: DateTime(2020, 1, 1),
        ),
        currentOdometerKm: 85000,
      );

      // 残り15,000km（1,000km超）、進捗85%
      expect(result.status, MaintenanceStatus.caution);
    });

    test('まだ余裕があれば良好', () {
      final result = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 100000,
          lastReplacedOdometerKm: 0,
          lastReplacedDate: DateTime(2026, 1, 1),
        ),
        currentOdometerKm: 20000,
      );

      expect(result.status, MaintenanceStatus.ok);
    });

    test('ペースの推定が粗いときは予測が参考値だと分かる', () {
      const roughPace = PaceEstimate(
        kmPerDay: 21.9,
        source: PaceSource.fallbackDefault,
      );

      final distanceBased = forecast(
        MaintenancePlan(
          id: 'x',
          intervalKm: 5000,
          lastReplacedOdometerKm: 40000,
          lastReplacedDate: DateTime(2026, 1, 1),
        ),
        currentOdometerKm: 41000,
        pace: roughPace,
      );
      expect(distanceBased.isRoughEstimate, isTrue);

      // 期間基準だけならペースの精度は関係ない。
      final timeBased = forecast(
        MaintenancePlan(
          id: 'y',
          intervalMonths: 12,
          lastReplacedDate: DateTime(2026, 1, 1),
        ),
        currentOdometerKm: 41000,
        pace: roughPace,
      );
      expect(timeBased.isRoughEstimate, isFalse);
    });

    test('並び順は緊急度が高い順、同順位なら期日が近い順', () {
      final overdue = forecast(
        MaintenancePlan(
          id: 'overdue',
          intervalKm: 1000,
          lastReplacedOdometerKm: 0,
          lastReplacedDate: DateTime(2025, 1, 1),
        ),
        currentOdometerKm: 5000,
      );
      final soon = forecast(
        MaintenancePlan(
          id: 'soon',
          intervalMonths: 12,
          lastReplacedDate: DateTime(2025, 9, 1),
        ),
        currentOdometerKm: 5000,
      );
      final fine = forecast(
        MaintenancePlan(
          id: 'fine',
          intervalMonths: 60,
          lastReplacedDate: DateTime(2026, 1, 1),
        ),
        currentOdometerKm: 5000,
      );

      final sorted = [fine, soon, overdue]
        ..sort(MaintenancePredictor.compareForecasts);

      expect(sorted.map((f) => f.planId), ['overdue', 'soon', 'fine']);
    });

    test('デュアル進捗バー用の距離・期間フィールドが個別に算出される', () {
      final result = forecast(
        MaintenancePlan(
          id: 'dual',
          intervalKm: 5000,
          intervalMonths: 6,
          lastReplacedOdometerKm: 40000,
          lastReplacedDate: DateTime(2026, 4, 1),
        ),
        currentOdometerKm: 43000,
      );

      expect(result.intervalKm, 5000);
      expect(result.intervalMonths, 6);
      expect(result.progressKm, closeTo(0.6, 0.0001));
      expect(result.progressTime, isNotNull);
      expect(result.progressTime!, greaterThan(0.5));
      expect(result.progressTime!, lessThan(1.0));
      expect(result.remainingTimeDays, greaterThan(0));
    });
  });
}
