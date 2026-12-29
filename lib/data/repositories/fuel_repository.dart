import 'package:drift/drift.dart';

import '../../domain/services/fuel_economy_calculator.dart';
import '../database/database.dart';

/// 給油記録と燃費。
///
/// 給油記録の書き込みは、オドメーター履歴と車両の現在走行距離にも波及する。
/// その3点をここで1トランザクションにまとめる。
class FuelRepository {
  FuelRepository(this._db);

  final AppDatabase _db;

  Stream<List<FuelRecord>> watchByVehicle(String vehicleId) =>
      _db.fuelDao.watchByVehicleAscending(vehicleId);

  Future<List<FuelRecord>> getByVehicle(String vehicleId) =>
      _db.fuelDao.getByVehicleAscending(vehicleId);

  Future<FuelRecord?> getById(String id) => _db.fuelDao.getById(id);

  Future<FuelRecord?> getLatest(String vehicleId) =>
      _db.fuelDao.getLatest(vehicleId);

  Future<List<String>> recentStationNames(String vehicleId) =>
      _db.fuelDao.recentStationNames(vehicleId);

  /// 燃費サマリーを購読する。給油記録が変われば自動で流れてくる。
  Stream<FuelEconomySummary> watchEconomy(String vehicleId) =>
      watchByVehicle(vehicleId).map(summarize);

  Future<FuelEconomySummary> economy(String vehicleId) async =>
      summarize(await getByVehicle(vehicleId));

  static FuelEconomySummary summarize(List<FuelRecord> records) =>
      FuelEconomyCalculator.calculate(records.map(toSample).toList());

  static FuelSample toSample(FuelRecord record) => FuelSample(
    id: record.id,
    filledAt: record.filledAt,
    odometerKm: record.odometerKm,
    volume: record.volume,
    isFullTank: record.isFullTank,
    missedPrevious: record.missedPrevious,
    totalCost: record.totalCost,
    unitPrice: record.unitPrice,
  );

  Future<String> create(FuelRecordsCompanion draft) async {
    final id = draft.id.present ? draft.id.value : appUuid.v4();
    final entry = draft.copyWith(id: Value(id));

    await _db.transaction(() async {
      await _db.fuelDao.insertRecord(entry);
      await _syncOdometer(id);
    });

    return id;
  }

  Future<void> update(String id, FuelRecordsCompanion entry) async {
    await _db.transaction(() async {
      await _db.fuelDao.updateRecord(id, entry);
      await _syncOdometer(id);
    });
  }

  Future<void> delete(String id) async {
    final record = await _db.fuelDao.getById(id);
    if (record == null) return;

    await _db.transaction(() async {
      await _db.fuelDao.softDelete(id);
      await _db.odometerDao.deleteBySource(OdometerSource.fuel, id);
      // 削除した記録が最新だった場合、現在の走行距離を引き直す必要がある。
      await _db.vehicleDao.recalculateCurrentOdometer(record.vehicleId);
    });
  }

  /// 給油記録に紐づくオドメーター履歴を作り直し、車両の現在値を更新する。
  Future<void> _syncOdometer(String recordId) async {
    final record = await _db.fuelDao.getById(recordId);
    if (record == null || record.deletedAt != null) return;

    await _db.odometerDao.syncFromSource(
      vehicleId: record.vehicleId,
      source: OdometerSource.fuel,
      sourceRecordId: record.id,
      recordedAt: record.filledAt,
      odometerKm: record.odometerKm,
    );
    await _db.vehicleDao.bumpCurrentOdometer(
      record.vehicleId,
      record.odometerKm,
    );
  }
}

/// 給油記録の入力に対する警告。
///
/// 保存はブロックしない。誤入力の可能性を伝えるだけにする
/// （実際に「タンク容量を超える給油」も携行缶併用などで起こりうるため）。
class FuelInputWarning {
  const FuelInputWarning(this.message);
  final String message;
}

/// 入力値の妥当性チェック。詳細は `docs/04-計算ロジック.md` §2.7。
List<FuelInputWarning> validateFuelInput({
  required double odometerKm,
  required double volume,
  required bool isFullTank,
  double? previousOdometerKm,
  double? tankCapacityL,
  String economyUnit = 'km/L',
  bool isEn = false,
}) {
  final warnings = <FuelInputWarning>[];

  if (previousOdometerKm != null && odometerKm <= previousOdometerKm) {
    warnings.add(
      FuelInputWarning(
        isEn
            ? 'Odometer is not greater than the previous entry (${previousOdometerKm.toStringAsFixed(0)} km)'
            : '前回の記録（${previousOdometerKm.toStringAsFixed(0)}km）以下の走行距離です',
      ),
    );
  }

  if (tankCapacityL != null && tankCapacityL > 0 && volume > tankCapacityL * 1.1) {
    warnings.add(
      FuelInputWarning(
        isEn
            ? 'Exceeds tank capacity (${tankCapacityL.toStringAsFixed(0)} L)'
            : 'タンク容量（${tankCapacityL.toStringAsFixed(0)}L）を超えています',
      ),
    );
  }

  if (isFullTank && previousOdometerKm != null && volume > 0) {
    final distance = odometerKm - previousOdometerKm;
    if (distance > 0) {
      final economy = distance / volume;
      if (economy < 1 || economy > 100) {
        warnings.add(
          FuelInputWarning(
            isEn
                ? 'Calculated economy is ${economy.toStringAsFixed(1)} $economyUnit. Please verify your input.'
                : '燃費が ${economy.toStringAsFixed(1)}$economyUnit になります。入力を確認してください',
          ),
        );
      }
    }
  }

  return warnings;
}
