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

  group('対応 PID の判定', () {
    // 0100 の応答は 4 バイトのビットマスク。最上位ビットが PID 0x01。
    // BE1FA813 = 1011_1110 0001_1111 1010_1000 0001_0011
    test('ビットマスクから対応 PID を取り出す', () {
      final supported = ObdResponseParser.parseSupportedPids(
        '4100BE1FA813',
        queryPid: 0x00,
      );

      // 0xBE の立っているビットは 1,3,4,5,6,7（2 は落ちている）。
      expect(supported.contains(0x01), isTrue);
      expect(supported.contains(0x02), isFalse);
      expect(supported.contains(0x03), isTrue);
      expect(supported.contains(0x07), isTrue);
      expect(supported.contains(0x08), isFalse);
    });

    test('問い合わせた範囲のぶんだけ番号がずれる', () {
      // 0120 の応答なら最上位ビットは PID 0x21。
      final supported = ObdResponseParser.parseSupportedPids(
        '412080000000',
        queryPid: 0x20,
      );
      expect(supported, {0x21});
    });

    test('最下位ビットは次の範囲があることを示す', () {
      // 0100 の 32 ビット目が立っていれば PID 0x20（=次の範囲の印）。
      final supported = ObdResponseParser.parseSupportedPids(
        '410000000001',
        queryPid: 0x00,
      );
      expect(supported, {0x20});
    });

    test('NO DATA のときは空を返す', () {
      expect(
        ObdResponseParser.parseSupportedPids('NO DATA', queryPid: 0x00),
        isEmpty,
      );
    });

    test('バイト数が足りない応答は空を返す', () {
      expect(
        ObdResponseParser.parseSupportedPids('4100BE1F', queryPid: 0x00),
        isEmpty,
      );
    });

    test('PID 番号から項目を引ける', () {
      expect(ObdPid.byNumber(0x0C), ObdPid.rpm);
      expect(ObdPid.byNumber(0xA6), ObdPid.odometer);
      // 定義していない番号は null。対応表に出てきても無視される。
      expect(ObdPid.byNumber(0x02), isNull);
    });
  });

  group('追加した項目の換算', () {
    test('燃料補正は 128 を中心にプラスマイナスで出る', () {
      // 128 = 補正なし
      expect(ObdPid.shortFuelTrim1.decode([128]), 0);
      // 上下に振れることを確かめる。式は (A-128)*100/128。
      expect(ObdPid.shortFuelTrim1.decode([192]), 50);
      expect(ObdPid.longFuelTrim1.decode([64]), -50);
    });

    test('制御モジュール電圧はミリボルトで来る', () {
      // 0x3200 = 12800 → 12.8V
      expect(ObdPid.moduleVoltage.decode([0x32, 0x00]), closeTo(12.8, 0.001));
    });

    test('点火時期は 64 を引いて進角・遅角を表す', () {
      expect(ObdPid.timingAdvance.decode([128]), 0);
      expect(ObdPid.timingAdvance.decode([148]), 10);
    });

    test('外気温と油温は -40℃ を 0 として送られる', () {
      expect(ObdPid.ambientTemp.decode([40]), 0);
      expect(ObdPid.oilTemp.decode([130]), 90);
    });

    test('燃料消費率は 20 で割る', () {
      expect(ObdPid.fuelRate.decode([0x00, 0x64]), closeTo(5.0, 0.001));
    });

    test('自動記録の対象は計器の項目をすべて含む', () {
      // 記録だけ項目が抜けていると、後から見返したときに穴になる。
      for (final pid in ObdPid.liveGauges) {
        expect(ObdPid.logged, contains(pid));
      }
    });
  });
}
