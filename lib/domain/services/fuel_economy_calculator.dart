import 'dart:math' as math;

/// 燃費計算の入力。
///
/// Drift の生成クラスをそのまま使わないのは、このレイヤを DB にも Flutter にも
/// 依存させないため。マッピングはリポジトリ層で行う。
class FuelSample {
  const FuelSample({
    required this.id,
    required this.filledAt,
    required this.odometerKm,
    required this.volume,
    required this.isFullTank,
    this.missedPrevious = false,
    this.totalCost,
    this.unitPrice,
  });

  final String id;
  final DateTime filledAt;
  final double odometerKm;

  /// 給油量（L）。EV は kWh。
  final double volume;

  final bool isFullTank;

  /// 前回の給油を記録し忘れた。この区間の燃費は算出できない。
  final bool missedPrevious;

  final int? totalCost;
  final double? unitPrice;
}

/// 満タンから満タンまでの1区間。
class FuelSegment {
  const FuelSegment({
    required this.fromRecordId,
    required this.toRecordId,
    required this.startedAt,
    required this.endedAt,
    required this.distanceKm,
    required this.volume,
  });

  final String fromRecordId;
  final String toRecordId;
  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceKm;

  /// 区間内に入れた燃料の合計。**途中の部分給油を含む**。
  final double volume;

  double get kmPerLiter => distanceKm / volume;
}

/// 車両1台分の燃費サマリー。
class FuelEconomySummary {
  const FuelEconomySummary({
    required this.segments,
    required this.segmentByEndRecordId,
    required this.totalDistanceKm,
    required this.totalVolume,
    required this.lifetimeKmPerLiter,
    required this.recentKmPerLiter,
    required this.bestKmPerLiter,
    required this.worstKmPerLiter,
  });

  static const empty = FuelEconomySummary(
    segments: [],
    segmentByEndRecordId: {},
    totalDistanceKm: 0,
    totalVolume: 0,
    lifetimeKmPerLiter: null,
    recentKmPerLiter: null,
    bestKmPerLiter: null,
    worstKmPerLiter: null,
  );

  /// 有効な区間のみ。古い順。
  final List<FuelSegment> segments;

  /// 区間の終端になっている給油記録の id → その区間。
  /// 一覧の各行に区間燃費を出すために使う。
  final Map<String, FuelSegment> segmentByEndRecordId;

  final double totalDistanceKm;
  final double totalVolume;

  /// 生涯平均燃費。区間ごとの燃費の単純平均ではなく **総距離 ÷ 総給油量**。
  final double? lifetimeKmPerLiter;

  /// 直近 [FuelEconomyCalculator.recentSegmentCount] 区間の平均。
  final double? recentKmPerLiter;

  final double? bestKmPerLiter;
  final double? worstKmPerLiter;

  bool get hasData => segments.isNotEmpty;
}

/// 満タン法による燃費計算。
///
/// 満タン給油から次の満タン給油までに走った距離を、
/// **その間に入れた燃料の総量**（途中の部分給油を含む）で割る。
/// 部分給油を分母に含めないと燃費が過大に出る。
///
/// 詳細は `docs/04-計算ロジック.md` §2。
abstract final class FuelEconomyCalculator {
  /// 「直近の平均燃費」に使う区間数。
  static const recentSegmentCount = 5;

  /// [samples] は **オドメーターの昇順** で渡すこと。
  ///
  /// 日時ではなく走行距離で並べるのは、同日に複数回給油したときや
  /// 過去分を後から入力したときに区間の前後関係が崩れないようにするため。
  static FuelEconomySummary calculate(List<FuelSample> samples) {
    if (samples.length < 2) return FuelEconomySummary.empty;

    final segments = <FuelSegment>[];

    FuelSample? previousFull;
    var volumeSincePreviousFull = 0.0;
    var segmentInvalid = false;

    for (final sample in samples) {
      if (previousFull != null) {
        volumeSincePreviousFull += sample.volume;
        // 記録漏れがあると走行距離と給油量の対応が取れない。
        if (sample.missedPrevious) segmentInvalid = true;
      }

      if (!sample.isFullTank) continue;

      if (previousFull != null && !segmentInvalid) {
        final distance = sample.odometerKm - previousFull.odometerKm;
        if (distance > 0 && volumeSincePreviousFull > 0) {
          segments.add(
            FuelSegment(
              fromRecordId: previousFull.id,
              toRecordId: sample.id,
              startedAt: previousFull.filledAt,
              endedAt: sample.filledAt,
              distanceKm: distance,
              volume: volumeSincePreviousFull,
            ),
          );
        }
      }

      previousFull = sample;
      volumeSincePreviousFull = 0;
      segmentInvalid = false;
    }

    if (segments.isEmpty) return FuelEconomySummary.empty;

    final totalDistance = segments.fold(0.0, (sum, s) => sum + s.distanceKm);
    final totalVolume = segments.fold(0.0, (sum, s) => sum + s.volume);

    final recent = segments.length <= recentSegmentCount
        ? segments
        : segments.sublist(segments.length - recentSegmentCount);
    final recentDistance = recent.fold(0.0, (sum, s) => sum + s.distanceKm);
    final recentVolume = recent.fold(0.0, (sum, s) => sum + s.volume);

    final economies = segments.map((s) => s.kmPerLiter);

    return FuelEconomySummary(
      segments: segments,
      segmentByEndRecordId: {for (final s in segments) s.toRecordId: s},
      totalDistanceKm: totalDistance,
      totalVolume: totalVolume,
      lifetimeKmPerLiter: totalVolume > 0 ? totalDistance / totalVolume : null,
      recentKmPerLiter: recentVolume > 0 ? recentDistance / recentVolume : null,
      bestKmPerLiter: economies.reduce(math.max),
      worstKmPerLiter: economies.reduce(math.min),
    );
  }
}
