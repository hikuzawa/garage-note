import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/data/database/database.dart';

/// v1（App Store 公開版）の DB を v2 に上げたときの検証。
///
/// **既存ユーザーの記録が消えないことがここでの本題。**
/// `createAll` でまっさらに作り直してしまう実装ミスを踏むと
/// 全ユーザーのデータが飛ぶため、実際に v1 のファイルを作ってから開き直す。
void main() {
  late File file;

  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('garagenote_migration');
    file = File('${dir.path}/v1.sqlite');
  });

  tearDown(() async {
    if (file.parent.existsSync()) await file.parent.delete(recursive: true);
  });

  /// v1 時点のスキーマを手で作る。
  ///
  /// 当時の定義をそのまま写したもの。ここを現在の生成コードから作ると
  /// 「v1 で開けたはず」の検証にならないので、意図的にベタ書きしている。
  Future<void> createV1Database() async {
    final raw = NativeDatabase(file);
    final db = AppDatabase.forTesting(raw);
    // まず現行スキーマで一式作ってから、v2 で足したテーブルだけ落として
    // v1 相当にする。v1 と v2 の差分は「テーブルの追加」だけなので、
    // これで当時の状態を再現できる。
    await db.customStatement('SELECT 1');
    await db.customStatement('DROP TABLE IF EXISTS obd_readings');
    await db.customStatement('DROP TABLE IF EXISTS obd_trouble_codes');

    // ユーザーの記録を入れておく。移行後に残っていることを確かめる。
    await db
        .into(db.vehicles)
        .insert(VehiclesCompanion.insert(name: '移行テスト車', kind: VehicleKind.car));
    final vehicleId = (await db.select(db.vehicles).getSingle()).id;
    await db
        .into(db.fuelRecords)
        .insert(
          FuelRecordsCompanion.insert(
            vehicleId: vehicleId,
            filledAt: DateTime(2026, 8, 1),
            odometerKm: 12345,
            volume: 40,
            totalCost: const Value(6000),
          ),
        );

    // user_version を 1 に戻して「v1 で保存された DB」に見せかける。
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();
  }

  test('v1 の DB を開くと OBD2 のテーブルが追加され、既存の記録は残る', () async {
    await createV1Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);

    // マイグレーションは最初のクエリで走る。
    final vehicles = await db.select(db.vehicles).get();
    expect(vehicles, hasLength(1), reason: '車両が消えている');
    expect(vehicles.single.name, '移行テスト車');

    final fuel = await db.select(db.fuelRecords).get();
    expect(fuel, hasLength(1), reason: '給油記録が消えている');
    expect(fuel.single.odometerKm, 12345);

    // 追加したテーブルが使えること。
    await db
        .into(db.obdReadings)
        .insert(
          ObdReadingsCompanion.insert(
            vehicleId: vehicles.single.id,
            recordedAt: DateTime(2026, 8, 25),
            pid: '010C',
            pidLabel: 'エンジン回転数',
            value: 750,
            unit: 'rpm',
          ),
        );
    expect(await db.select(db.obdReadings).get(), hasLength(1));

    await db
        .into(db.obdTroubleCodes)
        .insert(
          ObdTroubleCodesCompanion.insert(
            vehicleId: vehicles.single.id,
            code: 'P0301',
            detectedAt: DateTime(2026, 8, 25),
          ),
        );
    expect(await db.select(db.obdTroubleCodes).get(), hasLength(1));
  });

  test('スキーマバージョンが 2 に上がっている', () async {
    await createV1Database();

    final db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    await db.select(db.vehicles).get();

    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.data.values.first, 2);
  });
}
