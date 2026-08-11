import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/fuel_economy_calculator.dart';
import '../shared/widgets.dart';

class FuelChartScreen extends ConsumerWidget {
  const FuelChartScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(vehicleProvider(vehicleId)).value;
    final summary = ref.watch(fuelEconomyProvider(vehicleId)).value;
    final records = ref.watch(fuelRecordsProvider(vehicleId)).value ?? const [];
    final unit = ref.watch(fuelEconomyUnitProvider);
    final isEv = vehicle?.fuelType == FuelType.ev;

    return Scaffold(
      appBar: AppBar(title: Text(isEv ? '電費の推移' : '燃費の推移')),
      body: summary == null || !summary.hasData
          ? const EmptyState(
              icon: Icons.show_chart,
              title: 'グラフを描くにはデータが足りません',
              message: '満タン給油を2回以上記録すると表示されます。',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                SectionCard(
                  title: isEv ? '区間電費' : '区間燃費',
                  icon: Icons.speed,
                  child: SizedBox(
                    height: 200,
                    child: _LineChart(
                      values: summary.segments
                          .map(
                            (s) => unit.fromKmPerLiter(s.kmPerLiter),
                          )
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
                  title: '単価の推移',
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
                      suffix: '円',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _StatsCard(summary: summary, unit: unit, isEv: isEv),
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
          'データが足りません',
          style: context.texts.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }

    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    // 全部同じ値のときに上下の余白が 0 になると線が描画されないため、
    // 最低限の幅を確保する。
    final padding = (maxValue - minValue) * 0.15;
    final margin = padding == 0 ? (maxValue == 0 ? 1.0 : maxValue * 0.1) : padding;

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
    required this.unit,
    required this.isEv,
  });

  final FuelEconomySummary summary;
  final FuelEconomyUnit unit;
  final bool isEv;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: '集計',
    icon: Icons.calculate_outlined,
    child: Column(
      children: [
        LabeledValue(
          label: '有効な区間',
          value: '${summary.segments.length} 区間',
        ),
        LabeledValue(
          label: '合計走行距離',
          value: Fmt.distance(summary.totalDistanceKm),
        ),
        LabeledValue(
          label: isEv ? '合計充電量' : '合計給油量',
          value: Fmt.volume(summary.totalVolume, unit: isEv ? 'kWh' : 'L'),
        ),
        LabeledValue(
          label: '生涯平均',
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
