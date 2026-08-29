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

  /// 記録されている件数。設定画面で「どれくらい溜まっているか」を見せるため。
  Future<int> countReadings(String vehicleId) async {
    final count = obdReadings.id.count();
    final row =
        await (selectOnly(obdReadings)
              ..addColumns([count])
              ..where(
                obdReadings.vehicleId.equals(vehicleId) &
                    obdReadings.deletedAt.isNull(),
              ))
            .getSingle();
    return row.read(count) ?? 0;
  }

  /// 最後に記録した日時。自動記録が動いているかの確認に使う。
  Future<DateTime?> lastRecordedAt(String vehicleId) async {
    final row =
        await (select(obdReadings)
              ..where(
                (t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.recordedAt,
                  mode: OrderingMode.desc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();
    return row?.recordedAt;
  }

  /// 保存期間を過ぎた計測値を消す。消した件数を返す。
  ///
  /// 自動記録は放っておくと際限なく増える。**論理削除ではなく実際に消す**のは、
  /// 生の計測値は同期や復元の対象として意味が薄く、行が残り続けると
  /// DBが太る一方だから。故障コードの履歴は別扱いで消さない。
  Future<int> purgeReadingsOlderThan(Duration retention) {
    final cutoff = DateTime.now().subtract(retention);
    return (delete(obdReadings)
          ..where((t) => t.recordedAt.isSmallerThanValue(cutoff)))
        .go();
  }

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
