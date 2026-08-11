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

    await _notifications.reschedule(
      reminders: await collect(),
      daysBefore: settings.notificationDaysBefore,
      hour: settings.notificationHour,
      minute: settings.notificationMinute,
      enabled: settings.notificationEnabled,
    );
  }

  /// 通知対象を集める。アーカイブ済みの車両は対象外。
  Future<List<ScheduledReminder>> collect() async {
    final reminders = <ScheduledReminder>[];

    for (final vehicle in await _vehicles.getAll()) {
      for (final view in await _legalEvents.getByVehicle(vehicle.id)) {
        final due = view.event.dueDate;
        if (due == null) continue;
        reminders.add(
          ScheduledReminder(
            key: 'legal:${view.event.id}',
            title: '${vehicle.name}：${view.displayName}',
            body: '期限が近づいています',
            dueDate: due,
          ),
        );
      }

      for (final view in await _maintenance.itemViews(vehicle.id)) {
        final due = view.forecast.effectiveDueDate;
        if (due == null) continue;
        // 予測が粗い（走行記録がほとんどない）ものは通知しない。
        // 根拠の薄い通知は信頼を損なうため。
        if (view.forecast.isRoughEstimate) continue;
        reminders.add(
          ScheduledReminder(
            key: 'maintenance:${view.item.id}',
            title: '${vehicle.name}：${view.displayName}',
            body: '交換時期が近づいています',
            dueDate: due,
          ),
        );
      }
    }

    return reminders;
  }
}
