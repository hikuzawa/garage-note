import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';

import '../../domain/models/maintenance_catalog.dart';
import '../../domain/services/maintenance_predictor.dart';
import '../../domain/services/pace_estimator.dart';
import '../database/database.dart';

/// 消耗品1件と、その交換時期の予測をまとめたもの。UI はこれを受け取る。
class MaintenanceItemView {
  const MaintenanceItemView({required this.item, required this.forecast});

  final MaintenanceItem item;
  final MaintenanceForecast forecast;

  /// 表示名。ユーザー定義ならその名前、それ以外はカタログの名称。
  String get displayName => item.category == MaintenanceCategory.custom
      ? (item.customName ?? 'その他')
      : MaintenanceCatalog.label(item.category);

  MaintenanceStatus get status => forecast.status;
}

/// 消耗品と整備記録。
class MaintenanceRepository {
  MaintenanceRepository(this._db);

  final AppDatabase _db;

  Stream<List<MaintenanceItem>> watchItems(
    String vehicleId, {
    bool onlyEnabled = true,
  }) => _db.maintenanceDao.watchItems(vehicleId, onlyEnabled: onlyEnabled);

  Stream<List<MaintenanceRecord>> watchRecords(String vehicleId) =>
      _db.maintenanceDao.watchRecords(vehicleId);

  Stream<List<MaintenanceRecord>> watchRecordsForItem(String itemId) =>
      _db.maintenanceDao.watchRecordsForItem(itemId);

  Future<MaintenanceItem?> getItem(String id) => _db.maintenanceDao.getItem(id);

  Future<MaintenanceRecord?> getRecord(String id) =>
      _db.maintenanceDao.getRecord(id);

  /// 消耗品のステータス一覧を購読する。
  ///
  /// 車両（走行距離）・消耗品・オドメーター履歴のいずれかが変われば流れ直す。
  /// 走行ペースがオドメーター履歴に依存するため、3つを合成している。
  Stream<List<MaintenanceItemView>> watchItemViews(String vehicleId) {
    return Rx.combineLatest3(
      _db.vehicleDao.watchById(vehicleId),
      _db.maintenanceDao.watchItems(vehicleId),
      _db.odometerDao.watchByVehicle(vehicleId),
      (Vehicle? vehicle, List<MaintenanceItem> items, List<OdometerReading> readings) {
        if (vehicle == null) return <MaintenanceItemView>[];
        return buildViews(
          vehicle: vehicle,
          items: items,
          readings: readings,
          now: DateTime.now(),
        );
      },
    );
  }

  Future<List<MaintenanceItemView>> itemViews(
    String vehicleId, {
    DateTime? now,
  }) async {
    final vehicle = await _db.vehicleDao.getById(vehicleId);
    if (vehicle == null) return [];
    return buildViews(
      vehicle: vehicle,
      items: await _db.maintenanceDao.getItems(vehicleId),
      readings: await _db.odometerDao.getByVehicle(vehicleId),
      now: now ?? DateTime.now(),
    );
  }

  static List<MaintenanceItemView> buildViews({
    required Vehicle vehicle,
    required List<MaintenanceItem> items,
    required List<OdometerReading> readings,
    required DateTime now,
  }) {
    final pace = PaceEstimator.estimate(
      readings: readings
          .map(
            (r) => OdometerPoint(
              recordedAt: r.recordedAt,
              odometerKm: r.odometerKm,
            ),
          )
          .toList(),
      now: now,
      purchaseDate: vehicle.purchaseDate,
      purchaseOdometerKm: vehicle.purchaseOdometerKm,
      currentOdometerKm: vehicle.currentOdometerKm,
    );

    final views = items
        .map(
          (item) => MaintenanceItemView(
            item: item,
            forecast: MaintenancePredictor.forecast(
              plan: MaintenancePlan(
                id: item.id,
                intervalKm: item.intervalKm,
                intervalMonths: item.intervalMonths,
                lastReplacedDate: item.lastReplacedDate,
                lastReplacedOdometerKm: item.lastReplacedOdometerKm,
              ),
              currentOdometerKm: vehicle.currentOdometerKm,
              pace: pace,
              today: now,
            ),
          ),
        )
        .toList();

    views.sort(
      (a, b) => MaintenancePredictor.compareForecasts(a.forecast, b.forecast),
    );
    return views;
  }

  // --- 使う部品・購入先 -----------------------------------------------------

  Stream<List<PartPreset>> watchPresets(String maintenanceItemId) =>
      _db.partPresetDao.watchForItem(maintenanceItemId);

  Future<List<PartPreset>> getPresets(String maintenanceItemId) =>
      _db.partPresetDao.getForItem(maintenanceItemId);

  Stream<List<PartPreset>> watchVehiclePresets(String vehicleId) =>
      _db.partPresetDao.watchForVehicle(vehicleId);

  Future<PartPreset?> getPreset(String id) => _db.partPresetDao.getById(id);

  Future<String> createPreset(PartPresetsCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();
    await _db.partPresetDao.insertPreset(draft.copyWith(id: Value(id)));
    return id;
  }

  Future<void> updatePreset(String id, PartPresetsCompanion entry) =>
      _db.partPresetDao.updatePreset(id, entry);

  Future<void> deletePreset(String id) => _db.partPresetDao.softDelete(id);

  Future<void> setPreferredPreset({
    required String id,
    required String maintenanceItemId,
  }) => _db.partPresetDao.setPreferred(
    id: id,
    maintenanceItemId: maintenanceItemId,
  );

  // --- 消耗品 ---------------------------------------------------------------

  Future<String> createItem(MaintenanceItemsCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();
    await _db.maintenanceDao.insertItem(draft.copyWith(id: Value(id)));
    return id;
  }

  Future<void> updateItem(String id, MaintenanceItemsCompanion entry) =>
      _db.maintenanceDao.updateItem(id, entry);

  Future<void> setEnabled(String id, {required bool enabled}) =>
      _db.maintenanceDao.updateItem(
        id,
        MaintenanceItemsCompanion(isEnabled: Value(enabled)),
      );

  Future<void> deleteItem(String id) => _db.maintenanceDao.softDeleteItem(id);

  /// 「交換した」1タップ操作。
  ///
  /// 整備記録を1件作り、消耗品の最終交換情報を更新する。
  /// 記録を残さずに最終交換日だけ書き換えると履歴が追えなくなるため、必ず両方書く。
  Future<String> markReplaced({
    required String itemId,
    required String vehicleId,
    required DateTime date,
    required double odometerKm,
    int? cost,
    String? shopName,
    bool isDiy = false,
    String? note,
    String? titleOverride,
  }) async {
    final item = await _db.maintenanceDao.getItem(itemId);
    final title = titleOverride ??
        (item == null
            ? '交換'
            : '${item.category == MaintenanceCategory.custom ? (item.customName ?? 'その他') : MaintenanceCatalog.label(item.category)} 交換');

    final recordId = appUuid.v4();

    await _db.transaction(() async {
      await _db.maintenanceDao.insertRecord(
        MaintenanceRecordsCompanion.insert(
          id: Value(recordId),
          vehicleId: vehicleId,
          maintenanceItemId: Value(itemId),
          performedAt: date,
          odometerKm: odometerKm,
          title: title,
          cost: Value(cost),
          shopName: Value(shopName),
          isDiy: Value(isDiy),
          note: Value(note),
        ),
      );
      await _db.maintenanceDao.markReplaced(
        itemId: itemId,
        date: date,
        odometerKm: odometerKm,
      );
      await _syncOdometer(recordId);
    });

    return recordId;
  }

  // --- 整備記録 -------------------------------------------------------------

  Future<String> createRecord(MaintenanceRecordsCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();

    await _db.transaction(() async {
      await _db.maintenanceDao.insertRecord(draft.copyWith(id: Value(id)));
      await _syncOdometer(id);
      await _refreshItemFromRecords(draft.maintenanceItemId.value);
    });

    return id;
  }

  Future<void> updateRecord(String id, MaintenanceRecordsCompanion entry) async {
    final before = await _db.maintenanceDao.getRecord(id);

    await _db.transaction(() async {
      await _db.maintenanceDao.updateRecord(id, entry);
      await _syncOdometer(id);
      // 紐づく消耗品が付け替えられた場合、旧・新の両方を引き直す。
      await _refreshItemFromRecords(before?.maintenanceItemId);
      final after = await _db.maintenanceDao.getRecord(id);
      await _refreshItemFromRecords(after?.maintenanceItemId);
    });
  }

  Future<void> deleteRecord(String id) async {
    final record = await _db.maintenanceDao.getRecord(id);
    if (record == null) return;

    await _db.transaction(() async {
      await _db.maintenanceDao.softDeleteRecord(id);
      await _db.odometerDao.deleteBySource(OdometerSource.maintenance, id);
      await _db.vehicleDao.recalculateCurrentOdometer(record.vehicleId);
      await _refreshItemFromRecords(record.maintenanceItemId);
    });
  }

  /// 消耗品の「最終交換」を、実際に残っている整備記録から引き直す。
  ///
  /// 記録を消したのに最終交換日が残っていると、交換していないのに
  /// 「良好」と表示されてしまう。整備記録を正としてこちらを合わせる。
  Future<void> _refreshItemFromRecords(String? itemId) async {
    if (itemId == null) return;

    final latest = await _db.maintenanceDao.latestRecordForItem(itemId);
    await _db.maintenanceDao.updateItem(
      itemId,
      MaintenanceItemsCompanion(
        lastReplacedDate: Value(latest?.performedAt),
        lastReplacedOdometerKm: Value(latest?.odometerKm),
      ),
    );
  }

  Future<void> _syncOdometer(String recordId) async {
    final record = await _db.maintenanceDao.getRecord(recordId);
    if (record == null || record.deletedAt != null) return;

    await _db.odometerDao.syncFromSource(
      vehicleId: record.vehicleId,
      source: OdometerSource.maintenance,
      sourceRecordId: record.id,
      recordedAt: record.performedAt,
      odometerKm: record.odometerKm,
    );
    await _db.vehicleDao.bumpCurrentOdometer(
      record.vehicleId,
      record.odometerKm,
    );
  }
}
