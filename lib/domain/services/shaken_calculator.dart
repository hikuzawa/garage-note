import '../../core/date_utils.dart';
import '../models/enums.dart';

/// 車検の周期。
class ShakenRule {
  const ShakenRule({required this.firstYears, required this.subsequentYears});

  /// 新車登録から初回車検までの年数。
  final int firstYears;

  /// 2回目以降の周期（年）。
  final int subsequentYears;
}

/// 車検・法定点検の期日を算出する。
///
/// ⚠️ **ここで出す値はあくまで一般的なケースの初期値**。
/// 事業用・レンタカー・特殊車両・8t 以上の貨物などは周期が異なる。
/// UI では必ず「車検証の記載を確認して修正してください」と促し、
/// ユーザーが上書きできるようにすること。アプリの算出値を正としない。
///
/// 詳細は `docs/04-計算ロジック.md` §4。
abstract final class ShakenCalculator {
  /// 二輪で車検が必要になる排気量の下限（これ以下は車検なし）。
  static const motorcycleShakenThresholdCc = 250;

  /// 車両条件から車検周期を返す。車検が不要な車両は null。
  static ShakenRule? ruleFor({
    required VehicleKind kind,
    int? displacementCc,
    bool isCargo = false,
  }) {
    switch (kind) {
      case VehicleKind.motorcycle:
        // 250cc 以下（軽二輪・原付）は車検がない。
        // 排気量が未入力なら判定できないため、null を返して手入力に委ねる。
        if (displacementCc == null) return null;
        if (displacementCc <= motorcycleShakenThresholdCc) return null;
        return const ShakenRule(firstYears: 3, subsequentYears: 2);

      case VehicleKind.truck:
        // 自家用貨物（車両総重量8t未満）を想定。
        return const ShakenRule(firstYears: 2, subsequentYears: 1);

      case VehicleKind.kei:
        // 軽貨物（4ナンバー）は初回2年・以降2年。
        return isCargo
            ? const ShakenRule(firstYears: 2, subsequentYears: 2)
            : const ShakenRule(firstYears: 3, subsequentYears: 2);

      case VehicleKind.car:
        return isCargo
            ? const ShakenRule(firstYears: 2, subsequentYears: 1)
            : const ShakenRule(firstYears: 3, subsequentYears: 2);

      case VehicleKind.other:
        return null;
    }
  }

  /// 初度登録日から、今日以降で最初に来る車検満了日を算出する。
  ///
  /// 古い車でも、周期を繰り返し進めることで妥当な初期値が得られる。
  /// 車検が不要な車両、または情報が足りない場合は null。
  static DateTime? nextDueDate({
    required VehicleKind kind,
    required DateTime? firstRegistrationDate,
    required DateTime today,
    int? displacementCc,
    bool isCargo = false,
  }) {
    if (firstRegistrationDate == null) return null;

    final rule = ruleFor(
      kind: kind,
      displacementCc: displacementCc,
      isCargo: isCargo,
    );
    if (rule == null) return null;

    final base = dateOnly(today);
    var due = addYears(dateOnly(firstRegistrationDate), rule.firstYears);

    // 極端な入力で無限ループしないよう回数に上限を置く。
    var guard = 0;
    while (due.isBefore(base) && guard++ < 100) {
      due = addYears(due, rule.subsequentYears);
    }
    return due;
  }

  /// 車検を受けたときの次回満了日。
  ///
  /// 実際の受検日ではなく **前回の満了日** を起点にする。
  /// 満了日前に受検しても満了日は繰り上がらず、前回満了日から起算されるため。
  static DateTime nextDueDateAfterRenewal({
    required DateTime previousDueDate,
    required ShakenRule rule,
  }) => addYears(previousDueDate, rule.subsequentYears);

  /// 12ヶ月法定点検の初期値。
  ///
  /// 車検の1年後（＝次の車検までの中間）を目安にする。
  static DateTime? initialInspectionDate({
    required DateTime? shakenDueDate,
    required DateTime today,
  }) {
    if (shakenDueDate == null) return null;
    var date = addMonths(shakenDueDate, -12);
    // すでに過ぎているなら次の年へ。
    var guard = 0;
    while (date.isBefore(dateOnly(today)) && guard++ < 10) {
      date = addMonths(date, 12);
    }
    return date;
  }

  /// 自動車税・軽自動車税の納付期限の初期値。
  ///
  /// 毎年4月1日時点の所有者に課税され、納期限は原則5月31日。
  /// 自治体によって異なる場合があるため、ユーザーが編集できるようにする。
  static DateTime nextTaxDueDate(DateTime today) {
    final thisYear = DateTime(today.year, 5, 31);
    return thisYear.isBefore(dateOnly(today))
        ? DateTime(today.year + 1, 5, 31)
        : thisYear;
  }
}
