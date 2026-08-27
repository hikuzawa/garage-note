import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/fuel_repository.dart';
import 'package:garage_note/data/repositories/vehicle_repository.dart';
import 'package:garage_note/services/csv_export_service.dart';

/// CSV の中身の検証。
///
/// 表計算ソフトで開いたときに壊れないことが本題なので、
/// **区切りとエスケープ**を重点的に見る。
void main() {
  late AppDatabase db;
  late CsvExportService csv;
  late String vehicleId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    csv = CsvExportService(db);
    vehicleId = await VehicleRepository(db).create(
      VehiclesCompanion.insert(name: '通勤号', kind: VehicleKind.car),
      now: DateTime(2026, 1, 1),
    );
  });

  tearDown(() => db.close());

  Future<void> addFuel({
    required DateTime at,
    required double odo,
    required double volume,
    int? cost,
    String? station,
    String? note,
  }) => FuelRepository(db).create(
    FuelRecordsCompanion.insert(
      vehicleId: vehicleId,
      filledAt: at,
      odometerKm: odo,
      volume: volume,
      totalCost: Value(cost),
      stationName: Value(station),
      note: Value(note),
    ),
  );

  List<String> lines(String csvText) =>
      csvText.split('\n').where((l) => l.trim().isNotEmpty).toList();

  group('給油記録の CSV', () {
    test('ヘッダと明細が出る', () async {
      await addFuel(
        at: DateTime(2026, 8, 1, 10, 30),
        odo: 12345,
        volume: 40,
        cost: 6000,
        station: 'ENEOS 中央店',
      );

      final out = await csv.buildCsv(CsvExportKind.fuel);
      final rows = lines(out);

      expect(rows.first, startsWith('車両,給油日,走行距離(km)'));
      expect(rows, hasLength(2));
      expect(rows[1], contains('通勤号'));
      expect(rows[1], contains('2026/08/01 10:30'));
      expect(rows[1], contains('12345'));
      expect(rows[1], contains('ENEOS 中央店'));
    });

    test('カンマを含む値はクォートで囲む', () async {
      // これを誤ると列がずれて表が壊れる。
      await addFuel(
        at: DateTime(2026, 8, 2),
        odo: 100,
        volume: 30,
        note: '高速道路,往路で給油',
      );

      final out = await csv.buildCsv(CsvExportKind.fuel);
      expect(out, contains('"高速道路,往路で給油"'));
    });

    test('引用符を含む値は二重にしてエスケープする', () async {
      await addFuel(
        at: DateTime(2026, 8, 3),
        odo: 200,
        volume: 30,
        note: '店員に"満タンで"と伝えた',
      );

      final out = await csv.buildCsv(CsvExportKind.fuel);
      expect(out, contains('"店員に""満タンで""と伝えた"'));
    });

    test('改行を含むメモでも行が分断されない', () async {
      await addFuel(
        at: DateTime(2026, 8, 4),
        odo: 300,
        volume: 30,
        note: '1行目\n2行目',
      );

      final out = await csv.buildCsv(CsvExportKind.fuel);
      // クォートで囲まれていれば、CSV としては1レコードのまま。
      expect(out, contains('"1行目\n2行目"'));
    });

    test('満タンかどうかは 0/1 ではなく記号で出る', () async {
      await addFuel(at: DateTime(2026, 8, 5), odo: 400, volume: 30);

      final out = await csv.buildCsv(CsvExportKind.fuel);
      final row = lines(out)[1];
      expect(row, contains('〇'), reason: '満タン列が 0/1 のまま出ている');
      expect(row, isNot(contains(',1,')));
    });

    test('未入力の項目は空欄になる', () async {
      await addFuel(at: DateTime(2026, 8, 6), odo: 500, volume: 30);

      final out = await csv.buildCsv(CsvExportKind.fuel);
      // 単価も金額も入れていないので連続した空欄ができる。
      expect(lines(out)[1], contains(',,'));
    });

    test('記録が無ければヘッダだけになる', () async {
      final out = await csv.buildCsv(CsvExportKind.fuel);
      expect(lines(out), hasLength(1));
    });
  });

  group('その他の費用の CSV', () {
    test('区分が日本語のラベルで出る', () async {
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              vehicleId: vehicleId,
              category: ExpenseCategory.carWash,
              spentAt: DateTime(2026, 8, 10),
              amount: 1200,
              title: '洗車',
            ),
          );

      final out = await csv.buildCsv(CsvExportKind.expense);
      // enum 名 `carWash` がそのまま出ると読み手に伝わらない。
      expect(out, contains('洗車'));
      expect(out, isNot(contains('carWash')));
    });
  });

  group('車両での絞り込み', () {
    test('指定した車両の記録だけ出る', () async {
      final other = await VehicleRepository(db).create(
        VehiclesCompanion.insert(name: '週末号', kind: VehicleKind.car),
        now: DateTime(2026, 1, 1),
      );
      await addFuel(at: DateTime(2026, 8, 1), odo: 100, volume: 30);
      await FuelRepository(db).create(
        FuelRecordsCompanion.insert(
          vehicleId: other,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 200,
          volume: 20,
        ),
      );

      final out = await csv.buildCsv(CsvExportKind.fuel, vehicleId: vehicleId);
      expect(out, contains('通勤号'));
      expect(out, isNot(contains('週末号')));
    });
  });

  group('削除した記録の扱い', () {
    test('論理削除した記録は書き出さない', () async {
      await addFuel(at: DateTime(2026, 8, 1), odo: 100, volume: 30);
      final record = (await db.select(db.fuelRecords).get()).single;
      await FuelRepository(db).delete(record.id);

      final out = await csv.buildCsv(CsvExportKind.fuel);
      expect(lines(out), hasLength(1), reason: '削除済みの記録が出ている');
    });
  });
}
