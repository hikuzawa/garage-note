/// 日付計算のユーティリティ。
///
/// 交換間隔（◯ヶ月）と車検周期（◯年）の加算がアプリ全体で頻出するため、
/// 月末の扱いを1か所に閉じ込める。
library;

/// 月を加算する。月末は繰り上がらないよう調整する。
///
/// - 2026-01-31 + 1ヶ月 → 2026-02-28
/// - 2024-01-31 + 1ヶ月 → 2024-02-29（うるう年）
/// - 2026-03-31 + 1ヶ月 → 2026-04-30
///
/// `DateTime(2026, 2, 31)` のような素朴な書き方だと 3/3 に繰り上がってしまい、
/// 「1ヶ月後」として不自然な日付になる。
DateTime addMonths(DateTime date, int months) {
  // 西暦年は正の値なので、通算月数に直せば負数の切り捨て方向を気にしなくてよい。
  final totalMonths = date.year * 12 + (date.month - 1) + months;
  final year = totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;

  // 「翌月の0日」＝ その月の末日。
  final lastDayOfMonth = DateTime(year, month + 1, 0).day;
  final day = date.day < lastDayOfMonth ? date.day : lastDayOfMonth;

  return DateTime(year, month, day, date.hour, date.minute, date.second);
}

/// 年を加算する。2/29 は翌年 2/28 になる。
DateTime addYears(DateTime date, int years) => addMonths(date, years * 12);

/// 時刻を切り捨てて日付だけにする。
DateTime dateOnly(DateTime date) =>
    DateTime(date.year, date.month, date.day);

/// [from] から [to] までの日数。時刻は無視する。
///
/// 日本には夏時間がないため、日付だけに正規化してから引けば
/// `inDays` の切り捨てで誤差は出ない。
int daysBetween(DateTime from, DateTime to) =>
    dateOnly(to).difference(dateOnly(from)).inDays;

/// その月の1日。月別集計のキーに使う。
DateTime startOfMonth(DateTime date) => DateTime(date.year, date.month);

/// その月の末日の 23:59:59。
DateTime endOfMonth(DateTime date) =>
    DateTime(date.year, date.month + 1, 0, 23, 59, 59);

/// その年の1月1日。
DateTime startOfYear(DateTime date) => DateTime(date.year);

/// その日の 23:59:59。期間の終端に使う。
DateTime endOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day, 23, 59, 59);

/// 同じ日か。
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
