import 'package:drift/drift.dart';

import '../../core/date_utils.dart';
import '../database/database.dart';

/// 法定イベント1件と、期限までの残り日数。
class LegalEventView {
  const LegalEventView({required this.event, required this.remainingDays});

  final LegalEvent event;

  /// 期限までの残り日数。マイナスなら超過。期限未設定なら null。
  final int? remainingDays;

  String get displayName =>
      event.type == LegalEventType.custom
      ? (event.title ?? 'その他')
      : event.type.label;

  bool get isOverdue => remainingDays != null && remainingDays! < 0;

  bool get isDueSoon =>
      remainingDays != null && remainingDays! >= 0 && remainingDays! <= 60;
}

/// 車検・保険・税などの期限。
class LegalEventRepository {
  LegalEventRepository(this._db);

  final AppDatabase _db;

  Stream<List<LegalEventView>> watchByVehicle(
    String vehicleId, {
    bool onlyEnabled = true,
  }) => _db.legalEventDao
      .watchByVehicle(vehicleId, onlyEnabled: onlyEnabled)
      .map((events) => _toViews(events, DateTime.now()));

  Future<List<LegalEventView>> getByVehicle(
    String vehicleId, {
    bool onlyEnabled = true,
    DateTime? now,
  }) async => _toViews(
    await _db.legalEventDao.getByVehicle(vehicleId, onlyEnabled: onlyEnabled),
    now ?? DateTime.now(),
  );

  /// 全車両分。通知のスケジューリングに使う。
  Future<List<LegalEvent>> getAllUpcoming() =>
      _db.legalEventDao.getAllUpcoming();

  Future<LegalEvent?> getById(String id) => _db.legalEventDao.getById(id);

  Future<String> create(LegalEventsCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();
    await _db.legalEventDao.insertEvent(draft.copyWith(id: Value(id)));
    return id;
  }

  Future<void> update(String id, LegalEventsCompanion entry) =>
      _db.legalEventDao.updateEvent(id, entry);

  Future<void> delete(String id) => _db.legalEventDao.softDelete(id);

  /// 「完了した」操作。次回の期限へ進め、費用を実績として記録する。
  ///
  /// 次回日は **実施日ではなく前回の期限** から起算する。
  /// 車検は満了日前に受けても満了日が繰り上がらないため。
  Future<void> markDone({
    required String id,
    required DateTime doneDate,
    int? cost,
  }) async {
    final event = await _db.legalEventDao.getById(id);
    if (event == null) return;

    final months = event.recurrenceMonths;
    final base = event.dueDate ?? doneDate;
    final nextDue = months == null ? null : addMonths(base, months);

    await _db.transaction(() async {
      await _db.legalEventDao.updateEvent(
        id,
        LegalEventsCompanion(
          lastDoneDate: Value(doneDate),
          dueDate: Value(nextDue),
          lastCost: Value(cost),
        ),
      );

      // 支払い実績は expenses 側に残す。
      // legal_events は「次回の予定」しか持たないため、
      // ここで書かないとコスト集計から漏れる。
      if (cost != null && cost > 0) {
        await _db.expenseDao.insertExpense(
          ExpensesCompanion.insert(
            vehicleId: event.vehicleId,
            category: _expenseCategoryFor(event.type),
            spentAt: doneDate,
            amount: cost,
            title: event.type == LegalEventType.custom
                ? (event.title ?? 'その他')
                : event.type.label,
          ),
        );
      }
    });
  }

  static ExpenseCategory _expenseCategoryFor(LegalEventType type) =>
      switch (type) {
        LegalEventType.shaken => ExpenseCategory.shaken,
        LegalEventType.inspection12m => ExpenseCategory.shaken,
        LegalEventType.jibaiseki => ExpenseCategory.insurance,
        LegalEventType.voluntaryInsurance => ExpenseCategory.insurance,
        LegalEventType.autoTax => ExpenseCategory.tax,
        LegalEventType.custom => ExpenseCategory.other,
      };

  static List<LegalEventView> _toViews(List<LegalEvent> events, DateTime now) {
    final today = dateOnly(now);
    return events
        .map(
          (e) => LegalEventView(
            event: e,
            remainingDays: e.dueDate == null
                ? null
                : daysBetween(today, e.dueDate!),
          ),
        )
        .toList();
  }
}
