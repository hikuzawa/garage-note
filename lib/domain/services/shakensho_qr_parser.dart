/// 車検証の二次元コードのパーサ。
///
/// 国土交通省「二次元コードについて（電子車検証）」の項目定義に基づく。
/// <https://www.denshishakensho-portal.mlit.go.jp/>
///
/// ## 仕様の要点
///
/// - 印字されるのは **二次元コード２** と **二次元コード３** の2種類。
/// - どちらも**分割QRコード**（コード2は2分割、コード3は3分割）。
///   読み取り側で全シンボルを連結してから解釈する。
/// - 区切り文字は **半角スラッシュ `/`**。
/// - 先頭は必ず「バージョン情報」。現行は `2`。
/// - `△` は全角ブランク、`▲` は半角ブランク、`-` は「該当なし」を表す。
///
/// ## 実装上の注意
///
/// 分割QRを読むと1シンボルずつ文字列が得られるが、
/// MLKit などのライブラリは分割の順序情報を渡してくれないことがある。
/// 断片は2〜3個しかないので、[parseFragments] は**全順列を試して
/// 妥当に解釈できた並び**を採用する。
library;

/// 二次元コードの種別。
enum ShakenshoCodeType {
  /// 二次元コード２：ナンバー・車台番号・原動機型式。2分割。
  code2(splitCount: 2, fieldCount: 6),

  /// 二次元コード３：型式・型式指定番号・初度登録年月・満了日など。3分割。
  code3(splitCount: 3, fieldCount: 21);

  const ShakenshoCodeType({required this.splitCount, required this.fieldCount});

  /// 分割数。
  final int splitCount;

  /// 連結後のフィールド数。
  final int fieldCount;
}

/// 読み取り結果。両方のコードを読むと全項目が埋まる。
class ShakenshoScanResult {
  const ShakenshoScanResult({
    this.plateRegion,
    this.plateClass,
    this.plateKana,
    this.plateNumber,
    this.vin,
    this.engineModel,
    this.modelCode,
    this.modelDesignationNumber,
    this.categoryClassificationNumber,
    this.firstRegistrationYearMonth,
    this.inspectionExpiryDate,
    this.fuelTypeCode,
  });

  /// ナンバー：地域名（例: `尾張小牧`）。
  final String? plateRegion;

  /// ナンバー：分類番号（例: `500`）。
  final String? plateClass;

  /// ナンバー：かな（例: `や`）。
  final String? plateKana;

  /// ナンバー：一連指定番号（例: `1000`）。
  final String? plateNumber;

  /// 車台番号。
  final String? vin;

  /// 原動機の型式。
  final String? engineModel;

  /// 型式（例: `DBA-DE3FS` の `DE3FS` 部分を含む文字列）。
  final String? modelCode;

  /// 型式指定番号（5桁）。
  final String? modelDesignationNumber;

  /// 類別区分番号（4桁）。
  final String? categoryClassificationNumber;

  /// 初度登録年月。日は1日で埋める。
  final DateTime? firstRegistrationYearMonth;

  /// 有効期間の満了する日（＝車検満了日）。
  ///
  /// **電子車検証の券面に印字された二次元コードからは取得できない。**
  /// 券面は継続検査で更新されないため、仕様上 `999999` 固定になっている。
  /// 車検証閲覧アプリの画面表示、または自動車検査証記録事項の帳票／PDF に
  /// 印字された二次元コードからなら取得できる。
  final DateTime? inspectionExpiryDate;

  /// 燃料の種類コード（`01`=ガソリン、`02`=軽油、`05`=電気 など）。
  final String? fuelTypeCode;

  bool get isEmpty =>
      plateRegion == null &&
      vin == null &&
      modelCode == null &&
      firstRegistrationYearMonth == null;

  /// 表示用のナンバー。
  String? get plate {
    final parts = [
      plateRegion,
      plateClass,
      plateKana,
      plateNumber,
    ].whereType<String>().where((s) => s.isNotEmpty);
    return parts.isEmpty ? null : parts.join(' ');
  }

  /// 型式指定番号と類別区分番号を結合した表示。
  String? get designationNumber {
    if (modelDesignationNumber == null) return null;
    return [
      modelDesignationNumber,
      categoryClassificationNumber,
    ].whereType<String>().join('-');
  }

  /// 2つのコードの読み取り結果を統合する。後から読んだ値が優先。
  ShakenshoScanResult merge(ShakenshoScanResult other) => ShakenshoScanResult(
    plateRegion: other.plateRegion ?? plateRegion,
    plateClass: other.plateClass ?? plateClass,
    plateKana: other.plateKana ?? plateKana,
    plateNumber: other.plateNumber ?? plateNumber,
    vin: other.vin ?? vin,
    engineModel: other.engineModel ?? engineModel,
    modelCode: other.modelCode ?? modelCode,
    modelDesignationNumber:
        other.modelDesignationNumber ?? modelDesignationNumber,
    categoryClassificationNumber:
        other.categoryClassificationNumber ?? categoryClassificationNumber,
    firstRegistrationYearMonth:
        other.firstRegistrationYearMonth ?? firstRegistrationYearMonth,
    inspectionExpiryDate: other.inspectionExpiryDate ?? inspectionExpiryDate,
    fuelTypeCode: other.fuelTypeCode ?? fuelTypeCode,
  );
}

abstract final class ShakenshoQrParser {
  /// 仕様上の「該当なし」を表す値。
  static const _none = '-';

  /// 未設定を表す値。
  static const _unset6 = '999999';
  static const _unset4 = '9999';

  /// 仕様上の固定長フィールド（インデックス → 桁数）。
  ///
  /// 分割QRの断片は順序が分からないことがあるので、
  /// **どの並びが正しいかをこの固定長で見分ける**。
  /// 可変長フィールド（車台番号・原動機型式・型式など）は含めない。
  static const _fixedLengthsCode2 = {0: 1, 1: 12, 2: 1, 5: 1};
  static const _fixedLengthsCode3 = {
    0: 1,
    1: 3,
    3: 6,
    4: 6,
    5: 6,
    6: 4,
    8: 4,
    9: 4,
    10: 4,
    11: 4,
    12: 2,
    13: 3,
    14: 1,
    15: 1,
    16: 1,
    17: 4,
    18: 5,
    19: 6,
    20: 2,
  };

  /// 連結済みの1本の文字列を解釈する。
  ///
  /// 種別はフィールド数から判定する。判定できなければ null。
  static ShakenshoScanResult? parseJoined(String joined) {
    final type = _detectType(joined);
    if (type == null) return null;

    final fields = joined.split('/');
    return switch (type) {
      ShakenshoCodeType.code2 => _parseCode2(fields),
      ShakenshoCodeType.code3 => _parseCode3(fields),
    };
  }

  /// 分割QRの断片から解釈する。
  ///
  /// 読み取りライブラリが分割の順序を渡してくれないことがあるため、
  /// **全順列を試し、仕様の固定長に最も合う並びを採用する**。
  /// 断片は最大3個なので、試行回数は最大6通りで済む。
  ///
  /// 単純に「解釈できた最初の並び」を採るとダメで、
  /// 誤った並びでも先頭が `2` で区切り数が足りてしまうことがある
  /// （`/` の数は並べ替えても変わらないため）。
  static ShakenshoScanResult? parseFragments(List<String> fragments) {
    if (fragments.isEmpty) return null;
    if (fragments.length == 1) return parseJoined(fragments.single);

    // 断片が多すぎる場合は総当たりが現実的でないので諦める。
    if (fragments.length > 4) return null;

    String? best;
    var bestScore = 0.0;

    for (final order in _permutations(fragments)) {
      final joined = order.join();
      final score = _score(joined);
      if (score > bestScore) {
        bestScore = score;
        best = joined;
      }
    }

    // 固定長がほとんど合わないなら、別のQRを混ぜて読んだ可能性が高い。
    if (best == null || bestScore < 0.7) return null;
    return parseJoined(best);
  }

  /// この文字列がどちらのコードか。判定できなければ null。
  static ShakenshoCodeType? _detectType(String joined) {
    final fields = joined.split('/');
    if (fields.isEmpty || fields.first.trim() != '2') return null;

    if (fields.length >= ShakenshoCodeType.code3.fieldCount) {
      return ShakenshoCodeType.code3;
    }
    if (fields.length >= ShakenshoCodeType.code2.fieldCount) {
      return ShakenshoCodeType.code2;
    }
    return null;
  }

  /// 固定長フィールドがどれだけ仕様どおりかを 0.0〜1.0 で返す。
  static double _score(String joined) {
    final type = _detectType(joined);
    if (type == null) return 0;

    final fields = joined.split('/');
    final expected = type == ShakenshoCodeType.code2
        ? _fixedLengthsCode2
        : _fixedLengthsCode3;

    var matched = 0;
    for (final entry in expected.entries) {
      if (entry.key >= fields.length) continue;
      // パディングを含む生の長さで比べる。trim すると桁数が変わってしまう。
      if (fields[entry.key].length == entry.value) matched++;
    }
    return matched / expected.length;
  }

  /// この文字列が車検証の二次元コードの断片らしいか。
  ///
  /// 関係のない QR を読んだときに、それらしく解釈してしまわないための入口。
  static bool looksLikeFragment(String value) =>
      value.contains('/') || value.startsWith('2');

  // --- 二次元コード２ --------------------------------------------------------

  /// 1: バージョン情報 / 2: 自動車登録番号 / 3: 標板区分 /
  /// 4: 車台番号 / 5: 原動機型式 / 6: 帳票種別
  static ShakenshoScanResult _parseCode2(List<String> fields) {
    final plate = fields.length > 1 ? fields[1] : '';

    return ShakenshoScanResult(
      // 「標板文字(4桁)＋分類番号(3桁)＋カナ(1桁)＋一連番号(4桁)」の固定長。
      // 全角ブランクでパディングされているので取り除く。
      plateRegion: _clean(_slice(plate, 0, 4)),
      plateClass: _clean(_slice(plate, 4, 7)),
      plateKana: _clean(_slice(plate, 7, 8)),
      plateNumber: _clean(_slice(plate, 8, 12)),
      vin: _clean(fields.length > 3 ? fields[3] : null),
      engineModel: _clean(fields.length > 4 ? fields[4] : null),
    );
  }

  // --- 二次元コード３ --------------------------------------------------------

  /// 1: バージョン情報 / 2: 車台番号打刻位置 / 3: 型式指定番号・類別区分番号 /
  /// 4: 有効期間の満了する日（電子車検証券面。仕様上つねに 999999）/
  /// 5: 有効期間の満了する日（閲覧アプリ表示）/
  /// 6: 有効期間の満了する日（記録事項）/ 7: 初度登録年月 / 8: 型式 / …
  /// 21: 燃料の種類コード
  static ShakenshoScanResult _parseCode3(List<String> fields) {
    final designation = _clean(fields.length > 2 ? fields[2] : null);

    // 4/5/6 はいずれも満了日。券面は 999999 固定なので、
    // 実際の日付が入っているものを採用する。
    final expiry = [
      _parseYymmdd(fields.length > 3 ? fields[3] : null),
      _parseYymmdd(fields.length > 4 ? fields[4] : null),
      _parseYymmdd(fields.length > 5 ? fields[5] : null),
    ].whereType<DateTime>().firstOrNull;

    return ShakenshoScanResult(
      // 型式指定番号5桁＋類別区分番号4桁を結合した値。
      // 一般車（型式指定車以外）では設定されない。
      modelDesignationNumber: _slice(designation, 0, 5),
      categoryClassificationNumber: _slice(designation, 5, 9),
      inspectionExpiryDate: expiry,
      firstRegistrationYearMonth: _parseYymm(
        fields.length > 6 ? fields[6] : null,
      ),
      modelCode: _clean(fields.length > 7 ? fields[7] : null),
      fuelTypeCode: _clean(fields.length > 20 ? fields[20] : null),
    );
  }

  // --- 共通処理 --------------------------------------------------------------

  /// 全角／半角ブランクと「該当なし」を取り除く。
  static String? _clean(String? value) {
    if (value == null) return null;
    final trimmed = value.replaceAll('　', ' ').trim();
    if (trimmed.isEmpty || trimmed == _none) return null;
    return trimmed;
  }

  static String? _slice(String? value, int start, int end) {
    if (value == null) return null;
    if (value.length <= start) return null;
    final cut = value.substring(start, end.clamp(start, value.length));
    return _clean(cut);
  }

  /// `YYMMDD`（西暦下2桁）を日付にする。
  ///
  /// 車検証に載る日付は現在〜近未来なので、2000年代として解釈する。
  static DateTime? _parseYymmdd(String? value) {
    final text = _clean(value);
    if (text == null || text.length != 6 || text == _unset6) return null;

    final year = int.tryParse(text.substring(0, 2));
    final month = int.tryParse(text.substring(2, 4));
    final day = int.tryParse(text.substring(4, 6));
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    return DateTime(2000 + year, month, day);
  }

  /// `YYMM` を「その月の1日」にする。
  static DateTime? _parseYymm(String? value) {
    final text = _clean(value);
    if (text == null || text.length != 4 || text == _unset4) return null;

    final year = int.tryParse(text.substring(0, 2));
    final month = int.tryParse(text.substring(2, 4));
    if (year == null || month == null) return null;
    if (month < 1 || month > 12) return null;

    return DateTime(2000 + year, month);
  }

  static Iterable<List<String>> _permutations(List<String> items) sync* {
    if (items.length <= 1) {
      yield items;
      return;
    }
    for (var i = 0; i < items.length; i++) {
      final rest = [...items]..removeAt(i);
      for (final tail in _permutations(rest)) {
        yield [items[i], ...tail];
      }
    }
  }
}

/// 燃料の種類コード → アプリの燃料種別。
///
/// 仕様の全コードのうち、アプリが区別しているものだけを対応付ける。
String? fuelTypeNameFromCode(String? code) => switch (code) {
  '01' => 'regular',
  '02' => 'diesel',
  '05' => 'ev',
  '14' => 'regular', // ガソリン・電気（ハイブリッド）
  '16' => 'diesel', // 軽油・電気
  null => null,
  _ => 'other',
};
