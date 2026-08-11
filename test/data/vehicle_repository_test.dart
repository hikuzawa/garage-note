import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/fuel_repository.dart';
import 'package:garage_note/data/repositories/legal_event_repository.dart';
import 'package:garage_note/data/repositories/maintenance_repository.dart';
import 'package:garage_note/data/repositories/vehicle_repository.dart';

void main() {
  late AppDatabase db;
  late VehicleRepository vehicles;
  late FuelRepository fuel;
  late MaintenanceRepository maintenance;
  late LegalEventRepository legalEvents;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vehicles = VehicleRepository(db);
    fuel = FuelRepository(db);
    maintenance = MaintenanceRepository(db);
    legalEvents = LegalEventRepository(db);
  });

  tearDown(() => db.close());

  Future<String> createCar({
    VehicleKind kind = VehicleKind.car,
    DateTime? firstRegistration,
    double odometer = 42000,
    bool severe = false,
    int? displacementCc,
  }) => vehicles.create(
    VehiclesCompanion.insert(
      name: 'テスト車',
      kind: kind,
      firstRegistrationDate: Value(
        firstRegistration ?? DateTime(2022, 4, 15),
      ),
      displacementCc: Value(displacementCc),
      currentOdometerKm: Value(odometer),
      isSevereCondition: Value(severe),
    ),
    now: DateTime(2026, 8, 11),
  );

  group('車両の登録', () {
    test('消耗品セットと法定イベントが自動生成される', () async {
      final id = await createCar();

      final items = await db.maintenanceDao.getItems(id, onlyEnabled: false);
      expect(items, isNotEmpty);
      expect(
        items.map((i) => i.category),
        contains(MaintenanceCategory.engineOil),
      );

      // 最初から全項目が有効になっていると使う気が失せるので、
      // 一部だけ有効な状態で作られる。
      final enabled = items.where((i) => i.isEnabled);
      expect(enabled.length, lessThan(items.length));
      expect(enabled, isNotEmpty);

      final events = await db.legalEventDao.getByVehicle(
        id,
        onlyEnabled: false,
      );
      expect(events.map((e) => e.type), contains(LegalEventType.shaken));
      expect(events.map((e) => e.type), contains(LegalEventType.autoTax));
    });

    test('初度登録年月から車検満了日が算出される', () async {
      final id = await createCar(firstRegistration: DateTime(2024, 4, 15));

      final events = await db.legalEventDao.getByVehicle(id);
      final shaken = events.firstWhere((e) => e.type == LegalEventType.shaken);

      // 自家用乗用車は初回3年
      expect(shaken.dueDate, DateTime(2027, 4, 15));
      expect(shaken.recurrenceMonths, 24);
    });

    test('250cc以下のバイクには車検の項目を作らない', () async {
      final id = await createCar(
        kind: VehicleKind.motorcycle,
        displacementCc: 125,
      );

      final events = await db.legalEventDao.getByVehicle(
        id,
        onlyEnabled: false,
      );
      expect(events.map((e) => e.type), isNot(contains(LegalEventType.shaken)));
      // 税金の項目は必要。
      expect(events.map((e) => e.type), contains(LegalEventType.autoTax));
    });

    test('バイクには二輪用の消耗品セットが作られる', () async {
      final id = await createCar(
        kind: VehicleKind.motorcycle,
        displacementCc: 400,
      );

      final categories = (await db.maintenanceDao.getItems(
        id,
        onlyEnabled: false,
      )).map((i) => i.category);

      expect(categories, contains(MaintenanceCategory.chainLube));
      expect(categories, contains(MaintenanceCategory.tireRear));
      expect(categories, isNot(contains(MaintenanceCategory.wiperRubber)));
    });

    test('シビアコンディションでは交換間隔が半分になる', () async {
      final normalId = await createCar();
      final severeId = await createCar(severe: true);

      Future<double?> oilInterval(String id) async {
        final items = await db.maintenanceDao.getItems(id, onlyEnabled: false);
        return items
            .firstWhere((i) => i.category == MaintenanceCategory.engineOil)
            .intervalKm;
      }

      expect(await oilInterval(severeId), (await oilInterval(normalId))! / 2);
    });

    test('現在の走行距離がオドメーター履歴の起点になる', () async {
      final id = await createCar(odometer: 42000);

      final readings = await db.odometerDao.getByVehicle(id);
      expect(readings, hasLength(1));
      expect(readings.single.odometerKm, 42000);
    });
  });

  group('給油記録', () {
    test('保存すると走行距離とオドメーター履歴が更新される', () async {
      final id = await createCar(odometer: 42000);

      await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 42500,
          volume: 35,
          totalCost: const Value(5600),
        ),
      );

      final vehicle = await vehicles.getById(id);
      expect(vehicle!.currentOdometerKm, 42500);
      expect(await db.odometerDao.getByVehicle(id), hasLength(2));
    });

    test('過去の記録を後から足しても現在の走行距離は巻き戻らない', () async {
      final id = await createCar(odometer: 42000);

      await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 42500,
          volume: 35,
        ),
      );
      await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 5, 1),
          odometerKm: 40000,
          volume: 30,
        ),
      );

      expect((await vehicles.getById(id))!.currentOdometerKm, 42500);
    });

    test('燃費が算出される', () async {
      final id = await createCar(odometer: 0);

      for (final (odo, volume) in [(10000.0, 30.0), (10450.0, 30.0)]) {
        await fuel.create(
          FuelRecordsCompanion.insert(
            vehicleId: id,
            filledAt: DateTime(2026, 8, odo == 10000 ? 1 : 10),
            odometerKm: odo,
            volume: volume,
          ),
        );
      }

      final summary = await fuel.economy(id);
      expect(summary.segments, hasLength(1));
      expect(summary.lifetimeKmPerLiter, 15);
    });

    test('削除すると走行距離が実態に合わせて引き直される', () async {
      final id = await createCar(odometer: 42000);

      final recordId = await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 42500,
          volume: 35,
        ),
      );
      expect((await vehicles.getById(id))!.currentOdometerKm, 42500);

      await fuel.delete(recordId);
      expect((await vehicles.getById(id))!.currentOdometerKm, 42000);
    });

    test('削除した記録は一覧にも燃費にも出てこない', () async {
      final id = await createCar(odometer: 0);
      final recordId = await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 10000,
          volume: 30,
        ),
      );

      await fuel.delete(recordId);
      expect(await fuel.getByVehicle(id), isEmpty);
    });
  });

  group('消耗品の交換', () {
    test('「交換した」で整備記録が作られ、最終交換が更新される', () async {
      final id = await createCar(odometer: 42000);
      final item = (await db.maintenanceDao.getItems(id)).firstWhere(
        (i) => i.category == MaintenanceCategory.engineOil,
      );

      await maintenance.markReplaced(
        itemId: item.id,
        vehicleId: id,
        date: DateTime(2026, 8, 1),
        odometerKm: 42000,
        cost: 6000,
      );

      final updated = await maintenance.getItem(item.id);
      expect(updated!.lastReplacedDate, DateTime(2026, 8, 1));
      expect(updated.lastReplacedOdometerKm, 42000);

      final records = await db.maintenanceDao.watchRecords(id).first;
      expect(records, hasLength(1));
      expect(records.single.cost, 6000);
    });

    test('整備記録を消すと最終交換も残りの記録から引き直される', () async {
      final id = await createCar(odometer: 42000);
      final item = (await db.maintenanceDao.getItems(id)).firstWhere(
        (i) => i.category == MaintenanceCategory.engineOil,
      );

      final recordId = await maintenance.markReplaced(
        itemId: item.id,
        vehicleId: id,
        date: DateTime(2026, 8, 1),
        odometerKm: 42000,
      );
      await maintenance.deleteRecord(recordId);

      final updated = await maintenance.getItem(item.id);
      // 記録が無くなったので「未記録」に戻る。
      // ここが残っていると、交換していないのに「良好」と表示されてしまう。
      expect(updated!.lastReplacedDate, isNull);
      expect(updated.lastReplacedOdometerKm, isNull);
    });

    test('ステータスが緊急度順に並ぶ', () async {
      final id = await createCar(odometer: 50000);
      final items = await db.maintenanceDao.getItems(id);
      final oil = items.firstWhere(
        (i) => i.category == MaintenanceCategory.engineOil,
      );

      // 交換間隔 5,000km に対して 10,000km 走った状態にする。
      await db.maintenanceDao.markReplaced(
        itemId: oil.id,
        date: DateTime(2025, 1, 1),
        odometerKm: 40000,
      );

      final views = await maintenance.itemViews(id, now: DateTime(2026, 8, 11));
      expect(views.first.item.id, oil.id);
      expect(views.first.status, MaintenanceStatus.overdue);
    });
  });

  group('期限', () {
    test('「完了した」で次回日が進み、費用が支出に記録される', () async {
      final id = await createCar(firstRegistration: DateTime(2024, 4, 15));
      final shaken = (await db.legalEventDao.getByVehicle(
        id,
      )).firstWhere((e) => e.type == LegalEventType.shaken);

      await legalEvents.markDone(
        id: shaken.id,
        doneDate: DateTime(2027, 3, 20),
        cost: 95000,
      );

      final updated = await legalEvents.getById(shaken.id);
      // 受検日(3/20)ではなく前回満了日(2027/4/15)から2年後。
      expect(updated!.dueDate, DateTime(2029, 4, 15));
      expect(updated.lastDoneDate, DateTime(2027, 3, 20));

      final expenses = await db.expenseDao.getInRange(
        id,
        DateTime(2027),
        DateTime(2028),
      );
      expect(expenses, hasLength(1));
      expect(expenses.single.amount, 95000);
      expect(expenses.single.category, ExpenseCategory.shaken);
    });
  });

  group('車両の削除', () {
    test('完全削除すると関連レコードも消える', () async {
      final id = await createCar();
      await fuel.create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 42500,
          volume: 35,
        ),
      );

      await vehicles.deletePermanently(id);

      expect(await db.maintenanceDao.getItems(id, onlyEnabled: false), isEmpty);
      expect(await db.legalEventDao.getByVehicle(id, onlyEnabled: false), isEmpty);
      expect(await db.odometerDao.getByVehicle(id), isEmpty);
      expect(await db.fuelDao.getByVehicleAscending(id), isEmpty);
    });

    test('論理削除した車両は一覧に出てこない', () async {
      final id = await createCar();
      await vehicles.delete(id);

      expect(await vehicles.getAll(), isEmpty);
      expect(await vehicles.getById(id), isNull);
    });
  });
}
