import '../../core/date_utils.dart';
import '../models/enums.dart';
import 'pace_estimator.dart';

/// 交換時期の判定に必要な、消耗品1件分の情報。
class MaintenancePlan {
  const MaintenancePlan({
    required this.id,
    this.intervalKm,
    this.intervalMonths,
    this.lastReplacedDate,
    this.lastReplacedOdometerKm,
  });

  final String id;

  /// 交換間隔（km）。null なら距離基準なし。
  final double? intervalKm;

  /// 交換間隔（月）。null なら期間基準なし。
  final int? intervalMonths;

  final DateTime? lastReplacedDate;
  final double? lastReplacedOdometerKm;

  bool get hasDistanceBasis =>
      intervalKm != null && intervalKm! > 0 && lastReplacedOdometerKm != null;

  bool get hasTimeBasis =>
      intervalMonths != null && intervalMonths! > 0 && lastReplacedDate != null;

  bool get hasAnyInterval =>
      (intervalKm != null && intervalKm! > 0) ||
      (intervalMonths != null && intervalMonths! > 0);

  bool get hasAnyRecord =>
      lastReplacedDate != null || lastReplacedOdometerKm != null;
}

/// 交換時期の予測結果。
class MaintenanceForecast {
  const MaintenanceForecast({
    required this.planId,
    required this.status,
    this.remainingKm,
    this.remainingDays,
    this.remainingTimeDays,
    this.dueByDate,
    this.etaFromDistance,
    this.effectiveDueDate,
    this.progress,
    this.progressKm,
    this.progressTime,
    this.intervalKm,
    this.intervalMonths,
    this.isRoughEstimate = false,
  });

  final String planId;
  final MaintenanceStatus status;

  /// 予定距離までの残り。マイナスなら超過。
  final double? remainingKm;

  /// [effectiveDueDate] までの残り日数。マイナスなら超過。
  final int? remainingDays;

  /// 期間基準の期日（[dueByDate]）までの残り日数。マイナスなら超過。
  final int? remainingTimeDays;

  /// 期間基準の期日（前回交換日 + 間隔ヶ月）。
  final DateTime? dueByDate;

  /// 距離基準で予定距離に到達する予測日。走行ペースから算出。
  final DateTime? etaFromDistance;

  /// 実際に警告すべき日。[dueByDate] と [etaFromDistance] の早い方。
  final DateTime? effectiveDueDate;

  /// 前回交換からの進捗（0.0〜）。1.0 以上で超過。
  final double? progress;

  /// 距離基準の進捗（0.0〜）。1.0 以上で超過。
  final double? progressKm;

  /// 期間基準の進捗（0.0〜）。1.0 以上で超過。
  final double? progressTime;

  /// 設定されている距離間隔（km）。
  final double? intervalKm;

  /// 設定されている期間間隔（月）。
  final int? intervalMonths;

  /// 走行ペースの推定精度が低く、予測日が参考値であること。
  final bool isRoughEstimate;

  bool get shouldSuggestParts => status.shouldSuggestParts;
}

/// 消耗品の交換時期を予測する。
///
/// 距離基準（◯km ごと）と期間基準（◯ヶ月ごと）の **早く来る方** で判定する。
/// 距離基準は走行ペースを使って日付に変換するため、両方をカレンダー上で比較できる。
///
/// 詳細は `docs/04-計算ロジック.md` §5。
abstract final class MaintenancePredictor {
  /// 「間もなく」と判定する残り日数。
  static const dueSoonDays = 30;

  /// 「間もなく」と判定する残り距離（km）。
  static const dueSoonKm = 1000.0;

  /// 「注意」と判定する進捗。
  static const cautionProgress = 0.8;

  static MaintenanceForecast forecast({
    required MaintenancePlan plan,
    required double currentOdometerKm,
    required PaceEstimate pace,
    required DateTime today,
  }) {
    // 交換間隔が設定されていなければ、記録を残すだけの項目として扱う。
    if (!plan.hasAnyInterval) {
      return MaintenanceForecast(
        planId: plan.id,
        status: MaintenanceStatus.noSchedule,
      );
    }

    // 前回交換の記録がなければ推測しない。ユーザーに登録を促す。
    if (!plan.hasAnyRecord) {
      return MaintenanceForecast(
        planId: plan.id,
        status: MaintenanceStatus.unknown,
      );
    }

    final base = dateOnly(today);

    double? remainingKm;
    double? progressKm;
    DateTime? etaFromDistance;

    if (plan.hasDistanceBasis) {
      final dueKm = plan.lastReplacedOdometerKm! + plan.intervalKm!;
      remainingKm = dueKm - currentOdometerKm;
      progressKm =
          (currentOdometerKm - plan.lastReplacedOdometerKm!) / plan.intervalKm!;
      etaFromDistance = base.add(
        Duration(days: pace.daysToTravel(remainingKm)),
      );
    }

    DateTime? dueByDate;
    double? progressTime;

    if (plan.hasTimeBasis) {
      final last = dateOnly(plan.lastReplacedDate!);
      dueByDate = addMonths(last, plan.intervalMonths!);
      final totalDays = daysBetween(last, dueByDate);
      final elapsedDays = daysBetween(last, base);
      progressTime = totalDays > 0 ? elapsedDays / totalDays : null;
    }

    // 早い方を採用する。
    final effectiveDueDate = _earliest(etaFromDistance, dueByDate);
    final remainingDays = effectiveDueDate == null
        ? null
        : daysBetween(base, effectiveDueDate);

    final remainingTimeDays = dueByDate == null
        ? null
        : daysBetween(base, dueByDate);

    final progress = _maxOf(progressKm, progressTime);

    return MaintenanceForecast(
      planId: plan.id,
      status: _statusOf(
        progress: progress,
        remainingDays: remainingDays,
        remainingKm: remainingKm,
      ),
      remainingKm: remainingKm,
      remainingDays: remainingDays,
      remainingTimeDays: remainingTimeDays,
      dueByDate: dueByDate,
      etaFromDistance: etaFromDistance,
      effectiveDueDate: effectiveDueDate,
      progress: progress,
      progressKm: progressKm,
      progressTime: progressTime,
      intervalKm: plan.intervalKm,
      intervalMonths: plan.intervalMonths,
      // 距離基準を使っているときだけ、ペースの精度が予測日に効く。
      isRoughEstimate: plan.hasDistanceBasis && pace.isRough,
    );
  }

  static MaintenanceStatus _statusOf({
    required double? progress,
    required int? remainingDays,
    required double? remainingKm,
  }) {
    if (progress != null && progress >= 1.0) return MaintenanceStatus.overdue;
    if ((remainingDays != null && remainingDays <= dueSoonDays) ||
        (remainingKm != null && remainingKm <= dueSoonKm)) {
      return MaintenanceStatus.dueSoon;
    }
    if (progress != null && progress >= cautionProgress) {
      return MaintenanceStatus.caution;
    }
    return MaintenanceStatus.ok;
  }

  static DateTime? _earliest(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a.isBefore(b) ? a : b;
  }

  static double? _maxOf(double? a, double? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a > b ? a : b;
  }

  /// 一覧の並び順。緊急度が高い順、同じなら期日が近い順。
  static int compareForecasts(MaintenanceForecast a, MaintenanceForecast b) {
    final byStatus = a.status.index.compareTo(b.status.index);
    if (byStatus != 0) return byStatus;

    final aDue = a.effectiveDueDate;
    final bDue = b.effectiveDueDate;
    if (aDue == null && bDue == null) return 0;
    if (aDue == null) return 1;
    if (bDue == null) return -1;
    return aDue.compareTo(bDue);
  }
}
