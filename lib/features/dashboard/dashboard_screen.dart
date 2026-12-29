import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/date_utils.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/legal_event_repository.dart';
import '../../data/repositories/maintenance_repository.dart';
import '../../domain/services/fuel_economy_calculator.dart';
import '../../services/ads/banner_ad_slot.dart';
import '../../services/vehicle_icon_service.dart';
import '../shared/widgets.dart';

/// 「次にやること」1件。消耗品と法定イベントを同じ形に揃えて並べる。
class UpcomingAction {
  const UpcomingAction({
    required this.title,
    required this.status,
    required this.detail,
    required this.onTap,
    this.dueDate,
    this.progress,
    this.isRough = false,
  });

  final String title;
  final MaintenanceStatus status;
  final String detail;
  final DateTime? dueDate;
  final double? progress;
  final bool isRough;
  final VoidCallback onTap;
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesAsync = ref.watch(vehiclesProvider);
    final vehicle = ref.watch(currentVehicleProvider);
    final items = vehicle == null
        ? null
        : ref.watch(maintenanceItemViewsProvider(vehicle.id)).value;
    final events = vehicle == null
        ? null
        : ref.watch(legalEventsProvider(vehicle.id)).value;
    final hasUrgent = _hasUrgentAction(items, events);

    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: const VehicleSelector(showQuickSwitchChips: true),
        actions: [
          if (vehicle != null) ...[
            IconButton(
              tooltip: l10n.t('車両一覧', 'Vehicles'),
              icon: const Icon(Icons.tune_rounded, size: 22),
              onPressed: () => context.push(Routes.vehicles),
            ),
            IconButton(
              tooltip: l10n.t('期限・リマインド', 'Deadlines & Reminders'),
              onPressed: () => context.push(Routes.reminders),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none_rounded, size: 24),
                  if (hasUrgent)
                    Positioned(
                      right: 1,
                      top: 1,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: context.statusColors.overdue,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
      body: AsyncBuilder(
        value: vehiclesAsync,
        builder: (vehicles) {
          if (vehicles.isEmpty) return const _WelcomeView();
          if (vehicle == null) return const _WelcomeView();
          return _DashboardBody(vehicle: vehicle);
        },
      ),
    );
  }

  static bool _hasUrgentAction(
    List<MaintenanceItemView>? items,
    List<LegalEventView>? events,
  ) {
    for (final v in items ?? const <MaintenanceItemView>[]) {
      if (v.status == MaintenanceStatus.overdue ||
          v.status == MaintenanceStatus.dueSoon) {
        return true;
      }
    }
    for (final e in events ?? const <LegalEventView>[]) {
      final d = e.remainingDays;
      if (d != null && d <= 30) return true;
    }
    return false;
  }
}

/// 車両が1台もないときの画面。これがオンボーディングを兼ねる。
class _WelcomeView extends StatelessWidget {
  const _WelcomeView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      icon: Icons.garage_outlined,
      title: l10n.t('まずは車両を登録しましょう', 'Register Your First Vehicle'),
      message: l10n.t(
        '車検やオイル交換の時期、燃費、維持費を\nまとめて管理できるようになります。',
        'Track inspections, oil changes, fuel economy,\nand ownership costs in one place.',
      ),
      action: FilledButton.icon(
        onPressed: () => context.push(Routes.vehicleNew),
        icon: const Icon(Icons.add),
        label: Text(l10n.t('車両を登録する', 'Add Vehicle')),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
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
    final actions = _collectActions(context, items, events, distanceUnit);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        _CockpitOdometerCard(vehicle: vehicle),
        const SizedBox(height: 12),
        _QuickActions(vehicle: vehicle, distanceUnit: distanceUnit),
        const SizedBox(height: 14),
        _UpcomingCard(actions: actions),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _FuelKpiCard(
                vehicle: vehicle,
                economy: economy,
                economyUnit: economyUnit,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MonthCostKpiCard(
                vehicleId: vehicle.id,
                distanceUnit: distanceUnit,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const Center(child: _AdBannerFrame()),
      ],
    );
  }

  /// 消耗品と法定イベントを1本のリストにまとめ、緊急度順に並べる。
  List<UpcomingAction> _collectActions(
    BuildContext context,
    List<MaintenanceItemView>? items,
    List<LegalEventView>? events,
    DistanceUnit distanceUnit,
  ) {
    final l10n = context.l10n;
    final actions = <UpcomingAction>[];

    for (final view in items ?? const <MaintenanceItemView>[]) {
      if (!_isActionable(view.status)) continue;
      actions.add(
        UpcomingAction(
          title: l10n.maintenanceItemName(view.item),
          status: view.status,
          detail: _maintenanceDetail(view, distanceUnit, l10n.isEnglish),
          dueDate: view.forecast.effectiveDueDate,
          progress: view.forecast.progress,
          isRough: view.forecast.isRoughEstimate,
          onTap: () => context.go(Routes.maintenance),
        ),
      );
    }

    for (final view in events ?? const <LegalEventView>[]) {
      final days = view.remainingDays;
      if (days == null || days > 60) continue;
      final isEn = l10n.isEnglish;
      final dateStr = Fmt.date(view.event.dueDate, isEn: isEn);
      final remStr = Fmt.remainingDays(days, isEn: isEn);
      actions.add(
        UpcomingAction(
          title: l10n.legalEventName(view.event),
          status: days < 0
              ? MaintenanceStatus.overdue
              : days <= 30
              ? MaintenanceStatus.dueSoon
              : MaintenanceStatus.caution,
          detail: isEn ? 'Due $dateStr · $remStr' : '$dateStr まで・$remStr',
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

  static String _maintenanceDetail(
    MaintenanceItemView view,
    DistanceUnit unit,
    bool isEn,
  ) {
    final parts = <String>[];
    final remainingKm = view.forecast.remainingKm;
    if (remainingKm != null) {
      parts.add(Fmt.remainingDistance(remainingKm, unit: unit, isEn: isEn));
    }
    final days = view.forecast.remainingDays;
    if (days != null) parts.add(Fmt.remainingDays(days, isEn: isEn));
    return parts.isEmpty ? '—' : parts.join(' / ');
  }
}

/// 精密コックピット・オドメーターカード（愛車写真アイコン＋スチールブルー帯）。
class _CockpitOdometerCard extends ConsumerWidget {
  const _CockpitOdometerCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final unit = ref.watch(distanceUnitProvider);
    final pace = ref.watch(vehiclePaceProvider(vehicle.id)).value;
    final shape =
        ref.watch(vehicleIconShapeProvider(vehicle.id)).value ??
        VehicleIconShape.roundedSquare;

    final makerModel = [
      vehicle.maker,
      vehicle.model,
    ].whereType<String>().where((v) => v.isNotEmpty).join(' ');
    final plate = [
      vehicle.plateRegion,
      vehicle.plateClass,
      vehicle.plateKana,
      vehicle.plateNumber,
    ].whereType<String>().where((v) => v.isNotEmpty).join(' ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.push(Routes.vehicleIconStudio(vehicle.id)),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      VehiclePhoto(
                        photoPath: vehicle.photoPath,
                        kind: vehicle.kind,
                        size: 56,
                        shape: shape,
                      ),
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: s.card,
                            shape: BoxShape.circle,
                            border: Border.all(color: s.border),
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 11,
                            color: s.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () =>
                        context.push(Routes.vehicleDetail(vehicle.id)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          makerModel.isEmpty
                              ? l10n.vehicleKindLabel(vehicle.kind)
                              : makerModel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: s.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (vehicle.modelCode != null &&
                                vehicle.modelCode!.isNotEmpty)
                              Text(
                                vehicle.modelCode!,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: s.textSecondary,
                                ).tabular,
                              ),
                            if (plate.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: s.canvas,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: s.border),
                                ),
                                child: Text(
                                  plate,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: s.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ).tabular,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.push(Routes.vehicleDetail(vehicle.id)),
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [s.primary, s.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('現在総走行距離', 'Current Odometer'),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              Fmt.distance(
                                vehicle.currentOdometerKm,
                                unit: unit,
                                isEn: l10n.isEnglish,
                              ),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.5,
                                height: 1.15,
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.t('詳細', 'Details'),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: s.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.speed_rounded, size: 13, color: s.primary),
                      const SizedBox(width: 4),
                      Text(
                        pace == null
                            ? l10n.t('月間ペース 算出中', 'Estimating pace...')
                            : l10n.t(
                                '月間ペース ${(pace.kmPerMonth * unit.fromKm).round()} ${l10n.distanceUnitLabel(unit)}/月',
                                '${(pace.kmPerMonth * unit.fromKm).round()} ${l10n.distanceUnitLabel(unit)}/mo',
                              ),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: s.primary,
                        ).tabular,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.t(
                    '最終更新 ${Fmt.dateShort(vehicle.updatedAt)}',
                    'Updated ${Fmt.dateShort(vehicle.updatedAt, isEn: true)}',
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: s.textSecondary,
                  ).tabular,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 最重要クイック導線バー（オドメーター直下に配置）。
class _QuickActions extends ConsumerWidget {
  const _QuickActions({required this.vehicle, required this.distanceUnit});

  final Vehicle vehicle;
  final DistanceUnit distanceUnit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: FilledButton.icon(
            onPressed: () => context.push(Routes.fuelNew),
            icon: const Icon(Icons.local_gas_station_outlined, size: 18),
            label: Text(l10n.recordRefuelLabel(vehicle.fuelType)),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 4,
          child: OutlinedButton.icon(
            onPressed: () => context.push(Routes.maintenanceRecordNew),
            icon: const Icon(Icons.build_outlined, size: 17),
            label: Text(l10n.t('整備を記録', 'Log Service')),
            style: OutlinedButton.styleFrom(
              backgroundColor: s.card,
              side: BorderSide(color: s.primary.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 64,
          height: 44,
          child: OutlinedButton(
            onPressed: () => _updateOdometer(context, ref),
            style: OutlinedButton.styleFrom(
              backgroundColor: s.card,
              padding: EdgeInsets.zero,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.speed_rounded, size: 16, color: s.textPrimary),
                Text(
                  l10n.t('距離更新', 'Odo'),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: s.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _updateOdometer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController(
      text: vehicle.currentOdometerKm.toStringAsFixed(0),
    );
    final value = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.t('走行距離を更新', 'Update Odometer')),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.t('現在の走行距離', 'Current Odometer'),
            suffixText: l10n.distanceUnitLabel(distanceUnit),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, double.tryParse(controller.text.trim())),
            child: Text(l10n.save),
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

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.actions});

  final List<UpcomingAction> actions;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('次にやること', 'Up Next'),
      trailing: GestureDetector(
        onTap: () => context.go(Routes.maintenance),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.t('すべて見る', 'View All'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: s.primary,
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 16, color: s.primary),
          ],
        ),
      ),
      child: actions.isEmpty
          ? Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: context.statusColors.ok,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.t(
                      'いま対応が必要なものはありません。',
                      'Everything is up to date.',
                    ),
                    style: TextStyle(fontSize: 13, color: s.textSecondary),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                for (var i = 0; i < actions.take(5).length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _ActionRow(action: actions[i], highlight: i == 0),
                ],
              ],
            ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.highlight});

  final UpcomingAction action;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final color = context.statusColors.forStatus(action.status);

    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: s.card,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: s.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              action.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: s.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusChip(status: action.status, compact: true),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        action.isRough
                            ? l10n.t(
                                '${action.detail}（概算）',
                                '${action.detail} (est.)',
                              )
                            : action.detail,
                        style: TextStyle(
                          fontSize: highlight ? 13 : 12.5,
                          fontWeight: FontWeight.w600,
                          color: s.textPrimary,
                        ).tabular,
                      ),
                      if (highlight && action.dueDate != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.t(
                            '予測 ${Fmt.date(action.dueDate)}頃',
                            'Est. ${Fmt.date(action.dueDate, isEn: true)}',
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            color: s.textSecondary,
                          ).tabular,
                        ),
                      ],
                      if (highlight && action.progress != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: action.progress!.clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor: s.cardMuted,
                                  color: color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: s.card,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: s.border),
                              ),
                              child: Text(
                                l10n.t('確認・記録', 'Check / Log'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: s.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuelKpiCard extends StatelessWidget {
  const _FuelKpiCard({
    required this.vehicle,
    required this.economy,
    required this.economyUnit,
  });

  final Vehicle vehicle;
  final FuelEconomySummary? economy;
  final FuelEconomyUnit economyUnit;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEv = vehicle.fuelType == FuelType.ev;
    final hasData = economy != null && economy!.hasData;
    final delta = hasData && economy!.segments.length >= 2
        ? economy!.segments.last.kmPerLiter -
            economy!.segments[economy!.segments.length - 2].kmPerLiter
        : null;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.go(Routes.fuel),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isEv
                          ? l10n.t('直近電費', 'Recent Efficiency')
                          : l10n.t('直近燃費', 'Recent Economy'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: s.textSecondary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.local_gas_station_outlined,
                    size: 16,
                    color: s.primary,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hasData
                    ? Fmt.fuelEconomy(
                        economy!.recentKmPerLiter,
                        unit: economyUnit,
                        isEv: isEv,
                      )
                    : '—',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: s.textPrimary,
                ).tabular,
              ),
              const SizedBox(height: 6),
              if (delta != null)
                InfoBadge(
                  label: l10n.t(
                    '${delta >= 0 ? '▲ +' : '▼ '}${delta.toStringAsFixed(1)} 前回比',
                    '${delta >= 0 ? '▲ +' : '▼ '}${delta.toStringAsFixed(1)} vs prev',
                  ),
                  color: delta >= 0
                      ? context.statusColors.ok
                      : context.statusColors.overdue,
                  compact: true,
                )
              else
                Text(
                  l10n.t('2回の満タンで算出', 'Needs 2 full tanks'),
                  style: TextStyle(fontSize: 10.5, color: s.textSecondary),
                ),
              const SizedBox(height: 6),
              Text(
                hasData
                    ? l10n.t(
                        '生涯平均 ${Fmt.fuelEconomy(economy!.lifetimeKmPerLiter, unit: economyUnit, isEv: isEv)}',
                        'Avg ${Fmt.fuelEconomy(economy!.lifetimeKmPerLiter, unit: economyUnit, isEv: isEv)}',
                      )
                    : l10n.t('記録なし', 'No records'),
                style: TextStyle(
                  fontSize: 11,
                  color: s.textSecondary,
                ).tabular,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthCostKpiCard extends ConsumerWidget {
  const _MonthCostKpiCard({
    required this.vehicleId,
    required this.distanceUnit,
  });

  final String vehicleId;
  final DistanceUnit distanceUnit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    ref
      ..watch(fuelRecordsProvider(vehicleId))
      ..watch(maintenanceRecordsProvider(vehicleId))
      ..watch(expensesProvider(vehicleId));

    final now = DateTime.now();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.go(Routes.costs),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
              final fuelRatio = summary == null || summary.total == 0
                  ? 0.0
                  : (summary.byCategory[CostCategory.fuel] ?? 0) /
                      summary.total;
              final maintRatio = summary == null || summary.total == 0
                  ? 0.0
                  : (summary.byCategory[CostCategory.maintenance] ?? 0) /
                      summary.total;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.t('今月の維持費', 'This Month'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: s.textSecondary,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 16,
                        color: s.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    summary == null
                        ? '—'
                        : Fmt.yen(summary.total, isEn: l10n.isEnglish),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ).tabular,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    summary?.costPerKm == null
                        ? l10n.t('走行記録で単価算出', 'Log mileage for rate')
                        : Fmt.costPerDistance(
                            summary!.costPerKm,
                            unit: distanceUnit,
                            isEn: l10n.isEnglish,
                          ),
                    style: TextStyle(
                      fontSize: 11,
                      color: s.textSecondary,
                    ).tabular,
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 6,
                      child: Row(
                        children: [
                          if (fuelRatio > 0)
                            Flexible(
                              flex: (fuelRatio * 100).round().clamp(1, 100),
                              child: ColoredBox(color: s.primary),
                            ),
                          if (maintRatio > 0)
                            Flexible(
                              flex: (maintRatio * 100).round().clamp(1, 100),
                              child: const ColoredBox(color: Color(0xFF6B9EC8)),
                            ),
                          if (fuelRatio + maintRatio < 1)
                            Flexible(
                              flex: ((1 - fuelRatio - maintRatio) * 100)
                                  .round()
                                  .clamp(1, 100),
                              child: ColoredBox(color: s.cardMuted),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.t(
                          '燃料 ${(fuelRatio * 100).round()}%',
                          'Fuel ${(fuelRatio * 100).round()}%',
                        ),
                        style: TextStyle(
                          fontSize: 10,
                          color: s.textSecondary,
                        ).tabular,
                      ),
                      Text(
                        l10n.t(
                          '整備 ${(maintRatio * 100).round()}%',
                          'Maint. ${(maintRatio * 100).round()}%',
                        ),
                        style: TextStyle(
                          fontSize: 10,
                          color: s.textSecondary,
                        ).tabular,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AdBannerFrame extends StatelessWidget {
  const _AdBannerFrame();

  @override
  Widget build(BuildContext context) {
    return const BannerAdSlot();
  }
}
