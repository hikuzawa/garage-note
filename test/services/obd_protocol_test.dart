import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/services/obd/obd_protocol.dart';

/// OBD2 の解釈ロジック。
///
/// 実車とアダプタが無いと結合動作は確認できないため、
/// **応答文字列から値を出す部分だけは机上で固めておく。**
/// 実車で「値がおかしい」となったとき、ここが通っていれば
/// 通信側を疑えるようにするのが狙い。
void main() {
  group('計測値の解釈', () {
    test('エンジン回転数を rpm に直す', () {
      // 410C1AF8 → (0x1A * 256 + 0xF8) / 4 = 1726
      expect(ObdResponseParser.parseValue(ObdPid.rpm, '410C1AF8'), 1726);
    });

    test('車速をそのまま km/h として読む', () {
      // 410D3C → 0x3C = 60
      expect(ObdResponseParser.parseValue(ObdPid.speed, '410D3C'), 60);
    });

    test('冷却水温は -40 のオフセットを戻す', () {
      // 41055A → 0x5A - 40 = 50
      expect(ObdResponseParser.parseValue(ObdPid.coolantTemp, '41055A'), 50);
      // 0℃ は 0x28
      expect(ObdResponseParser.parseValue(ObdPid.coolantTemp, '410528'), 0);
    });

    test('スロットル開度を % に直す', () {
      // 4111FF → 255 * 100 / 255 = 100
      expect(ObdResponseParser.parseValue(ObdPid.throttle, '4111FF'), 100);
      expect(ObdResponseParser.parseValue(ObdPid.throttle, '411100'), 0);
    });

    test('総走行距離を 4 バイトから復元する', () {
      // 41A600012345 → 0x00012345 = 74565 → /10 = 7456.5 km
      expect(
        ObdResponseParser.parseValue(ObdPid.odometer, '41A600012345'),
        7456.5,
      );
    });

    test('空白や改行、プロンプト記号が混ざっていても読める', () {
      // ELM327 は設定によって空白を入れる。実機でよく見る形。
      expect(
        ObdResponseParser.parseValue(ObdPid.rpm, '41 0C 1A F8\r\r>'),
        1726,
      );
    });

    test('複数行がつながった応答でも該当部分を拾う', () {
      // 検索中のメッセージが先に来ることがある。
      expect(
        ObdResponseParser.parseValue(ObdPid.speed, 'SEARCHING...\r410D50'),
        80,
      );
    });

    test('対応していない PID の NO DATA は null として扱う', () {
      // 車種によっては総走行距離を返さない。これは異常ではない。
      expect(ObdResponseParser.parseValue(ObdPid.odometer, 'NO DATA'), isNull);
      expect(ObdResponseParser.parseValue(ObdPid.rpm, 'NODATA\r>'), isNull);
    });

    test('通信エラーの応答は null として扱う', () {
      for (final error in ['UNABLE TO CONNECT', 'BUS ERROR', 'CAN ERROR', '?']) {
        expect(
          ObdResponseParser.parseValue(ObdPid.rpm, error),
          isNull,
          reason: '$error を値として解釈してしまっている',
        );
      }
    });

    test('データが足りない応答は null にする', () {
      // 回転数は 2 バイト要るのに 1 バイトしか来ていない。
      expect(ObdResponseParser.parseValue(ObdPid.rpm, '410C1A'), isNull);
    });

    test('空文字やゴミを渡しても落ちない', () {
      expect(ObdResponseParser.parseValue(ObdPid.rpm, ''), isNull);
      expect(ObdResponseParser.parseValue(ObdPid.rpm, 'ZZZZ'), isNull);
    });
  });

  group('故障コードの解釈', () {
    test('2 バイトの生値をコード表記に直す', () {
      expect(ObdResponseParser.decodeTroubleCode(0x0301), 'P0301');
      expect(ObdResponseParser.decodeTroubleCode(0x0420), 'P0420');
      // 上位2ビットで系統が変わる。
      expect(ObdResponseParser.decodeTroubleCode(0x4301), 'C0301');
      expect(ObdResponseParser.decodeTroubleCode(0x8301), 'B0301');
      expect(ObdResponseParser.decodeTroubleCode(0xC301), 'U0301');
    });

    test('Mode 03 の応答から複数のコードを取り出す', () {
      // 43 02（2件）+ 0301 + 0420
      expect(
        ObdResponseParser.parseTroubleCodes('4302 0301 0420'),
        ['P0301', 'P0420'],
      );
    });

    test('コードが無いときは空を返す', () {
      expect(ObdResponseParser.parseTroubleCodes('4300'), isEmpty);
      expect(ObdResponseParser.parseTroubleCodes('NO DATA'), isEmpty);
      expect(ObdResponseParser.parseTroubleCodes(''), isEmpty);
    });

    test('詰め物の 0000 を件数として数えない', () {
      // 4 件ぶんの枠に 1 件だけ入っている応答。
      expect(
        ObdResponseParser.parseTroubleCodes('4301 0301 0000 0000'),
        ['P0301'],
      );
    });

    test('同じコードが重複して返っても 1 件にまとめる', () {
      expect(
        ObdResponseParser.parseTroubleCodes('4302 0301 0301'),
        ['P0301'],
      );
    });
  });

  group('故障コードの説明', () {
    test('よくあるコードには日本語の説明がある', () {
      expect(obdTroubleCodeDescriptions['P0301'], '1番気筒の失火');
      expect(obdTroubleCodeDescriptions['P0420'], isNotNull);
    });

    test('未知のコードは説明を持たない（コードだけ表示する想定）', () {
      expect(obdTroubleCodeDescriptions['P1234'], isNull);
    });
  });
}
