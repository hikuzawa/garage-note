import 'dart:convert';

import 'package:drift/drift.dart';

import '../database.dart';

part 'settings_dao.g.dart';

/// アプリ設定のキー。文字列の直書きを避けるためここに集約する。
abstract final class SettingKeys {
  static const selectedVehicleId = 'selected_vehicle_id';
  static const themeMode = 'theme_mode';
  static const appLanguage = 'app_language';
  static const distanceUnit = 'distance_unit';
  static const fuelEconomyUnit = 'fuel_economy_unit';
  static const notificationEnabled = 'notification_enabled';
  static const notificationDaysBefore = 'notification_days_before';
  static const notificationHour = 'notification_hour';
  static const notificationMinute = 'notification_minute';
  static const onboardingCompleted = 'onboarding_completed';
  static const paceWindowDays = 'pace_window_days';
  static const affiliateDialogSuppressed = 'affiliate_dialog_suppressed';

  /// カテゴリ別の「パーツを探す」タップ数（端末内のみ、外部送信しない）。
  static const partsLinkTapCounts = 'parts_link_tap_counts';

  /// アプリを開いた回数（レビュー依頼の判定に使う）。
  static const appOpenCount = 'app_open_count';

  /// レビューを依頼した回数。しつこくならないよう、生涯の上限を設けるために使う。
  static const reviewPromptCount = 'review_prompt_count';

  /// 最後にレビューを依頼した日時（ISO8601）。次の依頼までの間隔を空けるために使う。
  static const lastReviewPromptAt = 'last_review_prompt_at';

  /// Pro版（買い切り）を購入済みか。ストアへの問い合わせ結果をキャッシュする。
  static const isPro = 'is_pro';

  /// 前回つないだ OBD2 アダプタ。次回から探し直さず自動でつなぐために覚える。
  static const obdLastDeviceId = 'obd_last_device_id';
  static const obdLastDeviceName = 'obd_last_device_name';

  /// 画面を開いたときに自動でアダプタへつなぐか。
  static const obdAutoConnect = 'obd_auto_connect';

  /// つないでいる間、計測値を自動で記録するか。
  static const obdAutoLog = 'obd_auto_log';

  /// 自動記録の間隔（秒）。短くするほど細かく残るがDBが太る。
  static const obdLogIntervalSeconds = 'obd_log_interval_seconds';

  /// 計測値を何日ぶん残すか。古いものは自動で消す。
  static const obdRetentionDays = 'obd_retention_days';

  /// クルマ点検カルテの重点確認チェック状態（車両ID別 JSON `List<String>`）。
  static String kurumaKarteChecked(String vehicleId) =>
      'kuruma_karte_checked_$vehicleId';

  /// 愛車アイコンの表示形状（車両ID別 String）。
  static String vehicleIconShape(String vehicleId) =>
      'vehicle_icon_shape_$vehicleId';
}

@DriftAccessor(tables: [AppSettings])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  /// 値は JSON 文字列として保存する。
  Future<Object?> read(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    if (row == null) return null;
    return jsonDecode(row.value);
  }

  Future<T?> readAs<T>(String key) async {
    final value = await read(key);
    return value is T ? value : null;
  }

  Future<void> write(String key, Object? value) => into(appSettings).insertOnConflictUpdate(
    AppSettingsCompanion.insert(key: key, value: jsonEncode(value)),
  );

  Future<void> remove(String key) =>
      (delete(appSettings)..where((t) => t.key.equals(key))).go();

  Stream<Object?> watch(String key) =>
      (select(appSettings)..where((t) => t.key.equals(key)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : jsonDecode(row.value));

  /// 全設定の一括読み出し。起動時に1回だけ呼ぶ。
  Future<Map<String, Object?>> readAll() async {
    final rows = await select(appSettings).get();
    return {for (final row in rows) row.key: jsonDecode(row.value)};
  }
}
