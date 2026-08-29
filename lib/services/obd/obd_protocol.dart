/// OBD2（ELM327）のコマンド生成とレスポンス解釈。
///
/// **通信手段（Bluetooth など）を一切知らない純粋なロジック**として切り出す。
/// 実車が無いと結合動作は確かめられないので、せめてここだけは
/// テストで固められるようにするため。
library;

/// 読み取る項目。
///
/// [pid] は Mode 01 のパラメータ番号。[decode] は返ってきたデータバイト列を
/// 実際の値に直す。式は SAE J1979 の定義に従う。
///
/// **ここに並んでいる＝その車で取れる、ではない。** 対応する項目は車種ごとに
/// 違い、標準で定義されていても未対応の車は普通にある。実際に何が取れるかは
/// [ObdResponseParser.parseSupportedPids] で車に問い合わせて判定する。
enum ObdPid {
  engineLoad('0104', 'エンジン負荷', '%', 1),
  coolantTemp('0105', '冷却水温', '℃', 1),
  shortFuelTrim1('0106', '短期燃料補正（バンク1）', '%', 1),
  longFuelTrim1('0107', '長期燃料補正（バンク1）', '%', 1),
  shortFuelTrim2('0108', '短期燃料補正（バンク2）', '%', 1),
  longFuelTrim2('0109', '長期燃料補正（バンク2）', '%', 1),
  fuelPressure('010A', '燃料圧力', 'kPa', 1),
  intakePressure('010B', '吸気管圧力', 'kPa', 1),
  rpm('010C', 'エンジン回転数', 'rpm', 2),
  speed('010D', '車速', 'km/h', 1),
  timingAdvance('010E', '点火時期', '°', 1),
  intakeTemp('010F', '吸気温', '℃', 1),
  mafRate('0110', '空気流量', 'g/s', 2),
  throttle('0111', 'スロットル開度', '%', 1),
  runTime('011F', 'エンジン始動からの時間', '秒', 2),
  distanceWithMil('0121', '警告灯点灯後の走行距離', 'km', 2),
  fuelLevel('012F', '燃料残量', '%', 1),
  distanceSinceCodesCleared('0131', 'コード消去後の走行距離', 'km', 2),
  barometricPressure('0133', '大気圧', 'kPa', 1),
  moduleVoltage('0142', '制御モジュール電圧', 'V', 2),
  absoluteLoad('0143', '絶対負荷率', '%', 2),
  ambientTemp('0146', '外気温', '℃', 1),
  oilTemp('015C', 'エンジン油温', '℃', 1),
  fuelRate('015E', '燃料消費率', 'L/h', 2),
  odometer('01A6', '総走行距離', 'km', 4);

  const ObdPid(this.pid, this.label, this.unit, this.byteCount);

  /// `010C` のような Mode + PID。ELM327 にはこの文字列を送る。
  final String pid;

  final String label;
  final String unit;

  /// 応答に含まれるデータバイト数。足りない応答を弾くのに使う。
  final int byteCount;

  /// `010C` のうち PID 部分だけを数値にしたもの（`0x0C`）。
  ///
  /// 対応表（ビットマスク）との突き合わせに使う。
  int get pidNumber => int.parse(pid.substring(2), radix: 16);

  /// 応答のうち、`41 0C` などのヘッダを除いたデータ部を値に直す。
  double decode(List<int> data) => switch (this) {
    ObdPid.rpm => ((data[0] * 256) + data[1]) / 4,
    ObdPid.speed => data[0].toDouble(),
    // 温度は -40℃ を 0 として送られてくる。
    ObdPid.coolantTemp ||
    ObdPid.intakeTemp ||
    ObdPid.ambientTemp ||
    ObdPid.oilTemp => data[0] - 40.0,
    ObdPid.throttle ||
    ObdPid.engineLoad ||
    ObdPid.fuelLevel => data[0] * 100 / 255,
    // 燃料補正は 128 が「補正なし」。プラスが増量側。
    ObdPid.shortFuelTrim1 ||
    ObdPid.longFuelTrim1 ||
    ObdPid.shortFuelTrim2 ||
    ObdPid.longFuelTrim2 => (data[0] - 128) * 100 / 128,
    ObdPid.fuelPressure => data[0] * 3.0,
    ObdPid.intakePressure || ObdPid.barometricPressure => data[0].toDouble(),
    ObdPid.timingAdvance => (data[0] / 2) - 64,
    ObdPid.mafRate => ((data[0] * 256) + data[1]) / 100,
    ObdPid.runTime ||
    ObdPid.distanceWithMil ||
    ObdPid.distanceSinceCodesCleared =>
      ((data[0] * 256) + data[1]).toDouble(),
    ObdPid.moduleVoltage => ((data[0] * 256) + data[1]) / 1000,
    ObdPid.absoluteLoad => ((data[0] * 256) + data[1]) * 100 / 255,
    ObdPid.fuelRate => ((data[0] * 256) + data[1]) / 20,
    ObdPid.odometer =>
      ((data[0] * 16777216) +
              (data[1] * 65536) +
              (data[2] * 256) +
              data[3]) /
          10,
  };

  /// リアルタイム計器に出す項目。総走行距離のような「動かない値」は含めない。
  ///
  /// ELM327 は1本の線で順番にやり取りするので、**項目を増やすほど
  /// 1巡が遅くなる**。計器として意味のあるものだけに絞っている。
  static const liveGauges = [
    ObdPid.rpm,
    ObdPid.speed,
    ObdPid.coolantTemp,
    ObdPid.throttle,
    ObdPid.engineLoad,
    ObdPid.intakeTemp,
  ];

  /// 自動記録の対象。計器の項目に加えて、後から見返す価値のあるものを含む。
  ///
  /// 燃料残量・油温・電圧は変化が遅く計器向きではないが、
  /// **時系列で残すと不調の兆候が見える**ので記録はしておく。
  static const logged = [
    ...liveGauges,
    ObdPid.fuelLevel,
    ObdPid.oilTemp,
    ObdPid.moduleVoltage,
  ];

  static ObdPid? byNumber(int number) {
    for (final pid in ObdPid.values) {
      if (pid.pidNumber == number) return pid;
    }
    return null;
  }
}

/// ELM327 の初期化コマンド列。接続直後にこの順で送る。
///
/// - `ATZ` リセット。前回の設定が残っていると応答形式が読めない。
/// - `ATE0` エコーを止める。付いたままだと応答に送信内容が混ざる。
/// - `ATL0` 改行を止める。
/// - `ATS0` 空白を止める。パースが楽になる。
/// - `ATSP0` プロトコル自動判別。車種ごとの差をアダプタに吸収させる。
const elmInitCommands = ['ATZ', 'ATE0', 'ATL0', 'ATS0', 'ATSP0'];

/// 対応 PID を問い合わせるコマンド。
///
/// `0100` は PID 0x01〜0x20 の対応表を 4 バイトのビットマスクで返す。
/// 以降 0x20 ごとに範囲が続く。**各範囲の最終ビットが「次の範囲に対応」**を
/// 表すが、素直に全部投げても未対応なら `NO DATA` が返るだけなので、
/// 分岐を作らず順に問い合わせる方が単純で壊れにくい。
const supportedPidQueries = ['0100', '0120', '0140', '0160', '0180', '01A0', '01C0'];

/// 1回の読み取り結果。
typedef ObdSample = ({ObdPid pid, double value});

/// ELM327 の応答を解釈する。
class ObdResponseParser {
  /// Mode 01 の応答から値を取り出す。解釈できなければ null。
  ///
  /// 応答例（`010C` に対して）: `410C1AF8` → 1726 rpm
  ///
  /// 実際には `SEARCHING...` や `NO DATA`、複数行、区切りの空白などが
  /// 混ざる。**対応していない PID には `NO DATA` が返るのが正常**なので、
  /// null は異常ではなく「この車では取れない」を意味する。
  static double? parseValue(ObdPid pid, String raw) {
    final bytes = _dataBytes(raw, expectedMode: '41', pidHex: pid.pid.substring(2));
    if (bytes == null || bytes.length < pid.byteCount) return null;
    return pid.decode(bytes);
  }

  /// 対応 PID の一覧を取り出す。
  ///
  /// [queryPid] は問い合わせた PID（`0100` なら `0x00`）。応答の 4 バイトを
  /// ビット列と見なし、**最上位ビットが [queryPid] + 1** に対応する。
  ///
  /// 例: `4100BE1FA813` → 0xBE = 1011_1110 なので PID 0x01,0x03,0x04,0x05,0x06,0x07 が対応。
  ///
  /// 各範囲の最後のビット（0x20, 0x40, …）は「次の範囲に対応しているか」を
  /// 表す印であって項目ではないが、[ObdPid] 側に該当が無ければ無視されるので
  /// ここでは特別扱いしない。
  static Set<int> parseSupportedPids(String raw, {required int queryPid}) {
    final hex = queryPid.toRadixString(16).toUpperCase().padLeft(2, '0');
    final bytes = _dataBytes(raw, expectedMode: '41', pidHex: hex);
    if (bytes == null || bytes.length < 4) return const {};

    final supported = <int>{};
    for (var byteIndex = 0; byteIndex < 4; byteIndex++) {
      for (var bit = 0; bit < 8; bit++) {
        // 最上位ビットが先頭。byteIndex=0, bit=0 が queryPid + 1。
        final isSet = (bytes[byteIndex] & (0x80 >> bit)) != 0;
        if (isSet) supported.add(queryPid + (byteIndex * 8) + bit + 1);
      }
    }
    return supported;
  }

  /// Mode 03 の応答から故障コードを取り出す。
  ///
  /// 応答例: `4302 0301 0420` → [P0301, P0420]
  /// コードが無いときは `4300` または `NO DATA`。
  static List<String> parseTroubleCodes(String raw) {
    final cleaned = _clean(raw);
    if (cleaned.isEmpty || _isErrorResponse(cleaned)) return const [];

    final index = cleaned.indexOf('43');
    if (index < 0) return const [];

    // `43` の次の 1 バイトは「コード数」。ここを読み飛ばさないと、
    // 件数とコードの前半がくっついた値を1つのコードとして誤読する。
    //
    // 件数の値そのものは信用せず、残りを2バイトずつ読んで 0000（詰め物）を
    // 捨てる。件数と実際のコード数が食い違うアダプタがあるため。
    if (cleaned.length < index + 4) return const [];
    var body = cleaned.substring(index + 4);
    if (body.length.isOdd) body = body.substring(0, body.length - 1);

    final codes = <String>[];
    for (var i = 0; i + 4 <= body.length; i += 4) {
      final chunk = body.substring(i, i + 4);
      final value = int.tryParse(chunk, radix: 16);
      // 0000 は詰め物。コード無しを意味する。
      if (value == null || value == 0) continue;
      final code = decodeTroubleCode(value);
      if (code != null && !codes.contains(code)) codes.add(code);
    }
    return codes;
  }

  /// 2バイトの生値を `P0301` 形式に直す。
  ///
  /// 上位2ビットが系統（P/C/B/U）、続く2ビットが1桁目、
  /// 残り12ビットが16進3桁。
  static String? decodeTroubleCode(int value) {
    if (value < 0 || value > 0xFFFF) return null;
    const systems = ['P', 'C', 'B', 'U'];
    final system = systems[(value >> 14) & 0x3];
    final firstDigit = (value >> 12) & 0x3;
    final rest = (value & 0x0FFF).toRadixString(16).toUpperCase().padLeft(3, '0');
    return '$system$firstDigit$rest';
  }

  /// 応答からデータバイト列を取り出す。
  static List<int>? _dataBytes(
    String raw, {
    required String expectedMode,
    required String pidHex,
  }) {
    final cleaned = _clean(raw);
    if (cleaned.isEmpty || _isErrorResponse(cleaned)) return null;

    // 応答は `41 0C ...`。複数行が連結されていることがあるので、
    // モード+PID の並びを探してそこから読む。
    final marker = '$expectedMode${pidHex.toUpperCase()}';
    final index = cleaned.indexOf(marker);
    if (index < 0) return null;

    final body = cleaned.substring(index + marker.length);
    final bytes = <int>[];
    for (var i = 0; i + 2 <= body.length; i += 2) {
      final b = int.tryParse(body.substring(i, i + 2), radix: 16);
      if (b == null) break;
      bytes.add(b);
    }
    return bytes.isEmpty ? null : bytes;
  }

  /// 空白・改行・プロンプト記号を落として大文字に揃える。
  static String _clean(String raw) => raw
      .replaceAll(RegExp(r'[\s>\r\n]'), '')
      .toUpperCase();

  /// アダプタが返すエラー文言。値としては解釈できない。
  static bool _isErrorResponse(String cleaned) =>
      cleaned.contains('NODATA') ||
      cleaned.contains('UNABLETOCONNECT') ||
      cleaned.contains('STOPPED') ||
      cleaned.contains('BUSERROR') ||
      cleaned.contains('CANERROR') ||
      cleaned.contains('ERROR') ||
      cleaned.contains('?');
}

/// よくある故障コードの説明。
///
/// 網羅は狙わない（数千あり、かつメーカー独自コードもある）。
/// 頻出のものだけ日本語を出し、未知のコードはコードだけ見せて
/// 「調べてください」と促す方が誠実。
const obdTroubleCodeDescriptions = <String, String>{
  'P0300': '複数気筒での失火',
  'P0301': '1番気筒の失火',
  'P0302': '2番気筒の失火',
  'P0303': '3番気筒の失火',
  'P0304': '4番気筒の失火',
  'P0305': '5番気筒の失火',
  'P0306': '6番気筒の失火',
  'P0171': '燃調が薄い（バンク1）',
  'P0172': '燃調が濃い（バンク1）',
  'P0174': '燃調が薄い（バンク2）',
  'P0175': '燃調が濃い（バンク2）',
  'P0420': '触媒の性能低下（バンク1）',
  'P0430': '触媒の性能低下（バンク2）',
  'P0442': '蒸発ガス漏れ（小）',
  'P0455': '蒸発ガス漏れ（大）',
  'P0456': '蒸発ガス漏れ（微小）',
  'P0128': 'サーモスタットの異常',
  'P0135': 'O2センサーヒーター（バンク1センサー1）',
  'P0141': 'O2センサーヒーター（バンク1センサー2）',
  'P0101': 'エアフロメーターの信号異常',
  'P0113': '吸気温センサーの信号が高い',
  'P0121': 'スロットルポジションセンサーの異常',
  'P0217': 'エンジン過熱',
  'P0505': 'アイドル制御系の異常',
  'P0562': 'システム電圧が低い',
  'P0563': 'システム電圧が高い',
};
