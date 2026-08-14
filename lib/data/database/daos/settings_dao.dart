import 'dart:convert';

import 'package:drift/drift.dart';

import '../database.dart';

part 'settings_dao.g.dart';

/// アプリ設定のキー。文字列の直書きを避けるためここに集約する。
abstract final class SettingKeys {
  static const selectedVehicleId = 'selected_vehicle_id';
  static const themeMode = 'theme_mode';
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

  /// レビューを依頼済みか。実際に評価したかは OS からは分からないため、
  /// 一度依頼したらこのフラグで以後は出さない。
  static const reviewRequested = 'review_requested';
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
