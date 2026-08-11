import 'package:drift/drift.dart';

import '../database.dart';

part 'vehicle_dao.g.dart';

@DriftAccessor(tables: [Vehicles, VehiclePartSpecs])
class VehicleDao extends DatabaseAccessor<AppDatabase> with _$VehicleDaoMixin {
  VehicleDao(super.db);

  Stream<List<Vehicle>> watchAll({bool includeArchived = false}) {
    final query = select(vehicles)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.sortOrder),
        (t) => OrderingTerm(expression: t.createdAt),
      ]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    return query.watch();
  }

  Future<List<Vehicle>> getAll({bool includeArchived = false}) {
    final query = select(vehicles)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);
    if (!includeArchived) {
      query.where((t) => t.isArchived.equals(false));
    }
    return query.get();
  }

  Stream<Vehicle?> watchById(String id) =>
      (select(vehicles)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull())
            ..limit(1))
          .watchSingleOrNull();

  Future<Vehicle?> getById(String id) =>
      (select(vehicles)
            ..where((t) => t.id.equals(id) & t.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

  Future<int> countAll() async {
    final count = vehicles.id.count();
    final row = await (selectOnly(vehicles)
          ..addColumns([count])
          ..where(vehicles.deletedAt.isNull()))
        .getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> insertVehicle(VehiclesCompanion entry) =>
      into(vehicles).insert(entry);

  Future<void> updateVehicle(String id, VehiclesCompanion entry) =>
      (update(vehicles)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  /// 論理削除。物理削除しないのは、将来の同期で削除を伝えるため。
  Future<void> softDelete(String id) => updateVehicle(
    id,
    VehiclesCompanion(deletedAt: Value(DateTime.now())),
  );

  /// 設定画面からの完全削除。関連レコードは外部キーの cascade で消える。
  Future<void> hardDelete(String id) =>
      (delete(vehicles)..where((t) => t.id.equals(id))).go();

  /// オドメーターのキャッシュ値を更新する。
  ///
  /// 走行距離は基本的に増える一方なので、既存値より小さい値では上書きしない。
  /// （過去の記録を後から追加したときに現在値が巻き戻るのを防ぐ）
  Future<void> bumpCurrentOdometer(String id, double odometerKm) async {
    final vehicle = await getById(id);
    if (vehicle == null || vehicle.currentOdometerKm >= odometerKm) return;
    await updateVehicle(
      id,
      VehiclesCompanion(currentOdometerKm: Value(odometerKm)),
    );
  }

  /// 記録の削除・修正後に、実際のオドメーター履歴から現在値を引き直す。
  Future<void> recalculateCurrentOdometer(String id) async {
    final maxOdo = db.odometerReadings.odometerKm.max();
    final row =
        await (selectOnly(db.odometerReadings)
              ..addColumns([maxOdo])
              ..where(
                db.odometerReadings.vehicleId.equals(id) &
                    db.odometerReadings.deletedAt.isNull(),
              ))
            .getSingle();
    await updateVehicle(
      id,
      VehiclesCompanion(currentOdometerKm: Value(row.read(maxOdo) ?? 0)),
    );
  }

  Future<void> reorder(List<String> orderedIds) async {
    await batch((b) {
      for (var i = 0; i < orderedIds.length; i++) {
        b.update(
          vehicles,
          VehiclesCompanion(
            sortOrder: Value(i),
            updatedAt: Value(DateTime.now()),
          ),
          where: (t) => t.id.equals(orderedIds[i]),
        );
      }
    });
  }

  // --- パーツ適合情報 -------------------------------------------------------

  Stream<VehiclePartSpec?> watchPartSpec(String vehicleId) =>
      (select(vehiclePartSpecs)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..limit(1))
          .watchSingleOrNull();

  Future<VehiclePartSpec?> getPartSpec(String vehicleId) =>
      (select(vehiclePartSpecs)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

  /// 適合情報は車両と 1:1。存在すれば更新、なければ挿入する。
  Future<void> upsertPartSpec(
    String vehicleId,
    VehiclePartSpecsCompanion entry,
  ) async {
    final existing = await getPartSpec(vehicleId);
    if (existing == null) {
      await into(vehiclePartSpecs).insert(
        entry.copyWith(vehicleId: Value(vehicleId)),
      );
    } else {
      await (update(vehiclePartSpecs)..where((t) => t.id.equals(existing.id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));
    }
  }
}
