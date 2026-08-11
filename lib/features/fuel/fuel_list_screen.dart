import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/fuel_economy_calculator.dart';
import '../shared/widgets.dart';

class FuelListScreen extends ConsumerWidget {
  const FuelListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(currentVehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const VehicleSelector(),
        actions: [
          if (vehicle != null)
            IconButton(
              tooltip: 'グラフ',
              icon: const Icon(Icons.show_chart),
              onPressed: () => context.push(Routes.fuelChart),
            ),
        ],
      ),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Routes.fuelNew),
              icon: const Icon(Icons.add),
              label: Text(vehicle.fuelType.refuelLabel),
            ),
      body: vehicle == null
          ? const EmptyState(
              icon: Icons.local_gas_station_outlined,
              title: '車両を登録すると記録できます',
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
    final recordsAsync = ref.watch(fuelRecordsProvider(vehicle.id));
    final economy =
        ref.watch(fuelEconomyProvider(vehicle.id)).value ??
        FuelEconomySummary.empty;
    final economyUnit = ref.watch(fuelEconomyUnitProvider);
    final isEv = vehicle.fuelType == FuelType.ev;

    return AsyncBuilder(
      value: recordsAsync,
      builder: (records) {
        if (records.isEmpty) {
          return EmptyState(
            icon: Icons.local_gas_station_outlined,
            title: '${vehicle.fuelType.refuelLabel}の記録がありません',
            message: '2回分たまると燃費を計算します。',
            action: FilledButton.icon(
              onPressed: () => context.push(Routes.fuelNew),
              icon: const Icon(Icons.add),
              label: Text('${vehicle.fuelType.refuelLabel}を記録する'),
            ),
          );
        }

        // 一覧は新しい順に見せる（記録はオドメーター昇順で届く）。
        final descending = records.reversed.toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _SummaryCard(
              summary: economy,
              unit: economyUnit,
              isEv: isEv,
              recordCount: records.length,
            ),
            const SizedBox(height: 16),
            Text('記録', style: context.texts.titleSmall),
            const SizedBox(height: 8),
            for (final record in descending)
              _RecordTile(
                record: record,
                segment: economy.segmentByEndRecordId[record.id],
                unit: economyUnit,
                isEv: isEv,
                fuelUnit: vehicle.fuelType.unit,
              ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.summary,
    required this.unit,
    required this.isEv,
    required this.recordCount,
  });

  final FuelEconomySummary summary;
  final FuelEconomyUnit unit;
  final bool isEv;
  final int recordCount;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: isEv ? '電費' : '燃費',
    icon: Icons.speed,
    child: !summary.hasData
        ? Text(
            '満タン給油が2回分たまると計算できます。（現在 $recordCount件）',
            style: context.texts.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          )
        : Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: '直近の平均',
                      value: Fmt.fuelEconomy(
                        summary.recentKmPerLiter,
                        unit: unit,
                        isEv: isEv,
                      ),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: '生涯平均',
                      value: Fmt.fuelEconomy(
                        summary.lifetimeKmPerLiter,
                        unit: unit,
                        isEv: isEv,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: 'ベスト',
                      value: Fmt.fuelEconomy(
                        summary.bestKmPerLiter,
                        unit: unit,
                        isEv: isEv,
                      ),
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: 'ワースト',
                      value: Fmt.fuelEconomy(
                        summary.worstKmPerLiter,
                        unit: unit,
                        isEv: isEv,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${summary.segments.length}区間 / '
                  '${Fmt.distance(summary.totalDistanceKm)} / '
                  '${Fmt.volume(summary.totalVolume, unit: isEv ? "kWh" : "L")}',
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
  );
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({
    required this.record,
    required this.segment,
    required this.unit,
    required this.isEv,
    required this.fuelUnit,
  });

  final FuelRecord record;
  final FuelSegment? segment;
  final FuelEconomyUnit unit;
  final bool isEv;
  final String fuelUnit;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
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
                        Fmt.date(record.filledAt),
                        style: context.texts.titleSmall,
                      ),
                      const SizedBox(width: 8),
                      if (!record.isFullTank)
                        _tag(context, '部分給油'),
                      if (record.missedPrevious) ...[
                        const SizedBox(width: 4),
                        _tag(context, '記録漏れ'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${Fmt.distance(record.odometerKm)} ・ '
                    '${Fmt.volume(record.volume, unit: fuelUnit)} ・ '
                    '${Fmt.yen(record.totalCost)}',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (record.stationName != null &&
                      record.stationName!.isNotEmpty)
                    Text(
                      record.stationName!,
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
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
                  style: context.texts.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: segment == null
                        ? context.colors.onSurfaceVariant
                        : null,
                  ),
                ),
                if (segment != null)
                  Text(
                    Fmt.distance(segment!.distanceKm),
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _tag(BuildContext context, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(text, style: context.texts.labelSmall),
  );
}
