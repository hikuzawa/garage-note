import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/models/kuruma_karte_catalog.dart';
import '../../domain/services/fuel_economy_calculator.dart';
import '../../services/ads/banner_ad_slot.dart';
import '../shared/widgets.dart';

enum _FuelChartMetric { economy, unitPrice }

class FuelListScreen extends ConsumerWidget {
  const FuelListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vehicle = ref.watch(currentVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: const VehicleSelector(),
        actions: [
          if (vehicle != null)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: FilledButton.icon(
                onPressed: () => context.push(Routes.fuelNew),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.recordRefuelLabel(vehicle.fuelType)),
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
      ),
      body: vehicle == null
          ? EmptyState(
              icon: Icons.local_gas_station_outlined,
              title: l10n.t('車両を登録すると記録できます', 'Add a vehicle to log fuel'),
            )
          : _Body(vehicle: vehicle),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.vehicle});

  final Vehicle vehicle;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  _FuelChartMetric _chartMetric = _FuelChartMetric.economy;

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final s = context.surfaces;
    final l10n = context.l10n;
    final recordsAsync = ref.watch(fuelRecordsProvider(vehicle.id));
    final economy =
        ref.watch(fuelEconomyProvider(vehicle.id)).value ??
        FuelEconomySummary.empty;
    final distanceUnit = ref.watch(distanceUnitProvider);
    final economyUnit = ref.watch(fuelEconomyUnitProvider);
    final isEv = vehicle.fuelType == FuelType.ev;
    final karteEntry = ref
        .watch(kurumaKarteCatalogProvider)
        .value
        ?.matchVehicle(
          modelCode: vehicle.modelCode,
          maker: vehicle.maker,
          model: vehicle.model,
        );

    return AsyncBuilder(
      value: recordsAsync,
      builder: (records) {
        if (records.isEmpty) {
          return EmptyState(
            icon: Icons.local_gas_station_outlined,
            title: isEv
                ? l10n.t('充電の記録がありません', 'No charging logs yet')
                : l10n.t('給油の記録がありません', 'No fuel logs yet'),
            message: l10n.t(
              '2回分たまると燃費を計算して\nグラフで推移を見られるようになります。',
              'Log at least 2 full fill-ups to calculate\nfuel economy and view trends.',
            ),
            action: FilledButton.icon(
              onPressed: () => context.push(Routes.fuelNew),
              icon: const Icon(Icons.add),
              label: Text(
                isEv
                    ? l10n.t('充電を記録する', 'Log Charge')
                    : l10n.t('給油を記録する', 'Log Fuel'),
              ),
            ),
          );
        }

        final descending = records.reversed.toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          children: [
            _HeroSummaryCard(
              vehicle: vehicle,
              summary: economy,
              unit: economyUnit,
              isEv: isEv,
              recordCount: records.length,
              karteEntry: karteEntry,
            ),
            if (economy.hasData) ...[
              const SizedBox(height: 14),
              _InlineChartCard(
                vehicleId: vehicle.id,
                summary: economy,
                records: records,
                unit: economyUnit,
                isEv: isEv,
                metric: _chartMetric,
                onMetricChanged: (m) => setState(() => _chartMetric = m),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  isEv
                      ? l10n.t('充電履歴', 'Charging History')
                      : l10n.t('給油履歴', 'Fuel History'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.t('全${records.length}件', '${records.length} logs'),
                  style: TextStyle(
                    fontSize: 12,
                    color: s.textSecondary,
                  ).tabular,
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final record in descending)
              _RecordTile(
                record: record,
                segment: economy.segmentByEndRecordId[record.id],
                distanceUnit: distanceUnit,
                unit: economyUnit,
                isEv: isEv,
                fuelUnit: vehicle.fuelType.unit,
              ),
            const SizedBox(height: 10),
            const Center(child: BannerAdSlot()),
          ],
        );
      },
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.vehicle,
    required this.summary,
    required this.unit,
    required this.isEv,
    required this.recordCount,
    required this.karteEntry,
  });

  final Vehicle vehicle;
  final FuelEconomySummary summary;
  final FuelEconomyUnit unit;
  final bool isEv;
  final int recordCount;
  final KurumaKarteEntry? karteEntry;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final delta = summary.segments.length >= 2
        ? summary.segments.last.kmPerLiter -
            summary.segments[summary.segments.length - 2].kmPerLiter
        : null;
    final wltcRatio = !isEv &&
            karteEntry != null &&
            summary.recentKmPerLiter != null &&
            karteEntry!.wltcKmL > 0
        ? (summary.recentKmPerLiter! / karteEntry!.wltcKmL * 100)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: !summary.hasData
            ? Text(
                l10n.t(
                  '満タン${vehicle.fuelType.refuelLabel}が2回分たまると計算できます。（現在 $recordCount件）',
                  'Log 2 full fill-ups to calculate fuel economy (currently $recordCount).',
                ),
                style: TextStyle(fontSize: 13, color: s.textSecondary),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          isEv
                              ? l10n.t('直近5回の平均電費', 'Last 5 Avg Efficiency')
                              : l10n.t('直近5回の平均燃費', 'Last 5 Avg Economy'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: s.textSecondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: s.cardMuted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.t(
                            '${vehicle.fuelType.label}・満タン法',
                            '${l10n.fuelTypeLabel(vehicle.fuelType)} · Full-tank',
                          ),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: s.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        Fmt.fuelEconomy(
                          summary.recentKmPerLiter,
                          unit: unit,
                          isEv: isEv,
                        ),
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: s.textPrimary,
                          letterSpacing: -0.6,
                        ).tabular,
                      ),
                      if (delta != null)
                        InfoBadge(
                          label: l10n.t(
                            '${delta >= 0 ? '▲ +' : '▼ '}${delta.toStringAsFixed(1)} ${isEv ? 'km/kWh' : unit.label} 前回比',
                            '${delta >= 0 ? '▲ +' : '▼ '}${delta.toStringAsFixed(1)} ${isEv ? 'km/kWh' : unit.label} vs prev',
                          ),
                          color: delta >= 0
                              ? context.statusColors.ok
                              : context.statusColors.overdue,
                        ),
                    ],
                  ),
                  if (wltcRatio != null) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () =>
                          context.push(Routes.vehicleKarte(vehicle.id)),
                      child: InfoBadge(
                        label: l10n.t(
                          'WLTC比 ${wltcRatio.toStringAsFixed(1)}%（基準 ${karteEntry!.wltcKmL.toStringAsFixed(1)} km/L）›',
                          'WLTC ${wltcRatio.toStringAsFixed(1)}% (Rated ${karteEntry!.wltcKmL.toStringAsFixed(1)} km/L) ›',
                        ),
                        color: wltcRatio >= 85
                            ? context.statusColors.ok
                            : s.primary,
                        icon: Icons.verified_outlined,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SubStat(
                          label: l10n.t('生涯平均', 'Lifetime Avg'),
                          value: Fmt.fuelEconomy(
                            summary.lifetimeKmPerLiter,
                            unit: unit,
                            isEv: isEv,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _SubStat(
                          label: l10n.t('ベスト', 'Best'),
                          value: Fmt.fuelEconomy(
                            summary.bestKmPerLiter,
                            unit: unit,
                            isEv: isEv,
                          ),
                          color: context.statusColors.ok,
                        ),
                      ),
                      Expanded(
                        child: _SubStat(
                          label: l10n.t('ワースト', 'Worst'),
                          value: Fmt.fuelEconomy(
                            summary.worstKmPerLiter,
                            unit: unit,
                            isEv: isEv,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _SubStat extends StatelessWidget {
  const _SubStat({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: s.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: color ?? s.textPrimary,
          ).tabular,
        ),
      ],
    );
  }
}

class _InlineChartCard extends StatelessWidget {
  const _InlineChartCard({
    required this.vehicleId,
    required this.summary,
    required this.records,
    required this.unit,
    required this.isEv,
    required this.metric,
    required this.onMetricChanged,
  });

  final String vehicleId;
  final FuelEconomySummary summary;
  final List<FuelRecord> records;
  final FuelEconomyUnit unit;
  final bool isEv;
  final _FuelChartMetric metric;
  final ValueChanged<_FuelChartMetric> onMetricChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final priceRecords = records.where((r) => r.unitPrice != null).toList();
    final values = metric == _FuelChartMetric.economy
        ? summary.segments
            .map((seg) => unit.fromKmPerLiter(seg.kmPerLiter))
            .toList()
        : priceRecords.map((r) => r.unitPrice!).toList();
    final labels = metric == _FuelChartMetric.economy
        ? summary.segments.map((seg) => Fmt.dateShort(seg.endedAt)).toList()
        : priceRecords.map((r) => Fmt.dateShort(r.filledAt)).toList();
    final suffix = metric == _FuelChartMetric.economy
        ? (isEv ? 'km/kWh' : unit.label)
        : l10n.t('円/L', '\$/L');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  isEv
                      ? l10n.t('電費推移', 'Efficiency Trend')
                      : l10n.t('燃費推移', 'Fuel Economy Trend'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                const Spacer(),
                AppSegmentedControl<_FuelChartMetric>(
                  compact: true,
                  segments: [
                    (
                      _FuelChartMetric.economy,
                      isEv ? l10n.t('電費', 'Eff.') : l10n.t('燃費', 'Economy'),
                    ),
                    (_FuelChartMetric.unitPrice, l10n.t('単価', 'Price')),
                  ],
                  selected: metric,
                  onSelected: onMetricChanged,
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 168,
              child: values.length < 2
                  ? Center(
                      child: Text(
                        l10n.t(
                          'グラフ表示には2件以上のデータが必要です',
                          'At least 2 data points are required for the chart',
                        ),
                        style: TextStyle(fontSize: 12, color: s.textSecondary),
                      ),
                    )
                  : _SmoothLineChart(
                      values: values,
                      labels: labels,
                      color: s.primary,
                      suffix: suffix,
                    ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(Routes.fuelChart),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text(
                  l10n.t('詳細グラフを見る ›', 'Full Charts ›'),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmoothLineChart extends StatelessWidget {
  const _SmoothLineChart({
    required this.values,
    required this.labels,
    required this.color,
    required this.suffix,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final padding = (maxValue - minValue) * 0.2;
    final margin = padding == 0 ? (maxValue == 0 ? 1.0 : maxValue * 0.1) : padding;

    return LineChart(
      LineChartData(
        minY: minValue - margin,
        maxY: maxValue + margin,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: s.border, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(value.abs() < 10 ? 1 : 0),
                style: TextStyle(fontSize: 10.5, color: s.textSecondary).tabular,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= labels.length) {
                  return const SizedBox.shrink();
                }
                final step = (labels.length / 5).ceil();
                if (idx % step != 0 && idx != labels.length - 1) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    labels[idx],
                    style: TextStyle(
                      fontSize: 10.5,
                      color: s.textSecondary,
                    ).tabular,
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => s.textPrimary,
            getTooltipItems: (spots) => spots
                .map(
                  (spot) => LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)} $suffix',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ).tabular,
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < values.length; i++)
                FlSpot(i.toDouble(), values[i]),
            ],
            color: color,
            barWidth: 2.8,
            isCurved: true,
            curveSmoothness: 0.25,
            dotData: FlDotData(
              show: values.length <= 16,
              getDotPainter: (spot, percent, bar, index) =>
                  FlDotCirclePainter(
                    radius: index == values.length - 1 ? 4.5 : 3,
                    color: Colors.white,
                    strokeWidth: 2.2,
                    strokeColor: color,
                  ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.18),
                  color.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.record,
    required this.segment,
    required this.distanceUnit,
    required this.unit,
    required this.isEv,
    required this.fuelUnit,
  });

  final FuelRecord record;
  final FuelSegment? segment;
  final DistanceUnit distanceUnit;
  final FuelEconomyUnit unit;
  final bool isEv;
  final String fuelUnit;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final meta = [
      Fmt.distance(record.odometerKm, unit: distanceUnit, isEn: isEn),
      Fmt.volume(record.volume, unit: fuelUnit),
      if (record.unitPrice != null)
        '${l10n.currencySymbol}${record.unitPrice!.toStringAsFixed(0)}/$fuelUnit',
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.push(Routes.fuelEdit(record.id)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          Fmt.date(record.filledAt, isEn: isEn),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: s.textSecondary,
                          ).tabular,
                        ),
                        const SizedBox(width: 8),
                        _tag(
                          context,
                          record.isFullTank
                              ? l10n.t('満タン', 'Full')
                              : l10n.t('部分給油', 'Partial'),
                          highlight: record.isFullTank,
                        ),
                        if (record.missedPrevious) ...[
                          const SizedBox(width: 4),
                          _tag(context, l10n.t('記録漏れ', 'Missed')),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    if (record.stationName != null &&
                        record.stationName!.isNotEmpty)
                      Text(
                        record.stationName!,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: s.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: s.textSecondary,
                      ).tabular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    segment == null
                        ? '—'
                        : Fmt.fuelEconomy(
                            segment!.kmPerLiter,
                            unit: unit,
                            isEv: isEv,
                          ),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: segment == null ? s.textSecondary : s.primary,
                    ).tabular,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    segment == null
                        ? Fmt.yen(record.totalCost, isEn: isEn)
                        : '${Fmt.yen(record.totalCost, isEn: isEn)} · ${Fmt.distance(segment!.distanceKm, unit: distanceUnit, isEn: isEn)}',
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
      ),
    );
  }

  Widget _tag(BuildContext context, String text, {bool highlight = false}) {
    final s = context.surfaces;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 1.5),
      decoration: BoxDecoration(
        color: highlight ? s.primarySoft : s.cardMuted,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: highlight ? s.primary : s.textSecondary,
        ),
      ),
    );
  }
}
