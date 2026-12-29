import 'package:intl/intl.dart';

import '../domain/models/enums.dart';
import 'date_utils.dart';

/// 表示用の整形。日本語 (`ja`) と英語 (`en`) の両ロケールに対応する。
///
/// アプリ全体で同じ書式にするため、ウィジェット側で `toStringAsFixed` を
/// 直接書かず必ずここを通す。
abstract final class Fmt {
  static final _dateJa = DateFormat('yyyy/MM/dd');
  static final _dateEn = DateFormat('MMM d, yyyy');
  static final _dateShort = DateFormat('M/d');
  static final _dateWithWeekdayJa = DateFormat('yyyy/MM/dd(E)', 'ja');
  static final _dateWithWeekdayEn = DateFormat('EEE, MMM d, yyyy');
  static final _yearMonthJa = DateFormat('yyyy年M月');
  static final _yearMonthEn = DateFormat('MMM yyyy');
  static final _monthShortJa = DateFormat('M月');
  static final _monthShortEn = DateFormat('MMM');
  static final _dateTimeJa = DateFormat('yyyy/MM/dd HH:mm');
  static final _dateTimeEn = DateFormat('MMM d, yyyy HH:mm');
  static final _number = NumberFormat('#,##0');
  static final _decimal1 = NumberFormat('#,##0.0');
  static final _decimal2 = NumberFormat('#,##0.00');

  static String _unitLabel(DistanceUnit unit, {bool isEn = false}) =>
      unit == DistanceUnit.mile && isEn ? 'mi' : unit.label;

  static String date(DateTime? value, {bool isEn = false}) => value == null
      ? '—'
      : (isEn ? _dateEn : _dateJa).format(value);

  static String dateShort(DateTime value, {bool isEn = false}) =>
      _dateShort.format(value);

  static String dateWithWeekday(DateTime value, {bool isEn = false}) =>
      (isEn ? _dateWithWeekdayEn : _dateWithWeekdayJa).format(value);

  static String dateTime(DateTime value, {bool isEn = false}) =>
      (isEn ? _dateTimeEn : _dateTimeJa).format(value);

  static String yearMonth(DateTime value, {bool isEn = false}) =>
      (isEn ? _yearMonthEn : _yearMonthJa).format(value);

  static String monthShort(DateTime value, {bool isEn = false}) =>
      (isEn ? _monthShortEn : _monthShortJa).format(value);

  static String yearLabel(int year, {bool isEn = false}) =>
      isEn ? '$year' : '$year年';

  /// 金額。日本語は `¥`、英語は `$` で整形する（DBの数値自体は変更しない）。
  static String yen(num? value, {bool isEn = false}) {
    if (value == null) return '—';
    final sym = isEn ? '\$' : '¥';
    return '$sym${_number.format(value)}';
  }

  static String yenCompact(num? value, {bool isEn = false}) {
    if (value == null) return '—';
    if (isEn) {
      if (value.abs() >= 1000) {
        return '\$${_decimal1.format(value / 1000)}K';
      }
      return '\$${_number.format(value)}';
    }
    if (value.abs() >= 10000) {
      return '¥${_decimal1.format(value / 10000)}万';
    }
    return '¥${_number.format(value)}';
  }

  /// コスト推移グラフの縦軸ラベル。
  static String chartAmountAxis(double value, {bool isEn = false}) {
    if (isEn) {
      return value >= 1000
          ? '${(value / 1000).toStringAsFixed(0)}k'
          : value.toStringAsFixed(0);
    }
    return value >= 10000
        ? '${(value / 10000).toStringAsFixed(0)}万'
        : value.toStringAsFixed(0);
  }

  /// 1距離単位あたりの走行コスト。
  static String costPerDistance(
    double? costPerKm, {
    DistanceUnit unit = DistanceUnit.km,
    bool isEn = false,
  }) {
    if (costPerKm == null) return '—';
    final sym = isEn ? '\$' : '¥';
    final converted = unit == DistanceUnit.mile
        ? costPerKm / DistanceUnit.mile.fromKm
        : costPerKm;
    return '$sym${converted.toStringAsFixed(1)} / ${_unitLabel(unit, isEn: isEn)}';
  }

  /// 走行距離。表示単位に応じて変換する。
  static String distance(
    double? km, {
    DistanceUnit unit = DistanceUnit.km,
    bool isEn = false,
  }) {
    if (km == null) return '—';
    return '${_number.format(km * unit.fromKm)} ${_unitLabel(unit, isEn: isEn)}';
  }

  static String distanceValue(
    double? km, {
    DistanceUnit unit = DistanceUnit.km,
  }) => km == null ? '—' : _number.format(km * unit.fromKm);

  /// 給油量。EV は kWh。
  static String volume(double? value, {String unit = 'L'}) =>
      value == null ? '—' : '${_decimal2.format(value)} $unit';

  /// 単価。
  static String unitPrice(
    double? value, {
    String unit = 'L',
    bool isEn = false,
  }) {
    if (value == null) return '—';
    final sym = isEn ? '\$' : '¥';
    return '$sym${_decimal1.format(value)}/$unit';
  }

  /// 燃費。内部は常に km/L なので、表示単位へ変換する。
  static String fuelEconomy(
    double? kmPerLiter, {
    FuelEconomyUnit unit = FuelEconomyUnit.kmPerLiter,
    bool isEv = false,
  }) {
    if (kmPerLiter == null) return '—';
    if (isEv) return '${_decimal1.format(kmPerLiter)} km/kWh';
    return '${_decimal1.format(unit.fromKmPerLiter(kmPerLiter))} ${unit.label}';
  }

  /// 「あと 68 日」「12 日超過」/ "In 68 days" / "12 days overdue"。
  static String remainingDays(int? days, {bool isEn = false}) {
    if (days == null) return '—';
    if (isEn) {
      if (days < 0) {
        final abs = -days;
        return '${_number.format(abs)} ${abs == 1 ? 'day' : 'days'} overdue';
      }
      if (days == 0) return 'Today';
      return 'In ${_number.format(days)} ${days == 1 ? 'day' : 'days'}';
    }
    if (days < 0) return '${_number.format(-days)}日超過';
    if (days == 0) return '今日';
    return 'あと${_number.format(days)}日';
  }

  /// 「あと 1,800 km」「1,000 km超過」/ "1,800 km left" / "1,000 km overdue"。
  static String remainingDistance(
    double? km, {
    DistanceUnit unit = DistanceUnit.km,
    bool isEn = false,
  }) {
    if (km == null) return '—';
    final converted = km * unit.fromKm;
    final uLabel = _unitLabel(unit, isEn: isEn);
    if (isEn) {
      if (converted < 0) {
        return '${_number.format(-converted)} $uLabel overdue';
      }
      return '${_number.format(converted)} $uLabel left';
    }
    if (converted < 0) {
      return '${_number.format(-converted)}$uLabel超過';
    }
    return 'あと${_number.format(converted)}$uLabel';
  }

  /// 走行ペース。
  static String pace(
    double kmPerDay, {
    DistanceUnit unit = DistanceUnit.km,
    bool isEn = false,
  }) {
    final monthly = _number.format(kmPerDay * 30.4375 * unit.fromKm);
    final uLabel = _unitLabel(unit, isEn: isEn);
    return isEn ? '~$monthly $uLabel/mo' : '月あたり約 $monthly $uLabel';
  }

  static String percent(double? value) =>
      value == null ? '—' : '${(value * 100).round()}%';

  /// 「3年2ヶ月」/ "3 yr 2 mo" のような経過期間。
  static String duration(DateTime from, DateTime to, {bool isEn = false}) {
    final days = daysBetween(from, to).abs();
    if (isEn) {
      if (days < 31) return '$days ${days == 1 ? 'day' : 'days'}';
      final months = (days / 30.4375).floor();
      if (months < 12) return '$months mo';
      final years = months ~/ 12;
      final remainder = months % 12;
      return remainder == 0 ? '$years yr' : '$years yr $remainder mo';
    }
    if (days < 31) return '$days日';
    final months = (days / 30.4375).floor();
    if (months < 12) return '$monthsヶ月';
    final years = months ~/ 12;
    final remainder = months % 12;
    return remainder == 0 ? '$years年' : '$years年$remainderヶ月';
  }

  static String decimal1(double? value) =>
      value == null ? '—' : _decimal1.format(value);
}
