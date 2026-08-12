import 'package:drift/drift.dart';

import '../database.dart';

part 'part_preset_dao.g.dart';

@DriftAccessor(tables: [PartPresets])
class PartPresetDao extends DatabaseAccessor<AppDatabase>
    with _$PartPresetDaoMixin {
  PartPresetDao(super.db);

  /// 第一候補を先頭に、それ以外は並び順で返す。
  Stream<List<PartPreset>> watchForItem(String maintenanceItemId) =>
      (select(partPresets)
            ..where(
              (t) =>
                  t.maintenanceItemId.equals(maintenanceItemId) &
                  t.deletedAt.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.isPreferred,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.sortOrder),
              (t) => OrderingTerm(expression: t.createdAt),
            ]))
          .watch();

  Future<List<PartPreset>> getForItem(String maintenanceItemId) =>
      (select(partPresets)
            ..where(
              (t) =>
                  t.maintenanceItemId.equals(maintenanceItemId) &
                  t.deletedAt.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.isPreferred,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.sortOrder),
            ]))
          .get();

  /// 車両に紐づく全件。一覧画面で「登録済みの部品」をまとめて見るのに使う。
  Stream<List<PartPreset>> watchForVehicle(String vehicleId) =>
      (select(partPresets)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.isPreferred,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.createdAt),
            ]))
          .watch();

  Future<PartPreset?> getById(String id) =>
      (select(partPresets)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertPreset(PartPresetsCompanion entry) =>
      into(partPresets).insert(entry);

  Future<void> updatePreset(String id, PartPresetsCompanion entry) =>
      (update(partPresets)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDelete(String id) => updatePreset(
    id,
    PartPresetsCompanion(deletedAt: Value(DateTime.now())),
  );

  /// 第一候補は消耗品ごとに1つだけにする。
  ///
  /// 複数が第一候補になっていると「どれを買うか」の答えにならない。
  Future<void> setPreferred({
    required String id,
    required String maintenanceItemId,
  }) async {
    await batch((b) {
      b.update(
        partPresets,
        PartPresetsCompanion(
          isPreferred: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
        where: (t) => t.maintenanceItemId.equals(maintenanceItemId),
      );
      b.update(
        partPresets,
        PartPresetsCompanion(
          isPreferred: const Value(true),
          updatedAt: Value(DateTime.now()),
        ),
        where: (t) => t.id.equals(id),
      );
    });
  }
}
