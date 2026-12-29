import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/legal_event_repository.dart';
import '../../data/repositories/maintenance_repository.dart';
import '../../domain/services/maintenance_predictor.dart';
import '../parts/parts_link_action.dart';
import '../shared/widgets.dart';
import 'part_presets_screen.dart';

enum _MaintenanceTab { itemsAndLegal, records }

class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  _MaintenanceTab _tab = _MaintenanceTab.itemsAndLegal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vehicle = ref.watch(currentVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: const VehicleSelector(),
        actions: [
          if (vehicle != null) ...[
            IconButton(
              tooltip: l10n.t('消耗品の設定', 'Service Items'),
              icon: const Icon(Icons.tune_rounded, size: 22),
              onPressed: () => context.push(Routes.maintenanceItems),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton.icon(
                onPressed: () => context.push(Routes.maintenanceRecordNew),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.t('整備を記録', 'Log Service')),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      body: vehicle == null
          ? EmptyState(
              icon: Icons.build_outlined,
              title: l10n.t('車両を登録すると管理できます', 'Add a vehicle to track service'),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: AppSegmentedControl<_MaintenanceTab>(
                    segments: [
                      (
                        _MaintenanceTab.itemsAndLegal,
                        l10n.t('消耗品・法定', 'Items & Deadlines'),
                      ),
                      (_MaintenanceTab.records, l10n.t('整備履歴', 'History')),
                    ],
                    selected: _tab,
                    onSelected: (v) => setState(() => _tab = v),
                  ),
                ),
                Expanded(
                  child: _tab == _MaintenanceTab.itemsAndLegal
                      ? _ItemsTab(vehicle: vehicle)
                      : _RecordsTab(vehicle: vehicle),
                ),
              ],
            ),
    );
  }
}

class _ItemsTab extends ConsumerWidget {
  const _ItemsTab({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final unit = ref.watch(distanceUnitProvider);
    final pace = ref.watch(vehiclePaceProvider(vehicle.id)).value;
    final events = ref.watch(legalEventsProvider(vehicle.id)).value ?? const [];

    return AsyncBuilder(
      value: ref.watch(maintenanceItemViewsProvider(vehicle.id)),
      builder: (views) {
        if (views.isEmpty && events.isEmpty) {
          return EmptyState(
            icon: Icons.build_outlined,
            title: l10n.t('管理する消耗品がありません', 'No tracked maintenance items'),
            action: FilledButton.icon(
              onPressed: () => context.push(Routes.maintenanceItems),
              icon: const Icon(Icons.tune),
              label: Text(l10n.t('消耗品を設定する', 'Configure Items')),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.t('消耗品交換予測（走行ペース連動）', 'Replacement Forecast'),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ),
                  ),
                ),
                if (pace != null)
                  Text(
                    l10n.t(
                      '月間 ${(pace.kmPerMonth * unit.fromKm).round()} ${l10n.distanceUnitLabel(unit)} 算出',
                      '~${(pace.kmPerMonth * unit.fromKm).round()} ${l10n.distanceUnitLabel(unit)}/mo',
                    ),
                    style: TextStyle(
                      fontSize: 11,
                      color: s.textSecondary,
                    ).tabular,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            for (final view in views) _ItemCard(vehicle: vehicle, view: view),
            if (events.isNotEmpty) ...[
              const SizedBox(height: 14),
              _LegalEventsSection(events: events),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.t(
                '交換間隔は一般的な目安です。メーカーの整備手帳に記載がある場合はそちらを優先してください。',
                'Intervals are general guidelines. Always follow your manufacturer\'s maintenance schedule.',
              ),
              style: TextStyle(fontSize: 11.5, color: s.textSecondary),
            ),
            const AffiliateDisclosure(),
          ],
        );
      },
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.vehicle, required this.view});

  final Vehicle vehicle;
  final MaintenanceItemView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final unit = ref.watch(distanceUnitProvider);
    final forecast = view.forecast;
    final item = view.item;
    final displayName = l10n.maintenanceItemName(item);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    displayName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: view.status, compact: true),
              ],
            ),
            const SizedBox(height: 10),
            _buildProgressSection(context, forecast, unit),
            _PreferredPartLine(item: item),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PartPresetsScreen(
                        vehicleId: vehicle.id,
                        maintenanceItemId: item.id,
                        title: displayName,
                      ),
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor: s.textPrimary,
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(l10n.t('型番を見る', 'Parts')),
                ),
                if (forecast.shouldSuggestParts)
                  PartsLinkButton(
                    vehicle: vehicle,
                    category: item.category,
                    customName: item.customName,
                    dense: true,
                  ),
                FilledButton(
                  onPressed: () => _markReplaced(context, ref, displayName),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(l10n.t('交換した', 'Replaced')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    MaintenanceForecast forecast,
    DistanceUnit unit,
  ) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    if (view.status == MaintenanceStatus.unknown) {
      return Text(
        l10n.t(
          '前回の交換を登録すると、次回の時期がわかります',
          'Log the last replacement to predict the next due date.',
        ),
        style: TextStyle(fontSize: 12.5, color: s.textSecondary),
      );
    }
    if (view.status == MaintenanceStatus.noSchedule) {
      return Text(
        l10n.t('交換間隔が未設定です（記録のみ）', 'No interval set (log only)'),
        style: TextStyle(fontSize: 12.5, color: s.textSecondary),
      );
    }

    final bars = <Widget>[];
    if (forecast.progressKm != null && forecast.remainingKm != null) {
      final kmColor = _barColor(
        context,
        progress: forecast.progressKm!,
        remainingKm: forecast.remainingKm,
      );
      final intervalStr = forecast.intervalKm == null
          ? ''
          : ' / ${Fmt.distance(forecast.intervalKm, unit: unit, isEn: isEn)}';
      bars.add(
        DualMetricProgressBar(
          label: l10n.t('走行距離', 'Distance'),
          valueText:
              '${Fmt.remainingDistance(forecast.remainingKm, unit: unit, isEn: isEn)}$intervalStr',
          progress: forecast.progressKm!,
          color: kmColor,
        ),
      );
    }

    if (forecast.progressTime != null && forecast.remainingTimeDays != null) {
      final timeColor = _barColor(
        context,
        progress: forecast.progressTime!,
        remainingDays: forecast.remainingTimeDays,
      );
      final intervalStr = forecast.intervalMonths == null
          ? ''
          : l10n.t(
              ' / ${forecast.intervalMonths}ヶ月',
              ' / ${forecast.intervalMonths} mo',
            );
      bars.add(
        DualMetricProgressBar(
          label: l10n.t('経過期間', 'Time'),
          valueText:
              '${Fmt.remainingDays(forecast.remainingTimeDays, isEn: isEn)}$intervalStr',
          progress: forecast.progressTime!,
          color: timeColor,
          caption: view.item.lastReplacedDate == null
              ? null
              : l10n.t(
                  '前回 ${Fmt.date(view.item.lastReplacedDate)}',
                  'Last ${Fmt.date(view.item.lastReplacedDate, isEn: true)}',
                ),
        ),
      );
    }

    if (bars.isEmpty) {
      final parts = <String>[
        if (forecast.remainingKm != null)
          Fmt.remainingDistance(forecast.remainingKm, unit: unit, isEn: isEn),
        if (forecast.remainingDays != null)
          Fmt.remainingDays(forecast.remainingDays, isEn: isEn),
      ];
      return Text(
        parts.join(' / '),
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: context.statusColors.forStatus(view.status),
        ).tabular,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < bars.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          bars[i],
        ],
      ],
    );
  }

  Color _barColor(
    BuildContext context, {
    required double progress,
    double? remainingKm,
    int? remainingDays,
  }) {
    final st = context.statusColors;
    if (progress >= 1.0) return st.overdue;
    if ((remainingDays != null && remainingDays <= MaintenancePredictor.dueSoonDays) ||
        (remainingKm != null && remainingKm <= MaintenancePredictor.dueSoonKm)) {
      return st.dueSoon;
    }
    if (progress >= MaintenancePredictor.cautionProgress) return st.caution;
    return st.ok;
  }

  Future<void> _markReplaced(
    BuildContext context,
    WidgetRef ref,
    String displayName,
  ) async {
    final l10n = context.l10n;
    final result = await showModalBottomSheet<_ReplacementInput>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ReplacementSheet(
        title: displayName,
        defaultOdometerKm: vehicle.currentOdometerKm,
      ),
    );
    if (result == null) return;

    await ref
        .read(maintenanceRepositoryProvider)
        .markReplaced(
          itemId: view.item.id,
          vehicleId: view.vehicleIdOrDefault(vehicle.id),
          date: result.date,
          odometerKm: result.odometerKm,
          cost: result.cost,
          shopName: result.shopName,
          isDiy: result.isDiy,
          titleOverride: l10n.t('$displayName 交換', '$displayName Replacement'),
        );
  }
}

extension on MaintenanceItemView {
  String vehicleIdOrDefault(String fallback) =>
      item.vehicleId.isEmpty ? fallback : item.vehicleId;
}

class _LegalEventsSection extends StatelessWidget {
  const _LegalEventsSection({required this.events});

  final List<LegalEventView> events;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.t('法定イベント（車検・点検・保険・税）', 'Deadlines (Inspection, Insurance & Tax)'),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: s.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push(Routes.reminders),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(
                l10n.t('編集 ›', 'Edit ›'),
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < events.length; i++) ...[
                if (i > 0) const Divider(indent: 14, endIndent: 14),
                _LegalEventRow(view: events[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LegalEventRow extends StatelessWidget {
  const _LegalEventRow({required this.view});

  final LegalEventView view;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final days = view.remainingDays;
    final status = days == null
        ? MaintenanceStatus.unknown
        : days < 0
        ? MaintenanceStatus.overdue
        : days <= 30
        ? MaintenanceStatus.dueSoon
        : days <= 60
        ? MaintenanceStatus.caution
        : MaintenanceStatus.ok;

    return InkWell(
      onTap: () => context.push(Routes.reminders),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.legalEventName(view.event),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    view.event.dueDate == null
                        ? l10n.t('期限未設定', 'Due date not set')
                        : '${Fmt.date(view.event.dueDate, isEn: isEn)} · ${Fmt.remainingDays(days, isEn: isEn)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: s.textSecondary,
                    ).tabular,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(status: status, compact: true),
          ],
        ),
      ),
    );
  }
}

/// 第一候補に登録した部品を控えめなピル1行で見せる。
class _PreferredPartLine extends ConsumerWidget {
  const _PreferredPartLine({required this.item});

  final MaintenanceItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final presets = ref.watch(partPresetsProvider(item.id)).value;
    if (presets == null || presets.isEmpty) return const SizedBox.shrink();

    final preferred = presets.first;
    final others = presets.length - 1;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: s.canvas,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: s.border),
        ),
        child: Row(
          children: [
            Icon(Icons.star_rounded, size: 14, color: s.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                others > 0
                    ? l10n.t(
                        '${preferred.title}  ほか$others件',
                        '${preferred.title} (+$others more)',
                      )
                    : preferred.title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: s.textPrimary,
                ).tabular,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReplacementInput {
  const _ReplacementInput({
    required this.date,
    required this.odometerKm,
    this.cost,
    this.shopName,
    this.isDiy = false,
  });

  final DateTime date;
  final double odometerKm;
  final int? cost;
  final String? shopName;
  final bool isDiy;
}

class _ReplacementSheet extends StatefulWidget {
  const _ReplacementSheet({
    required this.title,
    required this.defaultOdometerKm,
  });

  final String title;
  final double defaultOdometerKm;

  @override
  State<_ReplacementSheet> createState() => _ReplacementSheetState();
}

class _ReplacementSheetState extends State<_ReplacementSheet> {
  late final _odometer = TextEditingController(
    text: widget.defaultOdometerKm.toStringAsFixed(0),
  );
  final _cost = TextEditingController();
  final _shop = TextEditingController();

  DateTime _date = DateTime.now();
  bool _isDiy = false;

  @override
  void dispose() {
    _odometer.dispose();
    _cost.dispose();
    _shop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.t('${widget.title} を交換', 'Replace ${widget.title}'),
            style: context.texts.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _date = picked);
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.t('交換日', 'Replacement Date'),
                suffixIcon: const Icon(Icons.calendar_today, size: 18),
              ),
              child: Text(
                Fmt.date(_date, isEn: l10n.isEnglish),
                style: const TextStyle().tabular,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _odometer,
            decoration: InputDecoration(
              labelText: l10n.t('走行距離', 'Odometer'),
              suffixText: 'km',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _cost,
                  decoration: InputDecoration(
                    labelText: l10n.t('費用', 'Cost'),
                    prefixText: l10n.currencySymbol,
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _shop,
                  decoration: InputDecoration(
                    labelText: l10n.t('ショップ', 'Shop'),
                  ),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _isDiy,
            onChanged: (v) => setState(() => _isDiy = v),
            title: Text(l10n.t('自分で作業した（DIY）', 'Did it myself (DIY)')),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              final odo = double.tryParse(_odometer.text.trim());
              if (odo == null) return;
              Navigator.pop(
                context,
                _ReplacementInput(
                  date: _date,
                  odometerKm: odo,
                  cost: int.tryParse(_cost.text.trim()),
                  shopName: _shop.text.trim().isEmpty
                      ? null
                      : _shop.text.trim(),
                  isDiy: _isDiy,
                ),
              );
            },
            child: Text(l10n.t('記録する', 'Save Record')),
          ),
        ],
      ),
    );
  }
}

class _RecordsTab extends ConsumerWidget {
  const _RecordsTab({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final unit = ref.watch(distanceUnitProvider);
    return AsyncBuilder(
      value: ref.watch(maintenanceRecordsProvider(vehicle.id)),
      builder: (records) {
        if (records.isEmpty) {
          return EmptyState(
            icon: Icons.receipt_long_outlined,
            title: l10n.t('整備の記録がありません', 'No maintenance records yet'),
            message: l10n.t(
              'オイル交換や修理の履歴を残しておくと、\n次の時期の判断に使えます。',
              'Keep a history of oil changes and repairs\nto track upcoming maintenance.',
            ),
            action: FilledButton.icon(
              onPressed: () => context.push(Routes.maintenanceRecordNew),
              icon: const Icon(Icons.add),
              label: Text(l10n.t('整備を記録する', 'Log Service')),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final record = records[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () =>
                    context.push(Routes.maintenanceRecordEdit(record.id)),
                title: Text(
                  record.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${Fmt.date(record.performedAt, isEn: isEn)} · '
                  '${Fmt.distance(record.odometerKm, unit: unit, isEn: isEn)}'
                  '${record.shopName == null ? '' : ' · ${record.shopName}'}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: s.textSecondary,
                  ).tabular,
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.yen(record.cost, isEn: isEn),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: s.textPrimary,
                      ).tabular,
                    ),
                    if (record.isDiy)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: s.primarySoft,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'DIY',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: s.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
