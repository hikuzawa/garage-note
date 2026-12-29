import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:rxdart/rxdart.dart';

import '../data/database/database.dart';
import '../data/repositories/cost_repository.dart';
import '../data/repositories/fuel_repository.dart';
import '../data/repositories/legal_event_repository.dart';
import '../data/repositories/maintenance_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/vehicle_repository.dart';
import '../domain/models/kuruma_karte_catalog.dart';
import '../domain/models/vehicle_catalog.dart';
import '../domain/services/fuel_economy_calculator.dart';
import '../domain/services/pace_estimator.dart';
import '../services/purchases/pro_purchase_service.dart';
import '../services/review_prompt_service.dart';
import '../services/vehicle_icon_service.dart';

/// 無料版で登録できる車両の上限。Proで解放される。
const freeVehicleLimit = 2;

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
final reviewPromptServiceProvider = Provider(
  (ref) => ReviewPromptService(ref.watch(settingsRepositoryProvider)),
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

  Future<void> setAppLanguage(AppLanguage language) async {
    await _repo.setAppLanguage(language);
    state = state.copyWith(appLanguage: language);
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

  Future<void> setIsPro({required bool isPro}) async {
    await _repo.setIsPro(isPro: isPro);
    state = state.copyWith(isPro: isPro);
  }

  /// つないだアダプタを覚える。次に画面を開いたとき自動でつなぐために使う。
  Future<void> rememberObdDevice({
    required String id,
    required String name,
  }) async {
    await _repo.setObdLastDevice(id: id, name: name);
    state = state.copyWith(obdLastDeviceId: id, obdLastDeviceName: name);
  }

  /// 覚えたアダプタを忘れる。別のアダプタに替えたときに使う。
  Future<void> forgetObdDevice() async {
    await _repo.setObdLastDevice();
    state = state.copyWith(clearObdLastDevice: true);
  }

  Future<void> setObdAutoConnect({required bool enabled}) async {
    await _repo.setObdAutoConnect(enabled: enabled);
    state = state.copyWith(obdAutoConnect: enabled);
  }

  Future<void> setObdAutoLog({required bool enabled}) async {
    await _repo.setObdAutoLog(enabled: enabled);
    state = state.copyWith(obdAutoLog: enabled);
  }

  Future<void> setObdLogIntervalSeconds(int seconds) async {
    await _repo.setObdLogIntervalSeconds(seconds);
    state = state.copyWith(obdLogIntervalSeconds: seconds);
  }

  Future<void> setObdRetentionDays(int days) async {
    await _repo.setObdRetentionDays(days);
    state = state.copyWith(obdRetentionDays: days);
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

/// 姉妹Web「クルマ点検カルテ（kuruma-karte.pages.dev）」の50型式データ。
final kurumaKarteCatalogProvider = FutureProvider<KurumaKarteCatalog>((
  ref,
) async {
  final source = await rootBundle.loadString(
    'assets/catalog/kuruma_karte_50.json',
  );
  return KurumaKarteCatalog.parse(source);
});

/// 車両ごとの走行ペース（月間 km 算出用）。
final vehiclePaceProvider = StreamProvider.family<PaceEstimate, String>((
  ref,
  vehicleId,
) {
  final db = ref.watch(databaseProvider);
  return Rx.combineLatest2(
    db.vehicleDao.watchById(vehicleId),
    db.odometerDao.watchByVehicle(vehicleId),
    (Vehicle? vehicle, List<OdometerReading> readings) {
      if (vehicle == null) {
        return const PaceEstimate(
          kmPerDay: PaceEstimator.defaultKmPerYear / 365.25,
          source: PaceSource.fallbackDefault,
        );
      }
      return PaceEstimator.estimate(
        readings: readings
            .map(
              (r) => OdometerPoint(
                recordedAt: r.recordedAt,
                odometerKm: r.odometerKm,
              ),
            )
            .toList(),
        now: DateTime.now(),
        purchaseDate: vehicle.purchaseDate,
        purchaseOdometerKm: vehicle.purchaseOdometerKm,
        currentOdometerKm: vehicle.currentOdometerKm,
      );
    },
  );
});

/// 点検カルテの重点確認ポイントのチェック状態。
final kurumaKarteCheckedProvider = StreamProvider.family<Set<String>, String>(
  (ref, vehicleId) =>
      ref.watch(settingsRepositoryProvider).watchKurumaKarteChecked(vehicleId),
);

/// 愛車アイコンの表示形状（未設定時は角丸スクエア）。
final vehicleIconShapeProvider =
    StreamProvider.family<VehicleIconShape, String>(
      (ref, vehicleId) => ref
          .watch(settingsRepositoryProvider)
          .watchVehicleIconShape(vehicleId)
          .map(VehicleIconShape.fromName),
    );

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

// --- Pro購入（買い切り） -----------------------------------------------------

final proPurchaseServiceProvider = Provider((ref) => ProPurchaseService());

/// ストアに問い合わせた商品情報（価格表示に使う）。
final proProductProvider = FutureProvider<ProductDetails?>(
  (ref) => ref.watch(proPurchaseServiceProvider).queryProduct(),
);

enum ProPurchaseStatus { idle, purchasing, error }

/// 購入フローの状態と、失敗したときのストア側の理由。
///
/// 理由を捨てると原因の切り分けができない。実際、Sandbox アカウント未設定で
/// 購入が進まないことがあったが、画面には「エラーが発生しました」としか
/// 出ずに原因が分からなかった。
@immutable
class ProPurchaseState {
  const ProPurchaseState({this.status = ProPurchaseStatus.idle, this.message});

  final ProPurchaseStatus status;

  /// ストアが返した説明。開発者向けの英語のこともあるが、
  /// 何も出ないよりは切り分けの助けになる。
  final String? message;

  bool get isPurchasing => status == ProPurchaseStatus.purchasing;
  bool get hasError => status == ProPurchaseStatus.error;
}

/// 購入フローの進行状況。購入・復元が成功すると settingsProvider.isPro を更新する。
class ProPurchaseController extends Notifier<ProPurchaseState> {
  StreamSubscription<List<PurchaseDetails>>? _sub;

  @override
  ProPurchaseState build() {
    final service = ref.watch(proPurchaseServiceProvider);
    _sub = service.purchaseStream.listen(_onPurchaseUpdate);
    ref.onDispose(() => _sub?.cancel());
    return const ProPurchaseState();
  }

  Future<void> buy(ProductDetails product) async {
    state = const ProPurchaseState(status: ProPurchaseStatus.purchasing);
    try {
      await ref.read(proPurchaseServiceProvider).buy(product);
    } on Object catch (e) {
      state = ProPurchaseState(
        status: ProPurchaseStatus.error,
        message: e.toString(),
      );
    }
  }

  /// Apple の審査要件：購入導線には必ず「復元」も置く。
  Future<void> restore() async {
    state = const ProPurchaseState(status: ProPurchaseStatus.purchasing);
    try {
      await ref.read(proPurchaseServiceProvider).restorePurchases();
    } on Object catch (e) {
      state = ProPurchaseState(
        status: ProPurchaseStatus.error,
        message: e.toString(),
      );
    }
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    final service = ref.read(proPurchaseServiceProvider);
    for (final purchase in purchases) {
      if (purchase.productID == proProductId) {
        switch (purchase.status) {
          case PurchaseStatus.pending:
            state = const ProPurchaseState(
              status: ProPurchaseStatus.purchasing,
            );
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            await ref.read(settingsProvider.notifier).setIsPro(isPro: true);
            state = const ProPurchaseState();
          case PurchaseStatus.error:
            state = ProPurchaseState(
              status: ProPurchaseStatus.error,
              message: purchase.error?.message,
            );
          case PurchaseStatus.canceled:
            // 自分でやめたのだからエラー扱いしない。
            state = const ProPurchaseState();
        }
      }
      if (purchase.pendingCompletePurchase) {
        await service.completePurchase(purchase);
      }
    }
  }
}

final proPurchaseControllerProvider =
    NotifierProvider<ProPurchaseController, ProPurchaseState>(
      ProPurchaseController.new,
    );
