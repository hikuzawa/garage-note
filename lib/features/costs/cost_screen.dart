import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/date_utils.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/models/kuruma_karte_catalog.dart';
import '../../domain/services/cost_aggregator.dart';
import '../shared/widgets.dart';

enum _CostRangeMode { yearly, monthly, all }

class CostScreen extends ConsumerWidget {
  const CostScreen({super.key});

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
                onPressed: () => context.push(Routes.expenseNew),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(l10n.t('費用を記録', 'Add Expense')),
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
              icon: Icons.account_balance_wallet_outlined,
              title: l10n.t('車両を登録すると集計できます', 'Add a vehicle to track costs'),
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
  _CostRangeMode _mode = _CostRangeMode.yearly;
  int _selectedYear = DateTime.now().year;
  DateTime _selectedMonth = startOfMonth(DateTime.now());
  bool _last12Months = false;

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;
    final s = context.surfaces;
    final l10n = context.l10n;
    final distanceUnit = ref.watch(distanceUnitProvider);

    // 支出のどれかが変われば集計し直す。
    ref
      ..watch(fuelRecordsProvider(vehicle.id))
      ..watch(maintenanceRecordsProvider(vehicle.id))
      ..watch(expensesProvider(vehicle.id));

    final (from, to, titleLabel, monthCount) = _resolveRange(l10n);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
      children: [
        AppSegmentedControl<_CostRangeMode>(
          segments: [
            (_CostRangeMode.yearly, l10n.t('年間', 'Yearly')),
            (_CostRangeMode.monthly, l10n.t('月別', 'Monthly')),
            (_CostRangeMode.all, l10n.t('全期間', 'All Time')),
          ],
          selected: _mode,
          onSelected: (m) => setState(() {
            _mode = m;
            _last12Months = false;
          }),
        ),
        if (_mode != _CostRangeMode.all) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: SizedBox(
                    height: 40,
                    child: Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() {
                            _last12Months = false;
                            if (_mode == _CostRangeMode.yearly) {
                              _selectedYear--;
                            } else {
                              _selectedMonth = addMonths(_selectedMonth, -1);
                            }
                          }),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Text(
                            _last12Months
                                ? l10n.t('直近12ヶ月', 'Last 12 Mo')
                                : _mode == _CostRangeMode.yearly
                                ? Fmt.yearLabel(
                                    _selectedYear,
                                    isEn: l10n.isEnglish,
                                  )
                                : Fmt.yearMonth(
                                    _selectedMonth,
                                    isEn: l10n.isEnglish,
                                  ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ).tabular,
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() {
                            _last12Months = false;
                            if (_mode == _CostRangeMode.yearly) {
                              _selectedYear++;
                            } else {
                              _selectedMonth = addMonths(_selectedMonth, 1);
                            }
                          }),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_mode == _CostRangeMode.yearly) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  selected: _last12Months,
                  label: Text(
                    l10n.t('直近12ヶ月', 'Last 12 Mo'),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  selectedColor: s.primarySoft,
                  side: BorderSide(
                    color: _last12Months ? s.primary : s.border,
                  ),
                  onSelected: (v) => setState(() => _last12Months = v),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 14),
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
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 36),
                child: EmptyState(
                  icon: Icons.account_balance_wallet_outlined,
                  title: l10n.t('この期間の支出はありません', 'No expenses in this period'),
                  message: l10n.t(
                    '給油や整備を記録すると、ここに集計されます。',
                    'Fuel, maintenance, and other expenses will appear here.',
                  ),
                ),
              );
            }
            return Column(
              children: [
                _KpiCard(
                  titleLabel: titleLabel,
                  summary: summary,
                  monthCount: monthCount,
                  distanceUnit: distanceUnit,
                ),
                const SizedBox(height: 14),
                _BreakdownCard(titleLabel: titleLabel, summary: summary),
                if (summary.byMonth.length > 1) ...[
                  const SizedBox(height: 14),
                  _MonthlyChartCard(summary: summary),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        _ExpenseList(vehicleId: vehicle.id),
        const SizedBox(height: 14),
        _CompareSisterCard(),
      ],
    );
  }

  (DateTime, DateTime, String, int) _resolveRange(AppL10n l10n) {
    final now = DateTime.now();
    if (_mode == _CostRangeMode.all) {
      return (DateTime(1990), now, l10n.t('全期間', 'All Time'), 12);
    }
    if (_mode == _CostRangeMode.monthly) {
      final start = startOfMonth(_selectedMonth);
      final end = DateTime(start.year, start.month + 1, 0);
      return (start, end, Fmt.yearMonth(start, isEn: l10n.isEnglish), 1);
    }
    if (_last12Months) {
      return (
        addMonths(dateOnly(now), -12),
        now,
        l10n.t('直近12ヶ月', 'Last 12 Mo'),
        12,
      );
    }
    final isCurrentYear = _selectedYear == now.year;
    final start = DateTime(_selectedYear);
    final end = isCurrentYear ? now : DateTime(_selectedYear, 12, 31);
    final months = isCurrentYear ? now.month : 12;
    return (
      start,
      end,
      Fmt.yearLabel(_selectedYear, isEn: l10n.isEnglish),
      months,
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.titleLabel,
    required this.summary,
    required this.monthCount,
    required this.distanceUnit,
  });

  final String titleLabel;
  final CostSummary summary;
  final int monthCount;
  final DistanceUnit distanceUnit;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final monthlyAvg = monthCount > 0 ? (summary.total / monthCount).round() : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('$titleLabel 維持費合計', '$titleLabel Total'),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: s.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    Fmt.yen(summary.total, isEn: isEn),
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                      letterSpacing: -0.5,
                    ).tabular,
                  ),
                  if (monthCount > 1) ...[
                    const SizedBox(height: 3),
                    Text(
                      l10n.t(
                        '月平均 ${Fmt.yen(monthlyAvg)}',
                        'Avg ${Fmt.yen(monthlyAvg, isEn: true)}/mo',
                      ),
                      style: TextStyle(
                        fontSize: 11,
                        color: s.textSecondary,
                      ).tabular,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: s.primarySoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t(
                        '1${l10n.distanceUnitLabel(distanceUnit)}あたり走行コスト',
                        'Cost per ${l10n.distanceUnitLabel(distanceUnit)}',
                      ),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: s.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.costPerDistance(
                        summary.costPerKm,
                        unit: distanceUnit,
                        isEn: isEn,
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: s.primary,
                      ).tabular,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      summary.distanceKm == null
                          ? l10n.t('走行記録不足', 'Not enough mileage')
                          : l10n.t(
                              '走行 ${Fmt.distance(summary.distanceKm, unit: distanceUnit)}',
                              'Driven ${Fmt.distance(summary.distanceKm, unit: distanceUnit, isEn: true)}',
                            ),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: s.textSecondary,
                      ).tabular,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.titleLabel, required this.summary});

  final String titleLabel;
  final CostSummary summary;

  static const _palette = [
    Color(0xFF2C5F8D), // ガソリン / 主色
    Color(0xFF4E89AE), // 車検 / スレートシアン
    Color(0xFF2E7D32), // 保険 / フォレストグリーン
    Color(0xFFD97706), // 整備 / アンバー
    Color(0xFF64748B), // 税金 / クールスレート
    Color(0xFF7C3AED),
    Color(0xFF0D9488),
    Color(0xFF8D6E63),
    Color(0xFFEC4899),
    Color(0xFF5C6BC0),
    Color(0xFF94A3B8),
  ];

  static Color _colorFor(CostCategory category, int fallbackIndex) =>
      switch (category) {
        CostCategory.fuel => const Color(0xFF2C5F8D),
        CostCategory.shaken => const Color(0xFF4E89AE),
        CostCategory.insurance => const Color(0xFF2E7D32),
        CostCategory.maintenance => const Color(0xFFD97706),
        CostCategory.tax => const Color(0xFF64748B),
        _ => _palette[fallbackIndex % _palette.length],
      };

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final entries = summary.byCategory.entries.toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.t('カテゴリ別内訳', 'Breakdown by Category'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.t('${entries.length}項目', '${entries.length} categories'),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: s.textSecondary,
                  ).tabular,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 168,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: [
                        for (var i = 0; i < entries.length; i++)
                          PieChartSectionData(
                            value: entries[i].value.toDouble(),
                            color: _colorFor(entries[i].key, i),
                            radius: 26,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.t('$titleLabel合計', '$titleLabel'),
                        style: TextStyle(
                          fontSize: 10.5,
                          color: s.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Fmt.yen(summary.total, isEn: l10n.isEnglish),
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: s.textPrimary,
                        ).tabular,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _CategoryRow(
                label: l10n.costCategoryLabel(entries[i].key),
                amount: entries[i].value,
                ratio: summary.total > 0 ? entries[i].value / summary.total : 0,
                color: _colorFor(entries[i].key, i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.amount,
    required this.ratio,
    required this.color,
  });

  final String label;
  final int amount;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: s.textPrimary,
                ),
              ),
            ),
            Text(
              Fmt.yen(amount, isEn: context.l10n.isEnglish),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: s.textPrimary,
              ).tabular,
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 44,
              child: Text(
                '${(ratio * 100).toStringAsFixed(1)}%',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 11.5,
                  color: s.textSecondary,
                ).tabular,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 4,
            backgroundColor: s.cardMuted,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MonthlyChartCard extends StatelessWidget {
  const _MonthlyChartCard({required this.summary});

  final CostSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final months = summary.byMonth.entries.toList();
    final maxValue = months
        .map((e) => e.value)
        .fold(0, (a, b) => a > b ? a : b)
        .toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  l10n.t('月別の支出推移', 'Monthly Spending'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: s.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.t('単位：円', 'Currency: \$'),
                  style: TextStyle(fontSize: 11, color: s.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 168,
              child: BarChart(
                BarChartData(
                  maxY: maxValue == 0 ? 1 : maxValue * 1.15,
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
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          Fmt.chartAmountAxis(value, isEn: l10n.isEnglish),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: s.textSecondary,
                          ).tabular,
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= months.length) {
                            return const SizedBox.shrink();
                          }
                          final step = (months.length / 12).ceil().clamp(1, 3);
                          if (idx % step != 0) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${months[idx].key.month}',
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
                  barGroups: [
                    for (var i = 0; i < months.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: months[i].value.toDouble(),
                            color: months[i].value == maxValue && maxValue > 0
                                ? s.primary
                                : s.primary.withValues(alpha: 0.72),
                            width: months.length > 10 ? 11 : 16,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3.5),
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
      ),
    );
  }
}

class _ExpenseList extends ConsumerWidget {
  const _ExpenseList({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.surfaces;
    final l10n = context.l10n;
    final expenses = ref.watch(expensesProvider(vehicleId)).value ?? const [];
    if (expenses.isEmpty) return const SizedBox.shrink();

    return SectionCard(
      title: l10n.t('その他の費用', 'Other Expenses'),
      icon: Icons.receipt_outlined,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        children: [
          for (var i = 0; i < expenses.take(10).length; i++) ...[
            if (i > 0) const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () =>
                  context.push(Routes.expenseEdit(expenses[i].id)),
              title: Text(
                expenses[i].title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: s.textPrimary,
                ),
              ),
              subtitle: Text(
                '${Fmt.date(expenses[i].spentAt, isEn: l10n.isEnglish)} · ${l10n.expenseCategoryLabel(expenses[i].category)}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: s.textSecondary,
                ).tabular,
              ),
              trailing: Text(
                Fmt.yen(expenses[i].amount, isEn: l10n.isEnglish),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: s.textPrimary,
                ).tabular,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompareSisterCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final l10n = context.l10n;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => launchUrl(
          Uri.parse('${KurumaKarteCatalog.defaultSiteOrigin}/compare/'),
          mode: LaunchMode.externalApplication,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: s.sisterNavy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.compare_arrows_rounded,
                  size: 20,
                  color: s.sisterNavy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.t(
                        '他車種の維持費・WLTC燃費と比較',
                        'Compare Ownership Costs & WLTC Economy',
                      ),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: s.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.t(
                        'クルマ点検カルテ（Web）で50型式を比較 ↗',
                        'Compare 50 JDM models on Kuruma Karte (Web) ↗',
                      ),
                      style: TextStyle(fontSize: 11, color: s.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.open_in_new_rounded,
                size: 16,
                color: s.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
