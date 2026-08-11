import 'package:drift/drift.dart';

import '../database.dart';

part 'expense_dao.g.dart';

@DriftAccessor(tables: [Expenses])
class ExpenseDao extends DatabaseAccessor<AppDatabase> with _$ExpenseDaoMixin {
  ExpenseDao(super.db);

  Stream<List<Expense>> watchByVehicle(String vehicleId) =>
      (select(expenses)
            ..where((t) => t.vehicleId.equals(vehicleId) & t.deletedAt.isNull())
            ..orderBy([
              (t) =>
                  OrderingTerm(expression: t.spentAt, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<List<Expense>> getInRange(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) =>
      (select(expenses)
            ..where(
              (t) =>
                  t.vehicleId.equals(vehicleId) &
                  t.deletedAt.isNull() &
                  t.spentAt.isBiggerOrEqualValue(from) &
                  t.spentAt.isSmallerOrEqualValue(to),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.spentAt)]))
          .get();

  Future<Expense?> getById(String id) =>
      (select(expenses)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertExpense(ExpensesCompanion entry) =>
      into(expenses).insert(entry);

  Future<void> updateExpense(String id, ExpensesCompanion entry) =>
      (update(expenses)..where((t) => t.id.equals(id)))
          .write(entry.copyWith(updatedAt: Value(DateTime.now())));

  Future<void> softDelete(String id) =>
      updateExpense(id, ExpensesCompanion(deletedAt: Value(DateTime.now())));
}
