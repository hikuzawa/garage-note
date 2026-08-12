import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/services/shakensho_qr_parser.dart';

/// 国土交通省の項目定義に基づいて組み立てたテストデータ。
///
/// **実物の車検証では未検証。** 実機で読み取ったら、その生データを
/// ここに追加してテストケースにすること。
void main() {
  /// 二次元コード２：
  /// バージョン / 登録番号(12) / 標板区分 / 車台番号 / 原動機型式 / 帳票種別
  String code2({
    String plate = '尾張小牧５００や１０００',
    String vin = 'DE3FS-123456',
    String engine = 'ZJ',
  }) => ['2', plate, '1', vin, engine, '1'].join('/');

  /// 二次元コード３：全21フィールド。
  String code3({
    String designation = '123450234',
    String expiryFront = '999999',
    String expiryApp = '280415',
    String expiryRecord = '999999',
    String firstRegistration = '0904',
    String model = 'DBA-DE3FS',
    String fuel = '01',
  }) => [
    '2', // 1 バージョン情報
    '120', // 2 車台番号打刻位置
    designation, // 3 型式指定番号・類別区分番号
    expiryFront, // 4 満了日（電子車検証券面。仕様上つねに999999）
    expiryApp, // 5 満了日（閲覧アプリ表示）
    expiryRecord, // 6 満了日（記録事項）
    firstRegistration, // 7 初度登録年月
    model, // 8 型式
    '-  ', '-  ', '-  ', '-  ', // 9-12 軸重
    '10', // 13 騒音規制
    '100', // 14 近接排気騒音規制値
    '2', // 15 駆動方式
    '0', // 16 オパシメータ
    'A', // 17 NOx・PM測定モード
    '1234', // 18 NOx値
    '12345', // 19 PM値
    '090401', // 20 保安基準適用年月日
    fuel, // 21 燃料の種類コード
  ].join('/');

  group('二次元コード２', () {
    test('ナンバー・車台番号・原動機型式を読み取る', () {
      final result = ShakenshoQrParser.parseJoined(code2())!;

      expect(result.plateRegion, '尾張小牧');
      expect(result.plateClass, '５００');
      expect(result.plateKana, 'や');
      expect(result.plateNumber, '１０００');
      expect(result.vin, 'DE3FS-123456');
      expect(result.engineModel, 'ZJ');
    });

    test('全角ブランクのパディングを取り除く', () {
      // 「品川△△５５△や△△９９」（△は全角ブランク）
      final result = ShakenshoQrParser.parseJoined(
        code2(plate: '品川　　５５　や　　９９'),
      )!;

      expect(result.plateRegion, '品川');
      expect(result.plateClass, '５５');
      expect(result.plateNumber, '９９');
    });

    test('表示用のナンバーを組み立てる', () {
      final result = ShakenshoQrParser.parseJoined(code2())!;
      expect(result.plate, '尾張小牧 ５００ や １０００');
    });
  });

  group('二次元コード３', () {
    test('型式・型式指定番号・初度登録年月を読み取る', () {
      final result = ShakenshoQrParser.parseJoined(code3())!;

      expect(result.modelCode, 'DBA-DE3FS');
      expect(result.modelDesignationNumber, '12345');
      expect(result.categoryClassificationNumber, '0234');
      expect(result.designationNumber, '12345-0234');
      expect(result.firstRegistrationYearMonth, DateTime(2009, 4));
      expect(result.fuelTypeCode, '01');
    });

    test('券面の満了日は999999固定なので、実値が入っている欄を採用する', () {
      final result = ShakenshoQrParser.parseJoined(code3())!;

      // 4番目(券面)は999999、5番目(閲覧アプリ)に実値が入っている。
      expect(result.inspectionExpiryDate, DateTime(2028, 4, 15));
    });

    test('満了日がどこにも入っていなければ null', () {
      final result = ShakenshoQrParser.parseJoined(
        code3(expiryFront: '999999', expiryApp: '999999', expiryRecord: '999999'),
      )!;

      // 電子車検証の券面だけを読んだ場合がこれにあたる。
      expect(result.inspectionExpiryDate, isNull);
    });

    test('初度登録年月が未設定なら null', () {
      final result = ShakenshoQrParser.parseJoined(
        code3(firstRegistration: '9999'),
      )!;

      expect(result.firstRegistrationYearMonth, isNull);
    });

    test('一般車は型式指定番号が設定されない', () {
      final result = ShakenshoQrParser.parseJoined(code3(designation: '-'))!;

      expect(result.modelDesignationNumber, isNull);
      expect(result.designationNumber, isNull);
    });
  });

  group('分割QRの連結', () {
    test('順序どおりの断片を連結して読める', () {
      final whole = code3();
      final mid = whole.length ~/ 3;
      final fragments = [
        whole.substring(0, mid),
        whole.substring(mid, mid * 2),
        whole.substring(mid * 2),
      ];

      final result = ShakenshoQrParser.parseFragments(fragments)!;
      expect(result.modelCode, 'DBA-DE3FS');
    });

    test('順序がばらばらでも正しい並びを見つける', () {
      // 読み取りライブラリが分割順を渡してくれない場合を想定。
      final whole = code3();
      final mid = whole.length ~/ 3;
      final fragments = [
        whole.substring(mid * 2),
        whole.substring(0, mid),
        whole.substring(mid, mid * 2),
      ];

      final result = ShakenshoQrParser.parseFragments(fragments)!;
      expect(result.modelCode, 'DBA-DE3FS');
      expect(result.firstRegistrationYearMonth, DateTime(2009, 4));
    });

    test('2分割のコード2も並び替えて読める', () {
      final whole = code2();
      final mid = whole.length ~/ 2;
      final fragments = [whole.substring(mid), whole.substring(0, mid)];

      final result = ShakenshoQrParser.parseFragments(fragments)!;
      expect(result.vin, 'DE3FS-123456');
    });

    test('断片が1つだけでも扱える', () {
      final result = ShakenshoQrParser.parseFragments([code2()])!;
      expect(result.vin, 'DE3FS-123456');
    });
  });

  group('関係のないQRを弾く', () {
    test('URLは解釈しない', () {
      expect(
        ShakenshoQrParser.parseJoined('https://example.com/foo/bar'),
        isNull,
      );
    });

    test('バージョン情報が2でなければ解釈しない', () {
      expect(ShakenshoQrParser.parseJoined('9/abc/def/ghi/jkl/mno'), isNull);
    });

    test('フィールド数が足りなければ解釈しない', () {
      expect(ShakenshoQrParser.parseJoined('2/abc'), isNull);
    });

    test('空文字を渡しても落ちない', () {
      expect(ShakenshoQrParser.parseJoined(''), isNull);
      expect(ShakenshoQrParser.parseFragments([]), isNull);
    });
  });

  group('2つのコードの統合', () {
    test('コード2とコード3を合わせると全項目が埋まる', () {
      final a = ShakenshoQrParser.parseJoined(code2())!;
      final b = ShakenshoQrParser.parseJoined(code3())!;
      final merged = a.merge(b);

      expect(merged.plateRegion, '尾張小牧');
      expect(merged.vin, 'DE3FS-123456');
      expect(merged.modelCode, 'DBA-DE3FS');
      expect(merged.firstRegistrationYearMonth, DateTime(2009, 4));
      expect(merged.inspectionExpiryDate, DateTime(2028, 4, 15));
    });

    test('統合しても既にある値は消えない', () {
      final a = ShakenshoQrParser.parseJoined(code2())!;
      const empty = ShakenshoScanResult();

      expect(a.merge(empty).vin, 'DE3FS-123456');
    });
  });

  group('燃料コードの対応', () {
    test('主要なコードをアプリの燃料種別に変換する', () {
      expect(fuelTypeNameFromCode('01'), 'regular');
      expect(fuelTypeNameFromCode('02'), 'diesel');
      expect(fuelTypeNameFromCode('05'), 'ev');
      expect(fuelTypeNameFromCode('14'), 'regular');
      expect(fuelTypeNameFromCode('99'), 'other');
      expect(fuelTypeNameFromCode(null), isNull);
    });
  });
}
