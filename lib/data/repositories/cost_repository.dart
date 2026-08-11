import 'package:drift/drift.dart';

import '../../core/date_utils.dart';
import '../../domain/services/cost_aggregator.dart';
import '../database/database.dart';

/// 維持費の集計。
///
/// 支出は給油記録・整備記録・その他費用の3テーブルに分散している。
/// ここでそれらを1本のストリームに束ねて集計する。
class CostRepository {
  CostRepository(this._db);

  final AppDatabase _db;

  Stream<List<Expense>> watchExpenses(String vehicleId) =>
      _db.expenseDao.watchByVehicle(vehicleId);

  Future<Expense?> getExpense(String id) => _db.expenseDao.getById(id);

  Future<String> createExpense(ExpensesCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();
    await _db.expenseDao.insertExpense(draft.copyWith(id: Value(id)));
    return id;
  }

  Future<void> updateExpense(String id, ExpensesCompanion entry) =>
      _db.expenseDao.updateExpense(id, entry);

  Future<void> deleteExpense(String id) => _db.expenseDao.softDelete(id);

  /// 集計対象の支出をすべて集めて1本にする。
  Future<List<CostEntry>> collectEntries(String vehicleId) async {
    final entries = <CostEntry>[];

    for (final record in await _db.fuelDao.getByVehicleAscending(vehicleId)) {
      final cost = record.totalCost;
      if (cost != null && cost > 0) {
        entries.add(
          CostEntry(
            category: CostCategory.fuel,
            at: record.filledAt,
            amount: cost,
          ),
        );
      }
    }

    final maintenanceRecords = await (_db.select(_db.maintenanceRecords)
          ..where(
            (t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull(),
          ))
        .get();
    for (final record in maintenanceRecords) {
      final cost = record.cost;
      if (cost != null && cost > 0) {
        entries.add(
          CostEntry(
            category: CostCategory.maintenance,
            at: record.performedAt,
            amount: cost,
          ),
        );
      }
    }

    final expenses = await (_db.select(_db.expenses)
          ..where(
            (t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull(),
          ))
        .get();
    for (final expense in expenses) {
      entries.add(
        CostEntry(
          category: expense.category.asCostCategory,
          at: expense.spentAt,
          amount: expense.amount,
        ),
      );
    }

    entries.sort((a, b) => a.at.compareTo(b.at));
    return entries;
  }

  /// 指定期間の集計。
  Future<CostSummary> summarize({
    required String vehicleId,
    required DateTime from,
    required DateTime to,
  }) async {
    final entries = await collectEntries(vehicleId);
    final rangeEnd = endOfDay(to);
    return CostAggregator.summarize(
      entries: entries,
      from: dateOnly(from),
      to: rangeEnd,
      distanceKm: await _db.odometerDao.distanceInRange(
        vehicleId,
        dateOnly(from),
        rangeEnd,
      ),
    );
  }

  /// 全車両を合算した集計。
  Future<CostSummary> summarizeAllVehicles({
    required DateTime from,
    required DateTime to,
  }) async {
    final vehicles = await _db.vehicleDao.getAll(includeArchived: true);
    final entries = <CostEntry>[];
    var distance = 0.0;
    var hasDistance = false;

    final rangeEnd = endOfDay(to);
    for (final vehicle in vehicles) {
      entries.addAll(await collectEntries(vehicle.id));
      final d = await _db.odometerDao.distanceInRange(
        vehicle.id,
        dateOnly(from),
        rangeEnd,
      );
      if (d != null) {
        distance += d;
        hasDistance = true;
      }
    }

    return CostAggregator.summarize(
      entries: entries,
      from: dateOnly(from),
      to: rangeEnd,
      distanceKm: hasDistance ? distance : null,
    );
  }
}
