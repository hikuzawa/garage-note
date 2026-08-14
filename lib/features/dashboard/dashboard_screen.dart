import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/legal_event_repository.dart';
import '../../data/repositories/maintenance_repository.dart';
import '../../services/ads/banner_ad_slot.dart';
import '../shared/widgets.dart';

/// 「次にやること」1件。消耗品と法定イベントを同じ形に揃えて並べる。
class UpcomingAction {
  const UpcomingAction({
    required this.title,
    required this.status,
    required this.detail,
    required this.onTap,
    this.dueDate,
    this.isRough = false,
  });

  final String title;
  final MaintenanceStatus status;
  final String detail;
  final DateTime? dueDate;
  final bool isRough;
  final VoidCallback onTap;
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);

    return Scaffold(
      // 車両の追加・切り替え・管理はすべて車両セレクタに集約している。
      // 右上のアイコンだけだと何のボタンか分かりにくいため。
      appBar: AppBar(title: const VehicleSelector()),
      body: AsyncBuilder(
        value: vehiclesAsync,
        builder: (vehicles) {
          if (vehicles.isEmpty) return const _WelcomeView();
          final vehicle = ref.watch(currentVehicleProvider);
          if (vehicle == null) return const _WelcomeView();
          return _DashboardBody(vehicle: vehicle);
        },
      ),
    );
  }
}

/// 車両が1台もないときの画面。これがオンボーディングを兼ねる。
class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.garage_outlined,
    title: 'まずは車両を登録しましょう',
    message: '車検やオイル交換の時期、燃費、維持費を\nまとめて管理できるようになります。',
    action: FilledButton.icon(
      onPressed: () => context.push(Routes.vehicleNew),
      icon: const Icon(Icons.add),
      label: const Text('車両を登録する'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distanceUnit = ref.watch(distanceUnitProvider);
    final economyUnit = ref.watch(fuelEconomyUnitProvider);
    final economy = ref.watch(fuelEconomyProvider(vehicle.id)).value;
    final items = ref.watch(maintenanceItemViewsProvider(vehicle.id)).value;
    final events = ref.watch(legalEventsProvider(vehicle.id)).value;

    final actions = _collectActions(context, items, events);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _OdometerCard(vehicle: vehicle),
        const SizedBox(height: 16),
        _UpcomingCard(actions: actions),
        const SizedBox(height: 16),
        SectionCard(
          title: '燃費',
          icon: Icons.local_gas_station_outlined,
          trailing: TextButton(
            onPressed: () => context.go(Routes.fuel),
            child: const Text('記録を見る'),
          ),
          child: economy == null || !economy.hasData
              ? Text(
                  '${vehicle.fuelType.refuelLabel}の記録が2回分たまると燃費を計算します。',
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        label: '直近の平均',
                        value: Fmt.fuelEconomy(
                          economy.recentKmPerLiter,
                          unit: economyUnit,
                          isEv: vehicle.fuelType == FuelType.ev,
                        ),
                        sublabel: '最新5回',
                      ),
                    ),
                    Expanded(
                      child: StatTile(
                        label: '生涯平均',
                        value: Fmt.fuelEconomy(
                          economy.lifetimeKmPerLiter,
                          unit: economyUnit,
                          isEv: vehicle.fuelType == FuelType.ev,
                        ),
                        sublabel: '${economy.segments.length}区間',
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        _ThisMonthCostCard(vehicleId: vehicle.id),
        const SizedBox(height: 16),
        _QuickActions(vehicle: vehicle, distanceUnit: distanceUnit),
        const SizedBox(height: 16),
        const Center(child: BannerAdSlot()),
      ],
    );
  }

  /// 消耗品と法定イベントを1本のリストにまとめ、緊急度順に並べる。
  List<UpcomingAction> _collectActions(
    BuildContext context,
    List<MaintenanceItemView>? items,
    List<LegalEventView>? events,
  ) {
    final actions = <UpcomingAction>[];

    for (final view in items ?? const <MaintenanceItemView>[]) {
      // 「良好」なものはダッシュボードに出さない。埋もれるだけなので。
      if (!_isActionable(view.status)) continue;
      actions.add(
        UpcomingAction(
          title: view.displayName,
          status: view.status,
          detail: _maintenanceDetail(view),
          dueDate: view.forecast.effectiveDueDate,
          isRough: view.forecast.isRoughEstimate,
          onTap: () => context.go(Routes.maintenance),
        ),
      );
    }

    for (final view in events ?? const <LegalEventView>[]) {
      final days = view.remainingDays;
      if (days == null || days > 60) continue;
      actions.add(
        UpcomingAction(
          title: view.displayName,
          status: days < 0
              ? MaintenanceStatus.overdue
              : days <= 30
              ? MaintenanceStatus.dueSoon
              : MaintenanceStatus.caution,
          detail: '${Fmt.date(view.event.dueDate)}・${Fmt.remainingDays(days)}',
          dueDate: view.event.dueDate,
          onTap: () => context.push(Routes.reminders),
        ),
      );
    }

    actions.sort((a, b) {
      final byStatus = a.status.index.compareTo(b.status.index);
      if (byStatus != 0) return byStatus;
      if (a.dueDate == null) return 1;
      if (b.dueDate == null) return -1;
      return a.dueDate!.compareTo(b.dueDate!);
    });

    return actions;
  }

  static bool _isActionable(MaintenanceStatus status) =>
      status == MaintenanceStatus.overdue ||
      status == MaintenanceStatus.dueSoon ||
      status == MaintenanceStatus.caution;

  static String _maintenanceDetail(MaintenanceItemView view) {
    final parts = <String>[];
    final remainingKm = view.forecast.remainingKm;
    if (remainingKm != null) parts.add(Fmt.remainingDistance(remainingKm));
    final days = view.forecast.remainingDays;
    if (days != null) parts.add(Fmt.remainingDays(days));
    return parts.isEmpty ? '—' : parts.join('・');
  }
}

class _OdometerCard extends ConsumerWidget {
  const _OdometerCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(distanceUnitProvider);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(Routes.vehicleDetail(vehicle.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: context.colors.primaryContainer,
                child: Icon(
                  vehicleIcon(vehicle.kind),
                  color: context.colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        vehicle.maker,
                        vehicle.model,
                      ].whereType<String>().join(' ').trim().isEmpty
                          ? vehicle.kind.label
                          : [
                              vehicle.maker,
                              vehicle.model,
                            ].whereType<String>().join(' '),
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      Fmt.distance(vehicle.currentOdometerKm, unit: unit),
                      style: context.texts.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.actions});

  final List<UpcomingAction> actions;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) {
      return SectionCard(
        title: '次にやること',
        icon: Icons.event_note_outlined,
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: context.statusColors.ok,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'いま対応が必要なものはありません。',
                style: context.texts.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    // 多すぎると一覧の意味がなくなるので上位5件だけ。
    final shown = actions.take(5).toList();

    return SectionCard(
      title: '次にやること',
      icon: Icons.event_note_outlined,
      trailing: actions.length > shown.length
          ? Text(
              'ほか${actions.length - shown.length}件',
              style: context.texts.labelSmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          : null,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        children: [
          for (final action in shown)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: action.onTap,
              leading: Icon(
                StatusColors.iconFor(action.status),
                color: context.statusColors.forStatus(action.status),
              ),
              title: Text(action.title),
              subtitle: Text(
                action.isRough ? '${action.detail}（概算）' : action.detail,
              ),
              trailing: StatusChip(status: action.status, compact: true),
            ),
        ],
      ),
    );
  }
}

class _ThisMonthCostCard extends ConsumerWidget {
  const _ThisMonthCostCard({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 支出のどれかが変われば集計し直したいので、3つとも購読しておく。
    ref
      ..watch(fuelRecordsProvider(vehicleId))
      ..watch(maintenanceRecordsProvider(vehicleId))
      ..watch(expensesProvider(vehicleId));

    final now = DateTime.now();

    return SectionCard(
      title: '今月の維持費',
      icon: Icons.payments_outlined,
      trailing: TextButton(
        onPressed: () => context.go(Routes.costs),
        child: const Text('内訳を見る'),
      ),
      child: FutureBuilder(
        future: ref
            .read(costRepositoryProvider)
            .summarize(
              vehicleId: vehicleId,
              from: startOfMonth(now),
              to: now,
            ),
        builder: (context, snapshot) {
          final summary = snapshot.data;
          if (summary == null) {
            return const SizedBox(
              height: 48,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return Row(
            children: [
              Expanded(
                child: StatTile(
                  label: Fmt.yearMonth(now),
                  value: Fmt.yen(summary.total),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: '走行1kmあたり',
                  value: summary.costPerKm == null
                      ? '—'
                      : '¥${summary.costPerKm!.toStringAsFixed(1)}',
                  sublabel: summary.costPerKm == null ? '記録が不足' : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions({required this.vehicle, required this.distanceUnit});

  final Vehicle vehicle;
  final DistanceUnit distanceUnit;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => context.push(Routes.fuelNew),
          icon: const Icon(Icons.local_gas_station),
          label: Text(vehicle.fuelType.refuelLabel),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => context.push(Routes.maintenanceRecordNew),
          icon: const Icon(Icons.build_outlined),
          label: const Text('整備'),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => _updateOdometer(context, ref),
          icon: const Icon(Icons.speed),
          label: const Text('走行距離'),
        ),
      ),
    ],
  );

  Future<void> _updateOdometer(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(
      text: vehicle.currentOdometerKm.toStringAsFixed(0),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('走行距離を更新'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: '現在の走行距離',
            suffixText: distanceUnit.label,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(controller.text.trim())),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (value == null) return;
    await ref
        .read(vehicleRepositoryProvider)
        .recordOdometer(vehicle.id, value);
  }
}
