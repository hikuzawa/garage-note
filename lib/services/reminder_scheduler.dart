import 'dart:ui';

import '../core/app_l10n.dart';
import '../data/database/database.dart';
import '../data/repositories/legal_event_repository.dart';
import '../data/repositories/maintenance_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/vehicle_repository.dart';
import 'notification_service.dart';

/// 全車両の期限を集めて、通知を予約し直す。
///
/// アプリ起動時とデータ更新時に呼ぶ。
/// 消耗品の予測日は走行ペースで動くので、その都度作り直すのが正しい。
class ReminderScheduler {
  ReminderScheduler({
    required VehicleRepository vehicles,
    required MaintenanceRepository maintenance,
    required LegalEventRepository legalEvents,
    required NotificationService notifications,
  }) : _vehicles = vehicles,
       _maintenance = maintenance,
       _legalEvents = legalEvents,
       _notifications = notifications;

  final VehicleRepository _vehicles;
  final MaintenanceRepository _maintenance;
  final LegalEventRepository _legalEvents;
  final NotificationService _notifications;

  Future<void> refresh(AppSettingsState settings) async {
    if (!_notifications.isSupported) return;

    final locale = switch (settings.appLanguage) {
      AppLanguage.ja => const Locale('ja'),
      AppLanguage.en => const Locale('en'),
      AppLanguage.system => PlatformDispatcher.instance.locale,
    };

    await _notifications.reschedule(
      reminders: await collect(locale: locale),
      daysBefore: settings.notificationDaysBefore,
      hour: settings.notificationHour,
      minute: settings.notificationMinute,
      enabled: settings.notificationEnabled,
    );
  }

  /// 通知対象を集める。アーカイブ済みの車両は対象外。
  Future<List<ScheduledReminder>> collect({Locale? locale}) async {
    final l10n = AppL10n(locale ?? const Locale('ja'));
    final reminders = <ScheduledReminder>[];

    for (final vehicle in await _vehicles.getAll()) {
      for (final view in await _legalEvents.getByVehicle(vehicle.id)) {
        final due = view.event.dueDate;
        if (due == null) continue;
        final name = l10n.legalEventName(view.event);
        reminders.add(
          ScheduledReminder(
            key: 'legal:${view.event.id}',
            title: l10n.isJapanese
                ? '${vehicle.name}：$name'
                : '${vehicle.name}: $name',
            body: l10n.t('期限が近づいています', 'Due date is approaching'),
            dueDate: due,
          ),
        );
      }

      for (final view in await _maintenance.itemViews(vehicle.id)) {
        final due = view.forecast.effectiveDueDate;
        if (due == null) continue;
        if (view.forecast.isRoughEstimate) continue;
        final name = l10n.maintenanceItemName(view.item);
        reminders.add(
          ScheduledReminder(
            key: 'maintenance:${view.item.id}',
            title: l10n.isJapanese
                ? '${vehicle.name}：$name'
                : '${vehicle.name}: $name',
            body: l10n.t('交換時期が近づいています', 'Maintenance due soon'),
            dueDate: due,
          ),
        );
      }
    }

    return reminders;
  }
}
