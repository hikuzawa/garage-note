import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/date_utils.dart';

/// 予約する通知1件。
class ScheduledReminder {
  const ScheduledReminder({
    required this.key,
    required this.title,
    required this.body,
    required this.dueDate,
  });

  /// 通知 ID の生成元。`種別:対象id` の形にしておく。
  final String key;

  final String title;
  final String body;

  /// 期限日。ここから「◯日前」を引いて通知日を決める。
  final DateTime dueDate;
}

/// ローカル通知の予約。サーバーは使わない。
///
/// 消耗品の予測日は走行ペースの変化で動くため、
/// **毎回すべてキャンセルして作り直す**。差分更新より単純で破綻しない。
///
/// 詳細は `docs/04-計算ロジック.md` §7。
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  /// iOS の同時スケジュール上限が 64件。それに合わせて全体を絞る。
  static const maxScheduled = 60;

  static const _channelId = 'garage_note_reminders';
  static const _channelName = '期限のお知らせ';

  bool _initialized = false;

  /// Web ではローカル通知を予約できない。
  /// 代わりにダッシュボード上のバナーで知らせる。
  bool get isSupported => !kIsWeb;

  Future<void> initialize() async {
    if (_initialized || !isSupported) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } on Object {
      // タイムゾーンが取れなくても、通知以外の機能は動かしたい。
      // UTC のままだと通知時刻がずれるが、起動を止めるほどではない。
      tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          // 起動直後にいきなり権限を聞かない。
          // 通知を有効にするタイミングで requestPermissions() を呼ぶ。
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );

    _initialized = true;
  }

  /// 通知の権限を要求する。設定でオンにしたときに呼ぶ。
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    await initialize();

    if (defaultTargetPlatform == TargetPlatform.android) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      return granted ?? false;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final granted = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return granted ?? false;
    }

    return false;
  }

  /// 予約済みの通知をすべて作り直す。
  ///
  /// [daysBefore] は「何日前に通知するか」のリスト。
  Future<void> reschedule({
    required List<ScheduledReminder> reminders,
    required List<int> daysBefore,
    required int hour,
    required int minute,
    required bool enabled,
  }) async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancelAll();
    if (!enabled || reminders.isEmpty || daysBefore.isEmpty) return;

    final now = tz.TZDateTime.now(tz.local);
    final pending = <(tz.TZDateTime, ScheduledReminder, int)>[];

    for (final reminder in reminders) {
      for (final days in daysBefore) {
        final date = dateOnly(reminder.dueDate).subtract(Duration(days: days));
        final at = tz.TZDateTime(
          tz.local,
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );
        // 過ぎている通知は予約できない。
        if (!at.isAfter(now)) continue;
        pending.add((at, reminder, days));
      }
    }

    // OS の上限があるので、近いものから優先して埋める。
    pending.sort((a, b) => a.$1.compareTo(b.$1));

    for (final (at, reminder, days) in pending.take(maxScheduled)) {
      await _plugin.zonedSchedule(
        id: _idFor(reminder.key, days),
        title: reminder.title,
        body: '${reminder.body}（${days == 1 ? "明日" : "$days日後"}）',
        scheduledDate: at,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: '車検やオイル交換などの期限が近づいたときにお知らせします',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    }
  }

  Future<void> cancelAll() async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancelAll();
  }

  /// 対象と日数から 32bit の通知 ID を作る。
  ///
  /// 再予約のたびに同じ対象が同じ ID になるようにして、重複を防ぐ。
  static int _idFor(String key, int daysBefore) =>
      '$key#$daysBefore'.hashCode & 0x7fffffff;
}
