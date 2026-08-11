import '../../core/date_utils.dart';
import '../models/enums.dart';

/// オドメーター記録1点。
class OdometerPoint {
  const OdometerPoint({required this.recordedAt, required this.odometerKm});

  final DateTime recordedAt;
  final double odometerKm;
}

/// 走行ペースの推定結果。
class PaceEstimate {
  const PaceEstimate({required this.kmPerDay, required this.source});

  final double kmPerDay;
  final PaceSource source;

  double get kmPerMonth => kmPerDay * 30.4375;
  double get kmPerYear => kmPerDay * 365.25;

  /// 予測日を「参考値」として弱く表示すべきか。
  bool get isRough => source.isRough;

  /// [distanceKm] を走るのにかかる日数。
  int daysToTravel(double distanceKm) => (distanceKm / kmPerDay).ceil();
}

/// 走行ペース（km/日）の推定。
///
/// 消耗品の「あと◯km」をカレンダー上の日付に変換するために使う。
/// 本アプリの予測機能の心臓部。詳細は `docs/04-計算ロジック.md` §3。
abstract final class PaceEstimator {
  /// 記録がまったく足りないときの既定値（8,000 km/年）。
  static const defaultKmPerYear = 8000.0;

  /// 0除算と非現実的な予測日を防ぐための下限。
  static const minKmPerDay = 0.5;

  /// 入力ミスによる極端な値を弾くための上限。
  static const maxKmPerDay = 1000.0;

  /// これ未満の期間しかない記録からは推定しない。
  static const minSpanDays = 14;

  /// 既定の集計期間。季節変動をならしつつ、生活の変化には追随できる長さ。
  static const defaultWindowDays = 180;

  static PaceEstimate estimate({
    required List<OdometerPoint> readings,
    required DateTime now,
    int windowDays = defaultWindowDays,
    DateTime? purchaseDate,
    double? purchaseOdometerKm,
    double? currentOdometerKm,
  }) {
    // 1. 直近 windowDays 日の記録
    final windowStart = now.subtract(Duration(days: windowDays));
    final recent = readings
        .where((r) => !r.recordedAt.isBefore(windowStart))
        .toList();
    final fromRecent = _paceOf(recent);
    if (fromRecent != null) {
      return PaceEstimate(
        kmPerDay: _clamp(fromRecent),
        source: PaceSource.recentReadings,
      );
    }

    // 2. 全期間の記録
    final fromAll = _paceOf(readings);
    if (fromAll != null) {
      return PaceEstimate(
        kmPerDay: _clamp(fromAll),
        source: PaceSource.allReadings,
      );
    }

    // 3. 購入時からの平均
    if (purchaseDate != null &&
        purchaseOdometerKm != null &&
        currentOdometerKm != null) {
      final days = daysBetween(purchaseDate, now);
      final distance = currentOdometerKm - purchaseOdometerKm;
      if (days >= minSpanDays && distance > 0) {
        return PaceEstimate(
          kmPerDay: _clamp(distance / days),
          source: PaceSource.sincePurchase,
        );
      }
    }

    // 4. 既定値
    return const PaceEstimate(
      kmPerDay: defaultKmPerYear / 365.25,
      source: PaceSource.fallbackDefault,
    );
  }

  /// 記録の集合から km/日 を出す。条件を満たさなければ null。
  static double? _paceOf(List<OdometerPoint> points) {
    if (points.length < 2) return null;

    var earliest = points.first;
    var latest = points.first;
    var minOdo = points.first.odometerKm;
    var maxOdo = points.first.odometerKm;

    for (final point in points) {
      if (point.recordedAt.isBefore(earliest.recordedAt)) earliest = point;
      if (point.recordedAt.isAfter(latest.recordedAt)) latest = point;
      if (point.odometerKm < minOdo) minOdo = point.odometerKm;
      if (point.odometerKm > maxOdo) maxOdo = point.odometerKm;
    }

    final days = daysBetween(earliest.recordedAt, latest.recordedAt);
    if (days < minSpanDays) return null;

    final distance = maxOdo - minOdo;
    if (distance <= 0) return null;

    return distance / days;
  }

  static double _clamp(double kmPerDay) =>
      kmPerDay.clamp(minKmPerDay, maxKmPerDay);
}
