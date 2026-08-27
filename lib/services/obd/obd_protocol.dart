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
enum ObdPid {
  rpm('010C', 'エンジン回転数', 'rpm', 2),
  speed('010D', '車速', 'km/h', 1),
  coolantTemp('0105', '冷却水温', '℃', 1),
  throttle('0111', 'スロットル開度', '%', 1),
  engineLoad('0104', 'エンジン負荷', '%', 1),
  intakeTemp('010F', '吸気温', '℃', 1),
  fuelLevel('012F', '燃料残量', '%', 1),
  mafRate('0110', '空気流量', 'g/s', 2),
  odometer('01A6', '総走行距離', 'km', 4),
  distanceSinceCodesCleared('0131', 'コード消去後の走行距離', 'km', 2);

  const ObdPid(this.pid, this.label, this.unit, this.byteCount);

  /// `010C` のような Mode + PID。ELM327 にはこの文字列を送る。
  final String pid;

  final String label;
  final String unit;

  /// 応答に含まれるデータバイト数。足りない応答を弾くのに使う。
  final int byteCount;

  /// 応答のうち、`41 0C` などのヘッダを除いたデータ部を値に直す。
  double decode(List<int> data) => switch (this) {
    ObdPid.rpm => ((data[0] * 256) + data[1]) / 4,
    ObdPid.speed => data[0].toDouble(),
    // 冷却水温と吸気温は -40℃ を 0 として送られてくる。
    ObdPid.coolantTemp || ObdPid.intakeTemp => data[0] - 40.0,
    ObdPid.throttle ||
    ObdPid.engineLoad ||
    ObdPid.fuelLevel => data[0] * 100 / 255,
    ObdPid.mafRate => ((data[0] * 256) + data[1]) / 100,
    ObdPid.odometer =>
      ((data[0] * 16777216) +
              (data[1] * 65536) +
              (data[2] * 256) +
              data[3]) /
          10,
    ObdPid.distanceSinceCodesCleared =>
      ((data[0] * 256) + data[1]).toDouble(),
  };

  /// リアルタイム計器に出す項目。総走行距離のような「動かない値」は含めない。
  static const liveGauges = [
    ObdPid.rpm,
    ObdPid.speed,
    ObdPid.coolantTemp,
    ObdPid.throttle,
    ObdPid.engineLoad,
    ObdPid.intakeTemp,
  ];
}

/// ELM327 の初期化コマンド列。接続直後にこの順で送る。
///
/// - `ATZ` リセット。前回の設定が残っていると応答形式が読めない。
/// - `ATE0` エコーを止める。付いたままだと応答に送信内容が混ざる。
/// - `ATL0` 改行を止める。
/// - `ATS0` 空白を止める。パースが楽になる。
/// - `ATSP0` プロトコル自動判別。車種ごとの差をアダプタに吸収させる。
const elmInitCommands = ['ATZ', 'ATE0', 'ATL0', 'ATS0', 'ATSP0'];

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
