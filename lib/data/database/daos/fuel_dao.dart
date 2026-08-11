import 'package:drift/drift.dart';

import '../database.dart';

part 'fuel_dao.g.dart';

@DriftAccessor(tables: [FuelRecords])
class FuelDao extends DatabaseAccessor<AppDatabase> with _$FuelDaoMixin {
  FuelDao(super.db);

  /// 燃費計算用。**オドメーターの昇順**で返す。
  ///
  /// 日時ではなく走行距離で並べるのは、同日に複数回給油したときや
  /// 過去分を後から入力したときに、区間の前後関係が崩れないようにするため。
  Future<List<FuelRecord>> getByVehicleAscending(String vehicleId) =>
      (select(fuelRecords)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.odometerKm),
              (t) => OrderingTerm(expression: t.filledAt),
            ]))
          .get();

  Stream<List<FuelRecord>> watchByVehicleAscending(String vehicleId) =>
      (select(fuelRecords)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.odometerKm),
              (t) => OrderingTerm(expression: t.filledAt),
            ]))
          .watch();

  Future<FuelRecord?> getById(String id) =>
      (select(fuelRecords)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// 入力フォームの初期値・妥当性チェック用に、直近の1件を返す。
  Future<FuelRecord?> getLatest(String vehicleId) =>
      (select(fuelRecords)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.odometerKm,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(1))
          .getSingleOrNull();

  Future<void> insertRecord(FuelRecordsCompanion entry) =>
      into(fuelRecords).insert(entry);

  Future<void> updateRecord(String id, FuelRecordsCompanion entry) =>
      (update(fuelRecords)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDelete(String id) => updateRecord(
    id,
    FuelRecordsCompanion(deletedAt: Value(DateTime.now())),
  );

  /// 直近のスタンド名（入力サジェスト用）。
  Future<List<String>> recentStationNames(String vehicleId, {int limit = 8}) async {
    final rows =
        await (selectOnly(fuelRecords, distinct: true)
              ..addColumns([fuelRecords.stationName])
              ..where(
                fuelRecords.vehicleId.equals(vehicleId) &
                    fuelRecords.deletedAt.isNull() &
                    fuelRecords.stationName.isNotNull(),
              )
              ..orderBy([
                OrderingTerm(
                  expression: fuelRecords.filledAt,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(limit))
            .get();
    return rows
        .map((r) => r.read(fuelRecords.stationName))
        .whereType<String>()
        .toList();
  }
}
