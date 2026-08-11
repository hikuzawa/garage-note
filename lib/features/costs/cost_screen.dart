import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/date_utils.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/cost_aggregator.dart';
import '../shared/widgets.dart';

class CostScreen extends ConsumerWidget {
  const CostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(currentVehicleProvider);

    return Scaffold(
      appBar: AppBar(title: const VehicleSelector()),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Routes.expenseNew),
              icon: const Icon(Icons.add),
              label: const Text('費用を記録'),
            ),
      body: vehicle == null
          ? const EmptyState(
              icon: Icons.payments_outlined,
              title: '車両を登録すると集計できます',
            )
          : _Body(vehicle: vehicle),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(costPeriodProvider);

    // 支出のどれかが変われば集計し直す。
    ref
      ..watch(fuelRecordsProvider(vehicle.id))
      ..watch(maintenanceRecordsProvider(vehicle.id))
      ..watch(expensesProvider(vehicle.id));

    final (from, to) = _range(period);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final p in CostPeriod.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    selected: period == p,
                    label: Text(p.label),
                    onSelected: (_) =>
                        ref.read(costPeriodProvider.notifier).set(p),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<CostSummary>(
          future: ref
              .read(costRepositoryProvider)
              .summarize(vehicleId: vehicle.id, from: from, to: to),
          builder: (context, snapshot) {
            final summary = snapshot.data;
            if (summary == null) {
              return const SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (summary.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 48),
                child: EmptyState(
                  icon: Icons.payments_outlined,
                  title: 'この期間の支出はありません',
                  message: '給油や整備を記録すると、ここに集計されます。',
                ),
              );
            }
            return Column(
              children: [
                _TotalCard(summary: summary),
                const SizedBox(height: 16),
                _BreakdownCard(summary: summary),
                const SizedBox(height: 16),
                if (summary.byMonth.length > 1)
                  _MonthlyChartCard(summary: summary),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _ExpenseList(vehicleId: vehicle.id),
      ],
    );
  }

  (DateTime, DateTime) _range(CostPeriod period) {
    final now = DateTime.now();
    return switch (period) {
      CostPeriod.thisMonth => (startOfMonth(now), now),
      CostPeriod.thisYear => (startOfYear(now), now),
      CostPeriod.lastYear => (
        DateTime(now.year - 1),
        DateTime(now.year - 1, 12, 31),
      ),
      CostPeriod.last12Months => (addMonths(dateOnly(now), -12), now),
      // 「全期間」は十分に古い日付から。車両の記録が始まる前でも問題ない。
      CostPeriod.all => (DateTime(1990), now),
    };
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.summary});

  final CostSummary summary;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: '合計',
    icon: Icons.summarize_outlined,
    child: Row(
      children: [
        Expanded(
          child: StatTile(
            label: '支出',
            value: Fmt.yen(summary.total),
          ),
        ),
        Expanded(
          child: StatTile(
            label: '走行1kmあたり',
            value: summary.costPerKm == null
                ? '—'
                : '¥${summary.costPerKm!.toStringAsFixed(1)}',
            sublabel: summary.distanceKm == null
                ? '走行記録が不足'
                : Fmt.distance(summary.distanceKm),
          ),
        ),
      ],
    ),
  );
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.summary});

  final CostSummary summary;

  @override
  Widget build(BuildContext context) {
    final entries = summary.byCategory.entries.toList();
    final palette = _palette(context);

    return SectionCard(
      title: '内訳',
      icon: Icons.pie_chart_outline,
      child: Column(
        children: [
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 44,
                sections: [
                  for (var i = 0; i < entries.length; i++)
                    PieChartSectionData(
                      value: entries[i].value.toDouble(),
                      color: palette[i % palette.length],
                      radius: 26,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < entries.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: palette[i % palette.length],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(entries[i].key.label)),
                  Text(
                    Fmt.yen(entries[i].value),
                    style: context.texts.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 44,
                    child: Text(
                      Fmt.percent(entries[i].value / summary.total),
                      textAlign: TextAlign.end,
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static List<Color> _palette(BuildContext context) => [
    context.colors.primary,
    context.colors.tertiary,
    context.colors.secondary,
    const Color(0xFF7E57C2),
    const Color(0xFF26A69A),
    const Color(0xFFEF6C00),
    const Color(0xFF8D6E63),
    const Color(0xFF5C6BC0),
    const Color(0xFF9E9E9E),
    const Color(0xFF66BB6A),
    const Color(0xFFEC407A),
  ];
}

class _MonthlyChartCard extends StatelessWidget {
  const _MonthlyChartCard({required this.summary});

  final CostSummary summary;

  @override
  Widget build(BuildContext context) {
    final months = summary.byMonth.entries.toList();
    final maxValue = months
        .map((e) => e.value)
        .fold(0, (a, b) => a > b ? a : b)
        .toDouble();

    return SectionCard(
      title: '月別の推移',
      icon: Icons.bar_chart,
      child: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            maxY: maxValue == 0 ? 1 : maxValue * 1.15,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) => FlLine(
                color: context.colors.outlineVariant,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (value, meta) => Text(
                    value >= 10000
                        ? '${(value / 10000).toStringAsFixed(0)}万'
                        : value.toStringAsFixed(0),
                    style: context.texts.labelSmall,
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 26,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= months.length) {
                      return const SizedBox.shrink();
                    }
                    // ラベルが詰まるので、件数が多いときは間引く。
                    final step = (months.length / 6).ceil();
                    if (index % step != 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        Fmt.monthShort(months[index].key),
                        style: context.texts.labelSmall,
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              for (var i = 0; i < months.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: months[i].value.toDouble(),
                      color: context.colors.primary,
                      width: 12,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(3),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExpenseList extends ConsumerWidget {
  const _ExpenseList({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(expensesProvider(vehicleId)).value ?? const [];
    if (expenses.isEmpty) return const SizedBox.shrink();

    return SectionCard(
      title: 'その他の費用',
      icon: Icons.receipt_outlined,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          for (final expense in expenses.take(10))
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => context.push(Routes.expenseEdit(expense.id)),
              title: Text(expense.title),
              subtitle: Text(
                '${Fmt.date(expense.spentAt)} ・ ${expense.category.label}',
              ),
              trailing: Text(
                Fmt.yen(expense.amount),
                style: context.texts.titleSmall,
              ),
            ),
        ],
      ),
    );
  }
}
