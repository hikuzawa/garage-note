import 'package:flutter/material.dart';

import '../database/daos/settings_dao.dart';
import '../database/database.dart';

/// アプリ設定のスナップショット。
///
/// 個別に読むと非同期だらけになるので、起動時にまとめて読んで
/// これ1つを Riverpod に載せる。
@immutable
class AppSettingsState {
  const AppSettingsState({
    this.selectedVehicleId,
    this.themeMode = ThemeMode.system,
    this.appLanguage = AppLanguage.system,
    this.distanceUnit = DistanceUnit.km,
    this.fuelEconomyUnit = FuelEconomyUnit.kmPerLiter,
    this.notificationEnabled = true,
    this.notificationDaysBefore = defaultNotificationDaysBefore,
    this.notificationHour = 9,
    this.notificationMinute = 0,
    this.onboardingCompleted = false,
    this.paceWindowDays = 180,
    this.affiliateDialogSuppressed = false,
    this.isPro = false,
    this.obdLastDeviceId,
    this.obdLastDeviceName,
    this.obdAutoConnect = true,
    this.obdAutoLog = true,
    this.obdLogIntervalSeconds = defaultObdLogIntervalSeconds,
    this.obdRetentionDays = defaultObdRetentionDays,
  });

  /// 自動記録の既定間隔。
  ///
  /// 計器の更新（数百ms）ごとに書くとDBが一気に太るので、記録はもっと粗くする。
  /// 30秒なら1時間の走行で120行程度に収まり、変化を追うには十分。
  static const defaultObdLogIntervalSeconds = 30;

  /// 計測値を残す期間の既定値。
  ///
  /// 無期限に貯めるとDBが際限なく太るうえ、古い生データはほとんど見返さない。
  /// 消えて困るならCSVに書き出す導線がある。
  static const defaultObdRetentionDays = 180;

  /// 既定の通知タイミング。
  static const defaultNotificationDaysBefore = [60, 30, 14, 7, 1];

  final String? selectedVehicleId;
  final ThemeMode themeMode;
  final AppLanguage appLanguage;
  final DistanceUnit distanceUnit;
  final FuelEconomyUnit fuelEconomyUnit;
  final bool notificationEnabled;
  final List<int> notificationDaysBefore;
  final int notificationHour;
  final int notificationMinute;
  final bool onboardingCompleted;
  final int paceWindowDays;
  final bool affiliateDialogSuppressed;
  final bool isPro;

  /// 前回つないだアダプタ。自動接続の宛先。
  final String? obdLastDeviceId;
  final String? obdLastDeviceName;

  final bool obdAutoConnect;
  final bool obdAutoLog;
  final int obdLogIntervalSeconds;
  final int obdRetentionDays;

  TimeOfDay get notificationTime =>
      TimeOfDay(hour: notificationHour, minute: notificationMinute);

  AppSettingsState copyWith({
    String? selectedVehicleId,
    bool clearSelectedVehicle = false,
    ThemeMode? themeMode,
    AppLanguage? appLanguage,
    DistanceUnit? distanceUnit,
    FuelEconomyUnit? fuelEconomyUnit,
    bool? notificationEnabled,
    List<int>? notificationDaysBefore,
    int? notificationHour,
    int? notificationMinute,
    bool? onboardingCompleted,
    int? paceWindowDays,
    bool? affiliateDialogSuppressed,
    bool? isPro,
    String? obdLastDeviceId,
    String? obdLastDeviceName,
    bool clearObdLastDevice = false,
    bool? obdAutoConnect,
    bool? obdAutoLog,
    int? obdLogIntervalSeconds,
    int? obdRetentionDays,
  }) => AppSettingsState(
    selectedVehicleId: clearSelectedVehicle
        ? null
        : (selectedVehicleId ?? this.selectedVehicleId),
    themeMode: themeMode ?? this.themeMode,
    appLanguage: appLanguage ?? this.appLanguage,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    fuelEconomyUnit: fuelEconomyUnit ?? this.fuelEconomyUnit,
    notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    notificationDaysBefore:
        notificationDaysBefore ?? this.notificationDaysBefore,
    notificationHour: notificationHour ?? this.notificationHour,
    notificationMinute: notificationMinute ?? this.notificationMinute,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    paceWindowDays: paceWindowDays ?? this.paceWindowDays,
    affiliateDialogSuppressed:
        affiliateDialogSuppressed ?? this.affiliateDialogSuppressed,
    isPro: isPro ?? this.isPro,
    obdLastDeviceId: clearObdLastDevice
        ? null
        : (obdLastDeviceId ?? this.obdLastDeviceId),
    obdLastDeviceName: clearObdLastDevice
        ? null
        : (obdLastDeviceName ?? this.obdLastDeviceName),
    obdAutoConnect: obdAutoConnect ?? this.obdAutoConnect,
    obdAutoLog: obdAutoLog ?? this.obdAutoLog,
    obdLogIntervalSeconds:
        obdLogIntervalSeconds ?? this.obdLogIntervalSeconds,
    obdRetentionDays: obdRetentionDays ?? this.obdRetentionDays,
  );
}

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  SettingsDao get _dao => _db.settingsDao;

  Future<AppSettingsState> load() async {
    final raw = await _dao.readAll();

    return AppSettingsState(
      selectedVehicleId: raw[SettingKeys.selectedVehicleId] as String?,
      themeMode: _enumByName(
        ThemeMode.values,
        raw[SettingKeys.themeMode],
        ThemeMode.system,
      ),
      appLanguage: _enumByName(
        AppLanguage.values,
        raw[SettingKeys.appLanguage],
        AppLanguage.system,
      ),
      distanceUnit: _enumByName(
        DistanceUnit.values,
        raw[SettingKeys.distanceUnit],
        DistanceUnit.km,
      ),
      fuelEconomyUnit: _enumByName(
        FuelEconomyUnit.values,
        raw[SettingKeys.fuelEconomyUnit],
        FuelEconomyUnit.kmPerLiter,
      ),
      notificationEnabled:
          raw[SettingKeys.notificationEnabled] as bool? ?? true,
      notificationDaysBefore:
          (raw[SettingKeys.notificationDaysBefore] as List?)
              ?.cast<int>()
              .toList() ??
          AppSettingsState.defaultNotificationDaysBefore,
      notificationHour: raw[SettingKeys.notificationHour] as int? ?? 9,
      notificationMinute: raw[SettingKeys.notificationMinute] as int? ?? 0,
      onboardingCompleted:
          raw[SettingKeys.onboardingCompleted] as bool? ?? false,
      paceWindowDays: raw[SettingKeys.paceWindowDays] as int? ?? 180,
      affiliateDialogSuppressed:
          raw[SettingKeys.affiliateDialogSuppressed] as bool? ?? false,
      isPro: raw[SettingKeys.isPro] as bool? ?? false,
      obdLastDeviceId: raw[SettingKeys.obdLastDeviceId] as String?,
      obdLastDeviceName: raw[SettingKeys.obdLastDeviceName] as String?,
      obdAutoConnect: raw[SettingKeys.obdAutoConnect] as bool? ?? true,
      obdAutoLog: raw[SettingKeys.obdAutoLog] as bool? ?? true,
      obdLogIntervalSeconds:
          raw[SettingKeys.obdLogIntervalSeconds] as int? ??
          AppSettingsState.defaultObdLogIntervalSeconds,
      obdRetentionDays:
          raw[SettingKeys.obdRetentionDays] as int? ??
          AppSettingsState.defaultObdRetentionDays,
    );
  }

  Future<void> setSelectedVehicleId(String? id) =>
      _dao.write(SettingKeys.selectedVehicleId, id);

  Future<void> setThemeMode(ThemeMode mode) =>
      _dao.write(SettingKeys.themeMode, mode.name);

  Future<void> setAppLanguage(AppLanguage language) =>
      _dao.write(SettingKeys.appLanguage, language.name);

  Future<void> setDistanceUnit(DistanceUnit unit) =>
      _dao.write(SettingKeys.distanceUnit, unit.name);

  Future<void> setFuelEconomyUnit(FuelEconomyUnit unit) =>
      _dao.write(SettingKeys.fuelEconomyUnit, unit.name);

  Future<void> setNotificationEnabled({required bool enabled}) =>
      _dao.write(SettingKeys.notificationEnabled, enabled);

  Future<void> setNotificationDaysBefore(List<int> days) =>
      _dao.write(SettingKeys.notificationDaysBefore, days);

  Future<void> setNotificationTime(TimeOfDay time) async {
    await _dao.write(SettingKeys.notificationHour, time.hour);
    await _dao.write(SettingKeys.notificationMinute, time.minute);
  }

  Future<void> setOnboardingCompleted({required bool completed}) =>
      _dao.write(SettingKeys.onboardingCompleted, completed);

  Future<void> setPaceWindowDays(int days) =>
      _dao.write(SettingKeys.paceWindowDays, days);

  Future<void> setAffiliateDialogSuppressed({required bool suppressed}) =>
      _dao.write(SettingKeys.affiliateDialogSuppressed, suppressed);

  Future<void> setIsPro({required bool isPro}) =>
      _dao.write(SettingKeys.isPro, isPro);

  /// つないだアダプタを覚える。次回はこれを目印に自動でつなぐ。
  Future<void> setObdLastDevice({String? id, String? name}) async {
    await _dao.write(SettingKeys.obdLastDeviceId, id);
    await _dao.write(SettingKeys.obdLastDeviceName, name);
  }

  Future<void> setObdAutoConnect({required bool enabled}) =>
      _dao.write(SettingKeys.obdAutoConnect, enabled);

  Future<void> setObdAutoLog({required bool enabled}) =>
      _dao.write(SettingKeys.obdAutoLog, enabled);

  Future<void> setObdLogIntervalSeconds(int seconds) =>
      _dao.write(SettingKeys.obdLogIntervalSeconds, seconds);

  Future<void> setObdRetentionDays(int days) =>
      _dao.write(SettingKeys.obdRetentionDays, days);

  /// 「パーツを探す」のタップ数。端末内にのみ保持し、外部には送らない。
  Future<void> incrementPartsLinkTap(MaintenanceCategory category) async {
    final raw =
        (await _dao.read(SettingKeys.partsLinkTapCounts) as Map?) ?? const {};
    final counts = raw.map((k, v) => MapEntry(k as String, v as int));
    counts.update(category.name, (v) => v + 1, ifAbsent: () => 1);
    await _dao.write(SettingKeys.partsLinkTapCounts, counts);
  }

  Future<Map<String, int>> partsLinkTapCounts() async {
    final raw =
        (await _dao.read(SettingKeys.partsLinkTapCounts) as Map?) ?? const {};
    return raw.map((k, v) => MapEntry(k as String, v as int));
  }

  /// アプリを開いた回数を1増やして、増やした後の値を返す。
  Future<int> incrementAppOpenCount() async {
    final next = ((await _dao.readAs<int>(SettingKeys.appOpenCount)) ?? 0) + 1;
    await _dao.write(SettingKeys.appOpenCount, next);
    return next;
  }

  Future<int> appOpenCount() async =>
      (await _dao.readAs<int>(SettingKeys.appOpenCount)) ?? 0;

  Future<int> reviewPromptCount() async =>
      (await _dao.readAs<int>(SettingKeys.reviewPromptCount)) ?? 0;

  Future<DateTime?> lastReviewPromptAt() async {
    final raw = await _dao.readAs<String>(SettingKeys.lastReviewPromptAt);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  /// レビュー依頼を1回行ったことを記録する（回数・最終日時）。
  Future<void> recordReviewPrompted() async {
    final count = await reviewPromptCount();
    await _dao.write(SettingKeys.reviewPromptCount, count + 1);
    await _dao.write(
      SettingKeys.lastReviewPromptAt,
      DateTime.now().toIso8601String(),
    );
  }

  /// クルマ点検カルテの重点確認ポイントのチェック状態。
  Stream<Set<String>> watchKurumaKarteChecked(String vehicleId) =>
      _dao.watch(SettingKeys.kurumaKarteChecked(vehicleId)).map((raw) {
        if (raw is List) {
          return raw.whereType<String>().toSet();
        }
        return <String>{};
      });

  Future<void> toggleKurumaKarteCheck(String vehicleId, String item) async {
    final key = SettingKeys.kurumaKarteChecked(vehicleId);
    final raw = await _dao.read(key);
    final current = raw is List
        ? raw.whereType<String>().toSet()
        : <String>{};
    if (current.contains(item)) {
      current.remove(item);
    } else {
      current.add(item);
    }
    await _dao.write(key, current.toList());
  }

  /// 車両ごとの愛車アイコン形状。
  Stream<String?> watchVehicleIconShape(String vehicleId) =>
      _dao.watch(SettingKeys.vehicleIconShape(vehicleId)).map(
        (raw) => raw is String ? raw : null,
      );

  Future<void> setVehicleIconShape(String vehicleId, String shapeName) =>
      _dao.write(SettingKeys.vehicleIconShape(vehicleId), shapeName);

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? name,
    T fallback,
  ) {
    if (name is! String) return fallback;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }
}
