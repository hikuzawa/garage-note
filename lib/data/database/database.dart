import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

// 生成される database.g.dart は part ファイルなので、この library の
// import しか見えない。enum を使う列があるため、ここで取り込んでおく。
import '../../domain/models/enums.dart';
import 'daos/expense_dao.dart';
import 'daos/fuel_dao.dart';
import 'daos/legal_event_dao.dart';
import 'daos/maintenance_dao.dart';
import 'daos/obd_dao.dart';
import 'daos/odometer_dao.dart';
import 'daos/part_preset_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/vehicle_dao.dart';
import 'tables.dart';

export '../../domain/models/enums.dart';
export 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Vehicles,
    VehiclePartSpecs,
    OdometerReadings,
    FuelRecords,
    MaintenanceItems,
    MaintenanceRecords,
    PartPresets,
    LegalEvents,
    Expenses,
    ObdReadings,
    ObdTroubleCodes,
    AppSettings,
  ],
  daos: [
    VehicleDao,
    OdometerDao,
    FuelDao,
    MaintenanceDao,
    PartPresetDao,
    LegalEventDao,
    ExpenseDao,
    ObdDao,
    SettingsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  /// テスト用。インメモリの DB を渡して使う。
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // v1 は App Store で公開済み。既存ユーザーの端末には v1 の DB が
    // あるので、**テーブルを作り直さず追加だけする**。
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(obdReadings);
        await m.createTable(obdTroubleCodes);
      }
    },
    beforeOpen: (details) async {
      // 外部キー制約は接続ごとに明示的に有効化する必要がある。
      // これを忘れると onDelete: cascade が効かない。
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

QueryExecutor _open() => driftDatabase(
  name: 'garage_note',
  web: DriftWebOptions(
    sqlite3Wasm: Uri.parse('sqlite3.wasm'),
    driftWorker: Uri.parse('drift_worker.js'),
  ),
);
