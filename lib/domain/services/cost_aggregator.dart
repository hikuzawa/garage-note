import '../../core/date_utils.dart';
import '../models/enums.dart';

/// 集計対象の支出1件。
///
/// 給油記録・整備記録・その他費用という別々のテーブルから来るものを、
/// 集計のためにこの形に揃える。
class CostEntry {
  const CostEntry({
    required this.category,
    required this.at,
    required this.amount,
  });

  final CostCategory category;
  final DateTime at;

  /// 金額（円）。
  final int amount;
}

/// 期間を指定した集計結果。
class CostSummary {
  const CostSummary({
    required this.from,
    required this.to,
    required this.total,
    required this.byCategory,
    required this.byMonth,
    required this.distanceKm,
    required this.costPerKm,
  });

  final DateTime from;
  final DateTime to;

  final int total;

  /// カテゴリ別合計。金額の降順。0円のカテゴリは含まない。
  final Map<CostCategory, int> byCategory;

  /// 月別合計。キーはその月の1日。支出のない月も 0 で埋める。
  final Map<DateTime, int> byMonth;

  /// 期間内の走行距離。算出できなければ null。
  final double? distanceKm;

  /// 走行1kmあたりのコスト。走行距離が不明なら null。
  final double? costPerKm;

  bool get isEmpty => total == 0;
}

/// 維持費の集計。詳細は `docs/04-計算ロジック.md` §6。
abstract final class CostAggregator {
  static CostSummary summarize({
    required List<CostEntry> entries,
    required DateTime from,
    required DateTime to,
    double? distanceKm,
  }) {
    final inRange = entries
        .where((e) => !e.at.isBefore(from) && !e.at.isAfter(to))
        .toList();

    var total = 0;
    final byCategory = <CostCategory, int>{};
    final byMonth = <DateTime, int>{};

    for (final entry in inRange) {
      total += entry.amount;
      byCategory.update(
        entry.category,
        (v) => v + entry.amount,
        ifAbsent: () => entry.amount,
      );
      final month = startOfMonth(entry.at);
      byMonth.update(
        month,
        (v) => v + entry.amount,
        ifAbsent: () => entry.amount,
      );
    }

    // グラフが途切れないよう、支出のない月も 0 で埋める。
    var cursor = startOfMonth(from);
    final lastMonth = startOfMonth(to);
    var guard = 0;
    while (!cursor.isAfter(lastMonth) && guard++ < 600) {
      byMonth.putIfAbsent(cursor, () => 0);
      cursor = addMonths(cursor, 1);
    }

    final sortedCategories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedMonths = byMonth.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    // 走行距離が 0 のときに割ると無限大になるので、明示的に弾く。
    final canComputePerKm = distanceKm != null && distanceKm > 0;

    return CostSummary(
      from: from,
      to: to,
      total: total,
      byCategory: Map.fromEntries(sortedCategories),
      byMonth: Map.fromEntries(sortedMonths),
      distanceKm: distanceKm,
      costPerKm: canComputePerKm ? total / distanceKm : null,
    );
  }

  /// 直近12ヶ月の合計。年間維持費の目安。
  static int annualTotal(List<CostEntry> entries, DateTime today) {
    final from = addMonths(dateOnly(today), -12);
    return entries
        .where((e) => !e.at.isBefore(from) && !e.at.isAfter(today))
        .fold(0, (sum, e) => sum + e.amount);
  }

  /// 直近24ヶ月の合計を2で割った値。
  ///
  /// 車検のように2年に1度の大きな支出があるため、
  /// 直近12ヶ月だけだと年によって大きくぶれる。
  static int? smoothedAnnualTotal(List<CostEntry> entries, DateTime today) {
    if (entries.isEmpty) return null;
    final from = addMonths(dateOnly(today), -24);
    final total = entries
        .where((e) => !e.at.isBefore(from) && !e.at.isAfter(today))
        .fold(0, (sum, e) => sum + e.amount);
    return (total / 2).round();
  }
}
