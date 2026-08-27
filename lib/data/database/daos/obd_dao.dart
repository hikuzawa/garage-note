import 'package:drift/drift.dart';

import '../database.dart';

part 'obd_dao.g.dart';

@DriftAccessor(tables: [ObdReadings, ObdTroubleCodes])
class ObdDao extends DatabaseAccessor<AppDatabase> with _$ObdDaoMixin {
  ObdDao(super.db);

  Stream<List<ObdReading>> watchReadings(String vehicleId, {int limit = 200}) =>
      (select(obdReadings)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.recordedAt,
                mode: OrderingMode.desc,
              ),
            ])
            ..limit(limit))
          .watch();

  Future<void> insertReadings(List<ObdReadingsCompanion> entries) =>
      batch((b) => b.insertAll(obdReadings, entries));

  /// 未消去の故障コード。警告灯が点いている状態に相当する。
  Stream<List<ObdTroubleCode>> watchActiveCodes(String vehicleId) =>
      (select(obdTroubleCodes)
            ..where(
              (t) =>
                  t.vehicleId.equals(vehicleId) &
                  t.deletedAt.isNull() &
                  t.clearedAt.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.detectedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  Stream<List<ObdTroubleCode>> watchAllCodes(String vehicleId) =>
      (select(obdTroubleCodes)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.detectedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  /// 読み取った故障コードを記録する。
  ///
  /// 同じコードが未消去のまま残っているなら二重に積まない。
  /// 読み取りのたびに行が増えると履歴が使い物にならなくなるため。
  Future<void> recordCodes(
    String vehicleId,
    List<({String code, String? description})> codes,
  ) async {
    final now = DateTime.now();
    final active = await (select(obdTroubleCodes)..where(
          (t) =>
              t.vehicleId.equals(vehicleId) &
              t.deletedAt.isNull() &
              t.clearedAt.isNull(),
        ))
        .get();
    final known = active.map((e) => e.code).toSet();

    final fresh = codes
        .where((c) => !known.contains(c.code))
        .map(
          (c) => ObdTroubleCodesCompanion.insert(
            vehicleId: vehicleId,
            code: c.code,
            description: Value(c.description),
            detectedAt: now,
          ),
        )
        .toList();

    if (fresh.isNotEmpty) {
      await batch((b) => b.insertAll(obdTroubleCodes, fresh));
    }
  }

  /// 車側のコードを消去したときに呼ぶ。履歴としては残す。
  Future<void> markAllCleared(String vehicleId) =>
      (update(obdTroubleCodes)..where(
            (t) =>
                t.vehicleId.equals(vehicleId) &
                t.deletedAt.isNull() &
                t.clearedAt.isNull(),
          ))
          .write(
            ObdTroubleCodesCompanion(
              clearedAt: Value(DateTime.now()),
              updatedAt: Value(DateTime.now()),
            ),
          );
}
