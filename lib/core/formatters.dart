import 'package:intl/intl.dart';

import '../domain/models/enums.dart';
import 'date_utils.dart';

/// 表示用の整形。日本語ロケール固定。
///
/// アプリ全体で同じ書式にするため、ウィジェット側で `toStringAsFixed` を
/// 直接書かず必ずここを通す。
abstract final class Fmt {
  static final _date = DateFormat('yyyy/MM/dd');
  static final _dateShort = DateFormat('M/d');
  static final _dateWithWeekday = DateFormat('yyyy/MM/dd(E)', 'ja');
  static final _yearMonth = DateFormat('yyyy年M月');
  static final _monthShort = DateFormat('M月');
  static final _dateTime = DateFormat('yyyy/MM/dd HH:mm');
  static final _number = NumberFormat('#,##0');
  static final _decimal1 = NumberFormat('#,##0.0');
  static final _decimal2 = NumberFormat('#,##0.00');

  static String date(DateTime? value) =>
      value == null ? '—' : _date.format(value);

  static String dateShort(DateTime value) => _dateShort.format(value);

  static String dateWithWeekday(DateTime value) =>
      _dateWithWeekday.format(value);

  static String dateTime(DateTime value) => _dateTime.format(value);

  static String yearMonth(DateTime value) => _yearMonth.format(value);

  static String monthShort(DateTime value) => _monthShort.format(value);

  /// 金額。円は小数を持たないので整数で出す。
  static String yen(num? value) =>
      value == null ? '—' : '¥${_number.format(value)}';

  static String yenCompact(num? value) {
    if (value == null) return '—';
    if (value.abs() >= 10000) {
      return '¥${_decimal1.format(value / 10000)}万';
    }
    return '¥${_number.format(value)}';
  }

  /// 走行距離。表示単位に応じて変換する。
  static String distance(double? km, {DistanceUnit unit = DistanceUnit.km}) {
    if (km == null) return '—';
    return '${_number.format(km * unit.fromKm)} ${unit.label}';
  }

  static String distanceValue(
    double? km, {
    DistanceUnit unit = DistanceUnit.km,
  }) => km == null ? '—' : _number.format(km * unit.fromKm);

  /// 給油量。EV は kWh。
  static String volume(double? value, {String unit = 'L'}) =>
      value == null ? '—' : '${_decimal2.format(value)} $unit';

  /// 単価。
  static String unitPrice(double? value, {String unit = 'L'}) =>
      value == null ? '—' : '¥${_decimal1.format(value)}/$unit';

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

  /// 「あと 68 日」「12 日超過」のような残り日数の表現。
  static String remainingDays(int? days) {
    if (days == null) return '—';
    if (days < 0) return '${_number.format(-days)}日超過';
    if (days == 0) return '今日';
    return 'あと${_number.format(days)}日';
  }

  /// 「あと 1,800 km」「1,000 km超過」。
  static String remainingDistance(
    double? km, {
    DistanceUnit unit = DistanceUnit.km,
  }) {
    if (km == null) return '—';
    final converted = km * unit.fromKm;
    if (converted < 0) {
      return '${_number.format(-converted)}${unit.label}超過';
    }
    return 'あと${_number.format(converted)}${unit.label}';
  }

  /// 走行ペース。
  static String pace(double kmPerDay) =>
      '月あたり約 ${_number.format(kmPerDay * 30.4375)} km';

  static String percent(double? value) =>
      value == null ? '—' : '${(value * 100).round()}%';

  /// 「3年2ヶ月」のような経過期間。
  static String duration(DateTime from, DateTime to) {
    final days = daysBetween(from, to).abs();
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
