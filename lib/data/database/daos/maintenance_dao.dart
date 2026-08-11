import 'package:drift/drift.dart';

import '../database.dart';

part 'maintenance_dao.g.dart';

@DriftAccessor(tables: [MaintenanceItems, MaintenanceRecords])
class MaintenanceDao extends DatabaseAccessor<AppDatabase>
    with _$MaintenanceDaoMixin {
  MaintenanceDao(super.db);

  // --- 消耗品 ---------------------------------------------------------------

  Stream<List<MaintenanceItem>> watchItems(
    String vehicleId, {
    bool onlyEnabled = true,
  }) {
    final query = select(maintenanceItems)
      ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);
    if (onlyEnabled) {
      query.where((t) => t.isEnabled.equals(true));
    }
    return query.watch();
  }

  Future<List<MaintenanceItem>> getItems(
    String vehicleId, {
    bool onlyEnabled = true,
  }) {
    final query = select(maintenanceItems)
      ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);
    if (onlyEnabled) {
      query.where((t) => t.isEnabled.equals(true));
    }
    return query.get();
  }

  Future<MaintenanceItem?> getItem(String id) =>
      (select(maintenanceItems)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<void> insertItem(MaintenanceItemsCompanion entry) =>
      into(maintenanceItems).insert(entry);

  Future<void> insertItems(List<MaintenanceItemsCompanion> entries) =>
      batch((b) => b.insertAll(maintenanceItems, entries));

  Future<void> updateItem(String id, MaintenanceItemsCompanion entry) =>
      (update(maintenanceItems)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDeleteItem(String id) => updateItem(
    id,
    MaintenanceItemsCompanion(deletedAt: Value(DateTime.now())),
  );

  /// 「交換した」操作。最終交換の日付と走行距離を更新する。
  Future<void> markReplaced({
    required String itemId,
    required DateTime date,
    required double odometerKm,
  }) => updateItem(
    itemId,
    MaintenanceItemsCompanion(
      lastReplacedDate: Value(date),
      lastReplacedOdometerKm: Value(odometerKm),
    ),
  );

  // --- 整備記録 -------------------------------------------------------------

  Stream<List<MaintenanceRecord>> watchRecords(String vehicleId) =>
      (select(maintenanceRecords)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.performedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  /// 特定の消耗品の交換履歴。
  Stream<List<MaintenanceRecord>> watchRecordsForItem(String itemId) =>
      (select(maintenanceRecords)
            ..where(
              (t) => t.maintenanceItemId.equals(itemId) & t.deletedAt.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.performedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  Future<MaintenanceRecord?> getRecord(String id) =>
      (select(maintenanceRecords)..where((t) => t.id.equals(id)))
          .getSingleOrNull();

  Future<void> insertRecord(MaintenanceRecordsCompanion entry) =>
      into(maintenanceRecords).insert(entry);

  Future<void> updateRecord(String id, MaintenanceRecordsCompanion entry) =>
      (update(maintenanceRecords)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDeleteRecord(String id) => updateRecord(
    id,
    MaintenanceRecordsCompanion(deletedAt: Value(DateTime.now())),
  );

  /// 消耗品の「最後の交換記録」を整備記録から引き直す。
  ///
  /// 記録を削除・修正したときに、消耗品側の最終交換情報を実態に合わせるために使う。
  Future<MaintenanceRecord?> latestRecordForItem(String itemId) =>
      (select(maintenanceRecords)
            ..where(
              (t) => t.maintenanceItemId.equals(itemId) & t.deletedAt.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.performedAt,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(1))
          .getSingleOrNull();
}
