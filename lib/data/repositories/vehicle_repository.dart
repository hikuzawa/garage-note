import 'package:drift/drift.dart';

import '../../core/date_utils.dart';
import '../../domain/models/maintenance_catalog.dart';
import '../../domain/services/shaken_calculator.dart';
import '../database/database.dart';

/// 車両まわりの操作。
///
/// 車両の登録は「1行 INSERT する」だけでは終わらない。
/// 消耗品セット・法定イベント・初期オドメーターまでを1トランザクションで作る。
class VehicleRepository {
  VehicleRepository(this._db);

  final AppDatabase _db;

  Stream<List<Vehicle>> watchAll({bool includeArchived = false}) =>
      _db.vehicleDao.watchAll(includeArchived: includeArchived);

  Future<List<Vehicle>> getAll({bool includeArchived = false}) =>
      _db.vehicleDao.getAll(includeArchived: includeArchived);

  Stream<Vehicle?> watchById(String id) => _db.vehicleDao.watchById(id);

  Future<Vehicle?> getById(String id) => _db.vehicleDao.getById(id);

  Future<int> count() => _db.vehicleDao.countAll();

  Stream<VehiclePartSpec?> watchPartSpec(String vehicleId) =>
      _db.vehicleDao.watchPartSpec(vehicleId);

  Future<VehiclePartSpec?> getPartSpec(String vehicleId) =>
      _db.vehicleDao.getPartSpec(vehicleId);

  Future<void> savePartSpec(
    String vehicleId,
    VehiclePartSpecsCompanion entry,
  ) => _db.vehicleDao.upsertPartSpec(vehicleId, entry);

  /// 車両を登録し、初期データ一式を作る。
  ///
  /// 作られるもの:
  /// - 種別に応じた消耗品セット（シビアコンディションなら間隔を半分に）
  /// - 車検・12ヶ月点検・自賠責・自動車税の期限（算出できたもののみ）
  /// - 現在の走行距離を初期値としたオドメーター記録
  ///
  /// 戻り値は登録した車両の id。
  Future<String> create(VehiclesCompanion draft, {DateTime? now}) async {
    final today = now ?? DateTime.now();
    final id = draft.id.present ? draft.id.value : appUuid.v4();

    await _db.transaction(() async {
      await _db.vehicleDao.insertVehicle(draft.copyWith(id: Value(id)));

      final vehicle = await _db.vehicleDao.getById(id);
      if (vehicle == null) return;

      await _db.maintenanceDao.insertItems(
        _defaultMaintenanceItems(vehicle),
      );
      await _db.legalEventDao.insertEvents(
        _defaultLegalEvents(vehicle, today),
      );

      if (vehicle.currentOdometerKm > 0) {
        await _db.odometerDao.insertReading(
          OdometerReadingsCompanion.insert(
            vehicleId: id,
            recordedAt: today,
            odometerKm: vehicle.currentOdometerKm,
            source: OdometerSource.manual,
          ),
        );
      }
    });

    return id;
  }

  Future<void> update(String id, VehiclesCompanion entry) =>
      _db.vehicleDao.updateVehicle(id, entry);

  Future<void> archive(String id, {required bool archived}) =>
      _db.vehicleDao.updateVehicle(
        id,
        VehiclesCompanion(isArchived: Value(archived)),
      );

  Future<void> delete(String id) => _db.vehicleDao.softDelete(id);

  Future<void> deletePermanently(String id) => _db.vehicleDao.hardDelete(id);

  Future<void> reorder(List<String> orderedIds) =>
      _db.vehicleDao.reorder(orderedIds);

  /// 走行距離を更新する。
  ///
  /// [source] は既定で手入力。OBD2 から読んだ値を入れるときだけ
  /// [OdometerSource.obd] を渡す（履歴でどちらか区別できるようにするため）。
  Future<void> recordOdometer(
    String vehicleId,
    double odometerKm, {
    DateTime? at,
    OdometerSource source = OdometerSource.manual,
  }) async {
    final recordedAt = at ?? DateTime.now();
    await _db.transaction(() async {
      await _db.odometerDao.insertReading(
        OdometerReadingsCompanion.insert(
          vehicleId: vehicleId,
          recordedAt: recordedAt,
          odometerKm: odometerKm,
          source: source,
        ),
      );
      await _db.vehicleDao.bumpCurrentOdometer(vehicleId, odometerKm);
    });
  }

  // --- 初期データの組み立て -------------------------------------------------

  List<MaintenanceItemsCompanion> _defaultMaintenanceItems(Vehicle vehicle) {
    final enabled = MaintenanceCatalog.initialEnabled(vehicle.kind).toSet();
    final all = MaintenanceCatalog.available(vehicle.kind)
        .where((c) => c != MaintenanceCategory.custom)
        .toList();

    return [
      for (var i = 0; i < all.length; i++)
        _maintenanceItemFor(
          vehicle: vehicle,
          category: all[i],
          isEnabled: enabled.contains(all[i]),
          sortOrder: i,
        ),
    ];
  }

  MaintenanceItemsCompanion _maintenanceItemFor({
    required Vehicle vehicle,
    required MaintenanceCategory category,
    required bool isEnabled,
    required int sortOrder,
  }) {
    final defaults = MaintenanceCatalog.defaults(category, vehicle.kind);

    // シビアコンディションではメーカーが半分の間隔を推奨することが多い。
    final factor = vehicle.isSevereCondition ? 0.5 : 1.0;
    final intervalKm = defaults.intervalKm == null
        ? null
        : defaults.intervalKm! * factor;
    final intervalMonths = defaults.intervalMonths == null
        ? null
        : (defaults.intervalMonths! * factor).round();

    return MaintenanceItemsCompanion.insert(
      vehicleId: vehicle.id,
      category: category,
      intervalKm: Value(intervalKm),
      intervalMonths: Value(intervalMonths),
      isEnabled: Value(isEnabled),
      sortOrder: Value(sortOrder),
      note: Value(defaults.note),
    );
  }

  List<LegalEventsCompanion> _defaultLegalEvents(
    Vehicle vehicle,
    DateTime today,
  ) {
    final shakenDue = ShakenCalculator.nextDueDate(
      kind: vehicle.kind,
      firstRegistrationDate: vehicle.firstRegistrationDate,
      today: today,
      displacementCc: vehicle.displacementCc,
      isCargo: vehicle.isCargo,
    );
    final rule = ShakenCalculator.ruleFor(
      kind: vehicle.kind,
      displacementCc: vehicle.displacementCc,
      isCargo: vehicle.isCargo,
    );

    final events = <LegalEventsCompanion>[];

    // 車検のない車両（250cc以下のバイクなど）には車検・自賠責の項目を作らない。
    if (rule != null) {
      events.add(
        LegalEventsCompanion.insert(
          vehicleId: vehicle.id,
          type: LegalEventType.shaken,
          dueDate: Value(shakenDue),
          recurrenceMonths: Value(rule.subsequentYears * 12),
        ),
      );
      events.add(
        LegalEventsCompanion.insert(
          vehicleId: vehicle.id,
          type: LegalEventType.jibaiseki,
          // 実務上は車検満了日より少し長く掛けることが多いので、
          // あくまで初期値。証明書を見て修正してもらう。
          dueDate: Value(shakenDue),
          recurrenceMonths: Value(rule.subsequentYears * 12),
          note: const Value('自賠責証明書の満了日を確認して修正してください'),
        ),
      );
      events.add(
        LegalEventsCompanion.insert(
          vehicleId: vehicle.id,
          type: LegalEventType.inspection12m,
          dueDate: Value(
            ShakenCalculator.initialInspectionDate(
              shakenDueDate: shakenDue,
              today: today,
            ),
          ),
          recurrenceMonths: const Value(12),
        ),
      );
    }

    events.add(
      LegalEventsCompanion.insert(
        vehicleId: vehicle.id,
        type: LegalEventType.autoTax,
        dueDate: Value(ShakenCalculator.nextTaxDueDate(today)),
        recurrenceMonths: const Value(12),
        note: const Value('納期限は自治体によって異なる場合があります'),
      ),
    );

    events.add(
      LegalEventsCompanion.insert(
        vehicleId: vehicle.id,
        type: LegalEventType.voluntaryInsurance,
        // 満了日は分からないので未設定。ユーザーが証券を見て入力する。
        recurrenceMonths: const Value(12),
        isEnabled: const Value(false),
      ),
    );

    return events;
  }

  /// 車両の種別・排気量・貨物区分が変わったときに、車検の周期を引き直す。
  ///
  /// 満了日そのものは触らない（ユーザーが車検証を見て入れた値を上書きしない）。
  Future<void> refreshShakenRecurrence(String vehicleId) async {
    final vehicle = await _db.vehicleDao.getById(vehicleId);
    if (vehicle == null) return;

    final rule = ShakenCalculator.ruleFor(
      kind: vehicle.kind,
      displacementCc: vehicle.displacementCc,
      isCargo: vehicle.isCargo,
    );
    if (rule == null) return;

    final events = await _db.legalEventDao.getByVehicle(
      vehicleId,
      onlyEnabled: false,
    );
    for (final event in events.where((e) => e.type == LegalEventType.shaken)) {
      await _db.legalEventDao.updateEvent(
        event.id,
        LegalEventsCompanion(
          recurrenceMonths: Value(rule.subsequentYears * 12),
        ),
      );
    }
  }

  /// 走行ペース推定に使うオドメーター記録。
  Future<List<OdometerReading>> odometerHistory(String vehicleId) =>
      _db.odometerDao.getByVehicle(vehicleId);

  /// 期間内の走行距離。km単価の算出に使う。記録が足りなければ null。
  Future<double?> distanceInRange(
    String vehicleId,
    DateTime from,
    DateTime to,
  ) => _db.odometerDao.distanceInRange(vehicleId, from, endOfDay(to));
}
