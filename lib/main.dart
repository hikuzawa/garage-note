import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'data/database/database.dart';
import 'data/repositories/settings_repository.dart';
import 'services/notification_service.dart';
import 'services/reminder_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 日本語・英語の日付書式（曜日など）を使うために必要。
  await initializeDateFormatting('ja');
  await initializeDateFormatting('en');

  // google_mobile_ads は Web 未対応。
  if (!kIsWeb) {
    unawaited(MobileAds.instance.initialize());
  }

  final database = AppDatabase();

  // 設定を非同期で読むとテーマが一瞬ちらつくので、起動前に読み切る。
  final settings = await SettingsRepository(database).load();

  runApp(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(database),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const _Bootstrap(child: GarageNoteApp()),
    ),
  );
}

/// 起動後にバックグラウンドで走らせる初期化。
///
/// UI の表示をブロックしないよう、最初のフレームの後に実行する。
class _Bootstrap extends ConsumerStatefulWidget {
  const _Bootstrap({required this.child});

  final Widget child;

  @override
  ConsumerState<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends ConsumerState<_Bootstrap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleReminders());
  }

  /// 通知を予約し直す。
  ///
  /// 消耗品の予測日は走行ペースで動くため、起動のたびに作り直す。
  Future<void> _scheduleReminders() async {
    final settings = ref.read(settingsProvider);
    if (!settings.notificationEnabled) return;

    final scheduler = ReminderScheduler(
      vehicles: ref.read(vehicleRepositoryProvider),
      maintenance: ref.read(maintenanceRepositoryProvider),
      legalEvents: ref.read(legalEventRepositoryProvider),
      notifications: NotificationService(),
    );

    // 通知の予約に失敗しても、アプリ本体は使えるべき。
    try {
      await scheduler.refresh(settings);
    } on Object catch (error, stack) {
      debugPrint('通知の予約に失敗しました: $error\n$stack');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
