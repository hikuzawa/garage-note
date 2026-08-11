import 'package:drift/drift.dart';

import '../database.dart';

part 'odometer_dao.g.dart';

@DriftAccessor(tables: [OdometerReadings])
class OdometerDao extends DatabaseAccessor<AppDatabase>
    with _$OdometerDaoMixin {
  OdometerDao(super.db);

  Future<List<OdometerReading>> getByVehicle(String vehicleId) =>
      (select(odometerReadings)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.recordedAt)]))
          .get();

  Stream<List<OdometerReading>> watchByVehicle(String vehicleId) =>
      (select(odometerReadings)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.recordedAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  /// 走行ペース推定用。指定日以降の記録を古い順で返す。
  Future<List<OdometerReading>> getSince(String vehicleId, DateTime from) =>
      (select(odometerReadings)
            ..where(
              (t) =>
                  t.vehicleId.equals(vehicleId) &
                  t.deletedAt.isNull() &
                  t.recordedAt.isBiggerOrEqualValue(from),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.recordedAt)]))
          .get();

  /// 期間内の走行距離（最大値 − 最小値）。記録が2件未満なら null。
  Future<double?> distanceInRange(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) async {
    final minOdo = odometerReadings.odometerKm.min();
    final maxOdo = odometerReadings.odometerKm.max();
    final count = odometerReadings.id.count();
    final row =
        await (selectOnly(odometerReadings)
              ..addColumns([minOdo, maxOdo, count])
              ..where(
                odometerReadings.vehicleId.equals(vehicleId) &
                    odometerReadings.deletedAt.isNull() &
                    odometerReadings.recordedAt.isBiggerOrEqualValue(from) &
                    odometerReadings.recordedAt.isSmallerOrEqualValue(to),
              ))
            .getSingle();
    if ((row.read(count) ?? 0) < 2) return null;
    final min = row.read(minOdo);
    final max = row.read(maxOdo);
    if (min == null || max == null) return null;
    return max - min;
  }

  Future<void> insertReading(OdometerReadingsCompanion entry) =>
      into(odometerReadings).insert(entry);

  /// 給油・整備の記録に紐づくオドメーター記録を作り直す。
  ///
  /// 元レコードの編集で走行距離が変わることがあるため、
  /// 「消してから入れ直す」方式にして整合性を単純に保つ。
  Future<void> syncFromSource({
    required String vehicleId,
    required OdometerSource source,
    required String sourceRecordId,
    required DateTime recordedAt,
    required double odometerKm,
  }) async {
    await deleteBySource(source, sourceRecordId);
    await insertReading(
      OdometerReadingsCompanion.insert(
        vehicleId: vehicleId,
        recordedAt: recordedAt,
        odometerKm: odometerKm,
        source: source,
        sourceRecordId: Value(sourceRecordId),
      ),
    );
  }

  Future<void> deleteBySource(OdometerSource source, String sourceRecordId) =>
      (delete(odometerReadings)..where(
            (t) =>
                t.source.equalsValue(source) &
                t.sourceRecordId.equals(sourceRecordId),
          ))
          .go();

  Future<void> softDelete(String id) =>
      (update(odometerReadings)..where((t) => t.id.equals(id))).write(
        OdometerReadingsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
}
