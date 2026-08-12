import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/maintenance_repository.dart';
import '../parts/parts_link_action.dart';
import '../shared/widgets.dart';
import 'part_presets_screen.dart';

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(currentVehicleProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const VehicleSelector(),
          bottom: const TabBar(
            tabs: [
              Tab(text: '消耗品'),
              Tab(text: '整備記録'),
            ],
          ),
          actions: [
            if (vehicle != null)
              IconButton(
                tooltip: '消耗品の設定',
                icon: const Icon(Icons.tune),
                onPressed: () => context.push(Routes.maintenanceItems),
              ),
          ],
        ),
        floatingActionButton: vehicle == null
            ? null
            : FloatingActionButton.extended(
                onPressed: () => context.push(Routes.maintenanceRecordNew),
                icon: const Icon(Icons.add),
                label: const Text('整備を記録'),
              ),
        body: vehicle == null
            ? const EmptyState(
                icon: Icons.build_outlined,
                title: '車両を登録すると管理できます',
              )
            : TabBarView(
                children: [
                  _ItemsTab(vehicle: vehicle),
                  _RecordsTab(vehicle: vehicle),
                ],
              ),
      ),
    );
  }
}

class _ItemsTab extends ConsumerWidget {
  const _ItemsTab({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncBuilder(
    value: ref.watch(maintenanceItemViewsProvider(vehicle.id)),
    builder: (views) {
      if (views.isEmpty) {
        return EmptyState(
          icon: Icons.build_outlined,
          title: '管理する消耗品がありません',
          action: FilledButton.icon(
            onPressed: () => context.push(Routes.maintenanceItems),
            icon: const Icon(Icons.tune),
            label: const Text('消耗品を設定する'),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          for (final view in views)
            _ItemCard(vehicle: vehicle, view: view),
          const SizedBox(height: 8),
          Text(
            '交換間隔は一般的な目安です。'
            'メーカーの整備手帳に記載がある場合はそちらを優先してください。',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const AffiliateDisclosure(),
        ],
      );
    },
  );
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({required this.vehicle, required this.view});

  final Vehicle vehicle;
  final MaintenanceItemView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = view.forecast;
    final item = view.item;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    view.displayName,
                    style: context.texts.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusChip(status: view.status),
              ],
            ),
            const SizedBox(height: 6),
            _remainingLine(context),
            if (forecast.effectiveDueDate != null)
              Text(
                forecast.isRoughEstimate
                    ? '予測：${Fmt.date(forecast.effectiveDueDate)}頃（記録が少ないため概算）'
                    : '予測：${Fmt.date(forecast.effectiveDueDate)}頃',
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            Text(
              _lastReplacedText(item),
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            _PreferredPartLine(item: item),
            if (forecast.progress != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: forecast.progress!.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: context.colors.surfaceContainerHighest,
                  color: context.statusColors.forStatus(view.status),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PartPresetsScreen(
                        vehicleId: vehicle.id,
                        maintenanceItemId: item.id,
                        title: view.displayName,
                      ),
                    ),
                  ),
                  child: const Text('使う部品'),
                ),
                const SizedBox(width: 4),
                if (forecast.shouldSuggestParts) ...[
                  PartsLinkButton(
                    vehicle: vehicle,
                    category: item.category,
                    customName: item.customName,
                    dense: true,
                  ),
                  const SizedBox(width: 8),
                ],
                FilledButton(
                  onPressed: () => _markReplaced(context, ref),
                  child: const Text('交換した'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _remainingLine(BuildContext context) {
    final forecast = view.forecast;

    if (view.status == MaintenanceStatus.unknown) {
      return Text(
        '前回の交換を登録すると、次回の時期がわかります',
        style: context.texts.bodyMedium,
      );
    }
    if (view.status == MaintenanceStatus.noSchedule) {
      return Text(
        '交換間隔が未設定です（記録のみ）',
        style: context.texts.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      );
    }

    final parts = <String>[
      if (forecast.remainingKm != null)
        Fmt.remainingDistance(forecast.remainingKm),
      if (forecast.remainingDays != null)
        Fmt.remainingDays(forecast.remainingDays),
    ];

    return Text(
      parts.join('  /  '),
      style: context.texts.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: context.statusColors.forStatus(view.status),
      ),
    );
  }

  static String _lastReplacedText(MaintenanceItem item) {
    if (item.lastReplacedDate == null &&
        item.lastReplacedOdometerKm == null) {
      return '前回：未記録';
    }
    return '前回：${Fmt.date(item.lastReplacedDate)}'
        '${item.lastReplacedOdometerKm == null ? "" : " / ${Fmt.distance(item.lastReplacedOdometerKm)}"}';
  }

  Future<void> _markReplaced(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<_ReplacementInput>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ReplacementSheet(
        title: view.displayName,
        defaultOdometerKm: vehicle.currentOdometerKm,
      ),
    );
    if (result == null) return;

    await ref
        .read(maintenanceRepositoryProvider)
        .markReplaced(
          itemId: view.item.id,
          vehicleId: vehicle.id,
          date: result.date,
          odometerKm: result.odometerKm,
          cost: result.cost,
          shopName: result.shopName,
          isDiy: result.isDiy,
        );
  }
}

/// 第一候補に登録した部品を1行で見せる。
///
/// 交換時期が来たときに「で、どれ買うんだっけ」とならないよう、
/// 一覧の時点で答えが見えている状態にする。
class _PreferredPartLine extends ConsumerWidget {
  const _PreferredPartLine({required this.item});

  final MaintenanceItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(partPresetsProvider(item.id)).value;
    if (presets == null || presets.isEmpty) return const SizedBox.shrink();

    final preferred = presets.first;
    final others = presets.length - 1;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.star, size: 14, color: context.colors.primary),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              others > 0
                  ? '${preferred.title}  ほか$others件'
                  : preferred.title,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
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

/// 「交換した」の入力シート。1タップに近い操作で終わるよう項目を絞る。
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
  Widget build(BuildContext context) => Padding(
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
          '${widget.title} を交換',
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
            decoration: const InputDecoration(
              labelText: '交換日',
              suffixIcon: Icon(Icons.calendar_today, size: 18),
            ),
            child: Text(Fmt.date(_date)),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _odometer,
          decoration: const InputDecoration(
            labelText: '走行距離',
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
                decoration: const InputDecoration(
                  labelText: '費用',
                  prefixText: '¥',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _shop,
                decoration: const InputDecoration(labelText: 'ショップ'),
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _isDiy,
          onChanged: (v) => setState(() => _isDiy = v),
          title: const Text('自分で作業した（DIY）'),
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
          child: const Text('記録する'),
        ),
      ],
    ),
  );
}

class _RecordsTab extends ConsumerWidget {
  const _RecordsTab({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncBuilder(
    value: ref.watch(maintenanceRecordsProvider(vehicle.id)),
    builder: (records) {
      if (records.isEmpty) {
        return EmptyState(
          icon: Icons.receipt_long_outlined,
          title: '整備の記録がありません',
          message: 'オイル交換や修理の履歴を残しておくと、\n次の時期の判断に使えます。',
          action: FilledButton.icon(
            onPressed: () => context.push(Routes.maintenanceRecordNew),
            icon: const Icon(Icons.add),
            label: const Text('整備を記録する'),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: records.length,
        itemBuilder: (context, index) {
          final record = records[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () =>
                  context.push(Routes.maintenanceRecordEdit(record.id)),
              title: Text(record.title),
              subtitle: Text(
                '${Fmt.date(record.performedAt)} ・ '
                '${Fmt.distance(record.odometerKm)}'
                '${record.shopName == null ? "" : " ・ ${record.shopName}"}',
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Fmt.yen(record.cost),
                    style: context.texts.titleSmall,
                  ),
                  if (record.isDiy)
                    Text('DIY', style: context.texts.labelSmall),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
