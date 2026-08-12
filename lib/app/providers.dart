import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/database.dart';
import '../data/repositories/cost_repository.dart';
import '../data/repositories/fuel_repository.dart';
import '../data/repositories/legal_event_repository.dart';
import '../data/repositories/maintenance_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/vehicle_repository.dart';
import '../domain/models/vehicle_catalog.dart';
import '../domain/services/fuel_economy_calculator.dart';

/// DB 本体。`main()` で生成して override する。
///
/// アプリのライフサイクル全体で1つだけ。テストではインメモリ DB に差し替える。
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('main() で override すること'),
);

/// 起動時に読み込んだ設定の初期値。`main()` で override する。
///
/// 設定を非同期で読むとテーマが一瞬ちらつくため、起動前に読み切っておく。
final initialSettingsProvider = Provider<AppSettingsState>(
  (ref) => throw UnimplementedError('main() で override すること'),
);

// --- リポジトリ -------------------------------------------------------------

final vehicleRepositoryProvider = Provider(
  (ref) => VehicleRepository(ref.watch(databaseProvider)),
);
final fuelRepositoryProvider = Provider(
  (ref) => FuelRepository(ref.watch(databaseProvider)),
);
final maintenanceRepositoryProvider = Provider(
  (ref) => MaintenanceRepository(ref.watch(databaseProvider)),
);
final legalEventRepositoryProvider = Provider(
  (ref) => LegalEventRepository(ref.watch(databaseProvider)),
);
final costRepositoryProvider = Provider(
  (ref) => CostRepository(ref.watch(databaseProvider)),
);
final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

// --- 設定 -------------------------------------------------------------------

class SettingsController extends Notifier<AppSettingsState> {
  @override
  AppSettingsState build() => ref.read(initialSettingsProvider);

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  Future<void> selectVehicle(String? id) async {
    await _repo.setSelectedVehicleId(id);
    state = id == null
        ? state.copyWith(clearSelectedVehicle: true)
        : state.copyWith(selectedVehicleId: id);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repo.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setDistanceUnit(DistanceUnit unit) async {
    await _repo.setDistanceUnit(unit);
    state = state.copyWith(distanceUnit: unit);
  }

  Future<void> setFuelEconomyUnit(FuelEconomyUnit unit) async {
    await _repo.setFuelEconomyUnit(unit);
    state = state.copyWith(fuelEconomyUnit: unit);
  }

  Future<void> setNotificationEnabled({required bool enabled}) async {
    await _repo.setNotificationEnabled(enabled: enabled);
    state = state.copyWith(notificationEnabled: enabled);
  }

  Future<void> setNotificationDaysBefore(List<int> days) async {
    final sorted = days.toSet().toList()..sort((a, b) => b.compareTo(a));
    await _repo.setNotificationDaysBefore(sorted);
    state = state.copyWith(notificationDaysBefore: sorted);
  }

  Future<void> setNotificationTime(TimeOfDay time) async {
    await _repo.setNotificationTime(time);
    state = state.copyWith(
      notificationHour: time.hour,
      notificationMinute: time.minute,
    );
  }

  Future<void> completeOnboarding() async {
    await _repo.setOnboardingCompleted(completed: true);
    state = state.copyWith(onboardingCompleted: true);
  }

  Future<void> suppressAffiliateDialog() async {
    await _repo.setAffiliateDialogSuppressed(suppressed: true);
    state = state.copyWith(affiliateDialogSuppressed: true);
  }

  Future<void> setAffiliateRewriteEnabled({required bool enabled}) async {
    await _repo.setAffiliateRewriteEnabled(enabled: enabled);
    state = state.copyWith(affiliateRewriteEnabled: enabled);
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettingsState>(
      SettingsController.new,
    );

/// 表示単位。ウィジェットから頻繁に参照するのでショートカットを用意する。
final distanceUnitProvider = Provider(
  (ref) => ref.watch(settingsProvider.select((s) => s.distanceUnit)),
);
final fuelEconomyUnitProvider = Provider(
  (ref) => ref.watch(settingsProvider.select((s) => s.fuelEconomyUnit)),
);

// --- 車種カタログ -----------------------------------------------------------

/// 同梱の車種カタログ。アセットから1回だけ読んで保持する。
///
/// 数百件の JSON をパースするので、画面を開くたびに読み直さないよう
/// `Provider` に載せてキャッシュする。
final vehicleCatalogProvider = FutureProvider<VehicleCatalog>((ref) async {
  final source = await rootBundle.loadString(
    'assets/catalog/vehicle_catalog.json',
  );
  return VehicleCatalog.parse(source);
});

// --- 車両 -------------------------------------------------------------------

final vehiclesProvider = StreamProvider<List<Vehicle>>(
  (ref) => ref.watch(vehicleRepositoryProvider).watchAll(),
);

final archivedVehiclesProvider = StreamProvider<List<Vehicle>>(
  (ref) => ref
      .watch(vehicleRepositoryProvider)
      .watchAll(includeArchived: true)
      .map((all) => all.where((v) => v.isArchived).toList()),
);

/// 現在選択中の車両。
///
/// 設定に保存された id が消えている（車両を削除した等）場合は、
/// 先頭の車両にフォールバックする。null になるのは1台も無いときだけ。
final currentVehicleProvider = Provider<Vehicle?>((ref) {
  final vehicles = ref.watch(vehiclesProvider).value;
  if (vehicles == null || vehicles.isEmpty) return null;

  final selectedId = ref.watch(
    settingsProvider.select((s) => s.selectedVehicleId),
  );
  return vehicles.firstWhereOrNull((v) => v.id == selectedId) ??
      vehicles.first;
});

final currentVehicleIdProvider = Provider<String?>(
  (ref) => ref.watch(currentVehicleProvider)?.id,
);

final vehicleProvider = StreamProvider.family<Vehicle?, String>(
  (ref, id) => ref.watch(vehicleRepositoryProvider).watchById(id),
);

final vehiclePartSpecProvider =
    StreamProvider.family<VehiclePartSpec?, String>(
      (ref, vehicleId) =>
          ref.watch(vehicleRepositoryProvider).watchPartSpec(vehicleId),
    );

// --- 給油・燃費 -------------------------------------------------------------

/// 給油記録（オドメーター昇順）。
final fuelRecordsProvider = StreamProvider.family<List<FuelRecord>, String>(
  (ref, vehicleId) =>
      ref.watch(fuelRepositoryProvider).watchByVehicle(vehicleId),
);

final fuelEconomyProvider =
    StreamProvider.family<FuelEconomySummary, String>(
      (ref, vehicleId) =>
          ref.watch(fuelRepositoryProvider).watchEconomy(vehicleId),
    );

// --- 消耗品・整備 -----------------------------------------------------------

/// 消耗品のステータス一覧。緊急度の高い順に並んでいる。
final maintenanceItemViewsProvider =
    StreamProvider.family<List<MaintenanceItemView>, String>(
      (ref, vehicleId) =>
          ref.watch(maintenanceRepositoryProvider).watchItemViews(vehicleId),
    );

/// 無効化したものも含む全消耗品。設定画面で使う。
final allMaintenanceItemsProvider =
    StreamProvider.family<List<MaintenanceItem>, String>(
      (ref, vehicleId) => ref
          .watch(maintenanceRepositoryProvider)
          .watchItems(vehicleId, onlyEnabled: false),
    );

final maintenanceRecordsProvider =
    StreamProvider.family<List<MaintenanceRecord>, String>(
      (ref, vehicleId) =>
          ref.watch(maintenanceRepositoryProvider).watchRecords(vehicleId),
    );

/// 「この消耗品にはこれを使う」の登録。第一候補が先頭に来る。
final partPresetsProvider = StreamProvider.family<List<PartPreset>, String>(
  (ref, maintenanceItemId) =>
      ref.watch(maintenanceRepositoryProvider).watchPresets(maintenanceItemId),
);

// --- 期限 -------------------------------------------------------------------

final legalEventsProvider =
    StreamProvider.family<List<LegalEventView>, String>(
      (ref, vehicleId) =>
          ref.watch(legalEventRepositoryProvider).watchByVehicle(vehicleId),
    );

// --- コスト -----------------------------------------------------------------

final expensesProvider = StreamProvider.family<List<Expense>, String>(
  (ref, vehicleId) =>
      ref.watch(costRepositoryProvider).watchExpenses(vehicleId),
);

/// コスト集計の対象期間。
enum CostPeriod {
  thisMonth('今月'),
  thisYear('今年'),
  lastYear('昨年'),
  last12Months('直近12ヶ月'),
  all('全期間');

  const CostPeriod(this.label);
  final String label;
}

final costPeriodProvider = NotifierProvider<CostPeriodController, CostPeriod>(
  CostPeriodController.new,
);

class CostPeriodController extends Notifier<CostPeriod> {
  @override
  CostPeriod build() => CostPeriod.last12Months;

  void set(CostPeriod period) => state = period;
}
