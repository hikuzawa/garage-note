import 'package:drift/drift.dart';

import '../database.dart';

part 'legal_event_dao.g.dart';

@DriftAccessor(tables: [LegalEvents])
class LegalEventDao extends DatabaseAccessor<AppDatabase>
    with _$LegalEventDaoMixin {
  LegalEventDao(super.db);

  Stream<List<LegalEvent>> watchByVehicle(
    String vehicleId, {
    bool onlyEnabled = true,
  }) {
    final query = select(legalEvents)
      ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
      ..orderBy([
        // 期限未設定のものは末尾に置く。
        (t) => OrderingTerm(expression: t.dueDate.isNull()),
        (t) => OrderingTerm(expression: t.dueDate),
      ]);
    if (onlyEnabled) {
      query.where((t) => t.isEnabled.equals(true));
    }
    return query.watch();
  }

  Future<List<LegalEvent>> getByVehicle(
    String vehicleId, {
    bool onlyEnabled = true,
  }) {
    final query = select(legalEvents)
      ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm(expression: t.dueDate)]);
    if (onlyEnabled) {
      query.where((t) => t.isEnabled.equals(true));
    }
    return query.get();
  }

  /// 全車両分。通知のスケジューリングとダッシュボードで使う。
  Future<List<LegalEvent>> getAllUpcoming() =>
      (select(legalEvents)
            ..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.isEnabled.equals(true) &
                  t.dueDate.isNotNull(),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.dueDate)]))
          .get();

  Future<LegalEvent?> getById(String id) =>
      (select(legalEvents)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertEvent(LegalEventsCompanion entry) =>
      into(legalEvents).insert(entry);

  Future<void> insertEvents(List<LegalEventsCompanion> entries) =>
      batch((b) => b.insertAll(legalEvents, entries));

  Future<void> updateEvent(String id, LegalEventsCompanion entry) =>
      (update(legalEvents)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDelete(String id) => updateEvent(
    id,
    LegalEventsCompanion(deletedAt: Value(DateTime.now())),
  );
}
