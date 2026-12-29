import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/fuel_economy_calculator.dart';
import '../shared/widgets.dart';

class FuelChartScreen extends ConsumerWidget {
  const FuelChartScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vehicle = ref.watch(vehicleProvider(vehicleId)).value;
    final summary = ref.watch(fuelEconomyProvider(vehicleId)).value;
    final records = ref.watch(fuelRecordsProvider(vehicleId)).value ?? const [];
    final distanceUnit = ref.watch(distanceUnitProvider);
    final unit = ref.watch(fuelEconomyUnitProvider);
    final isEv = vehicle?.fuelType == FuelType.ev;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEv
              ? l10n.t('電費の推移', 'Efficiency Trend')
              : l10n.t('燃費の推移', 'Fuel Economy Trend'),
        ),
      ),
      body: summary == null || !summary.hasData
          ? EmptyState(
              icon: Icons.show_chart,
              title: l10n.t('グラフを描くにはデータが足りません', 'Not enough data for charts'),
              message: l10n.t(
                '満タン給油を2回以上記録すると表示されます。',
                'Log at least 2 full fill-ups to view charts.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                SectionCard(
                  title: isEv
                      ? l10n.t('区間電費', 'Segment Efficiency')
                      : l10n.t('区間燃費', 'Segment Economy'),
                  icon: Icons.speed,
                  child: SizedBox(
                    height: 200,
                    child: _LineChart(
                      values: summary.segments
                          .map((s) => unit.fromKmPerLiter(s.kmPerLiter))
                          .toList(),
                      labels: summary.segments
                          .map((s) => Fmt.dateShort(s.endedAt))
                          .toList(),
                      color: context.colors.primary,
                      suffix: isEv ? 'km/kWh' : unit.label,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SectionCard(
                  title: l10n.t('単価の推移', 'Unit Price Trend'),
                  icon: Icons.attach_money,
                  child: SizedBox(
                    height: 180,
                    child: _LineChart(
                      values: records
                          .where((r) => r.unitPrice != null)
                          .map((r) => r.unitPrice!)
                          .toList(),
                      labels: records
                          .where((r) => r.unitPrice != null)
                          .map((r) => Fmt.dateShort(r.filledAt))
                          .toList(),
                      color: context.colors.tertiary,
                      suffix: l10n.t('円', '\$'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _StatsCard(
                  summary: summary,
                  distanceUnit: distanceUnit,
                  unit: unit,
                  isEv: isEv,
                ),
              ],
            ),
    );
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({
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
    if (values.length < 2) {
      return Center(
        child: Text(
          context.l10n.t('データが足りません', 'Not enough data'),
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final padding = (maxValue - minValue) * 0.15;
    final margin = padding == 0
        ? (maxValue == 0 ? 1.0 : maxValue * 0.1)
        : padding;

    return LineChart(
      LineChartData(
        minY: minValue - margin,
        maxY: maxValue + margin,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: context.colors.outlineVariant, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(value.abs() < 10 ? 1 : 0),
                style: context.texts.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= labels.length) {
                  return const SizedBox.shrink();
                }
                final step = (labels.length / 5).ceil();
                if (index % step != 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(labels[index], style: context.texts.labelSmall),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots
                .map(
                  (spot) => LineTooltipItem(
                    '${spot.y.toStringAsFixed(1)} $suffix',
                    context.texts.labelMedium ?? const TextStyle(),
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
            barWidth: 2.5,
            isCurved: true,
            curveSmoothness: 0.2,
            dotData: FlDotData(show: values.length <= 20),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.summary,
    required this.distanceUnit,
    required this.unit,
    required this.isEv,
  });

  final FuelEconomySummary summary;
  final DistanceUnit distanceUnit;
  final FuelEconomyUnit unit;
  final bool isEv;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('集計', 'Summary'),
      icon: Icons.calculate_outlined,
      child: Column(
        children: [
          LabeledValue(
            label: l10n.t('有効な区間', 'Valid Segments'),
            value: l10n.t(
              '${summary.segments.length} 区間',
              '${summary.segments.length}',
            ),
          ),
          LabeledValue(
            label: l10n.t('合計走行距離', 'Total Distance'),
            value: Fmt.distance(
              summary.totalDistanceKm,
              unit: distanceUnit,
              isEn: l10n.isEnglish,
            ),
          ),
          LabeledValue(
            label: isEv
                ? l10n.t('合計充電量', 'Total Energy')
                : l10n.t('合計給油量', 'Total Fuel'),
            value: Fmt.volume(summary.totalVolume, unit: isEv ? 'kWh' : 'L'),
          ),
          LabeledValue(
            label: l10n.t('生涯平均', 'Lifetime Avg'),
            value: Fmt.fuelEconomy(
              summary.lifetimeKmPerLiter,
              unit: unit,
              isEv: isEv,
            ),
            emphasize: true,
          ),
        ],
      ),
    );
  }
}
