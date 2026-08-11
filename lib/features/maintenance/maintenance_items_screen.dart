import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/models/maintenance_catalog.dart';
import '../shared/widgets.dart';

/// 消耗品の一覧と有効/無効の切り替え。
class MaintenanceItemsScreen extends ConsumerWidget {
  const MaintenanceItemsScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(allMaintenanceItemsProvider(vehicleId));

    return Scaffold(
      appBar: AppBar(title: const Text('消耗品の設定')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCustom(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('項目を追加'),
      ),
      body: AsyncBuilder(
        value: itemsAsync,
        builder: (items) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Text(
              '管理したい項目をオンにしてください。'
              'オフにしたものは一覧と通知から外れます（記録は消えません）。',
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (final item in items)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: SwitchListTile(
                  value: item.isEnabled,
                  onChanged: (v) => ref
                      .read(maintenanceRepositoryProvider)
                      .setEnabled(item.id, enabled: v),
                  title: Text(_name(item)),
                  subtitle: Text(_intervalText(item)),
                  secondary: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editItem(context, ref, item),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _name(MaintenanceItem item) =>
      item.category == MaintenanceCategory.custom
      ? (item.customName ?? 'その他')
      : MaintenanceCatalog.label(item.category);

  static String _intervalText(MaintenanceItem item) {
    final parts = <String>[
      if (item.intervalKm != null)
        '${Fmt.distanceValue(item.intervalKm)}kmごと',
      if (item.intervalMonths != null) '${item.intervalMonths}ヶ月ごと',
    ];
    return parts.isEmpty ? '交換間隔なし（記録のみ）' : parts.join(' / ');
  }

  Future<void> _editItem(
    BuildContext context,
    WidgetRef ref,
    MaintenanceItem item,
  ) async {
    final result = await showModalBottomSheet<_IntervalInput>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _IntervalSheet(item: item, title: _name(item)),
    );
    if (result == null) return;

    await ref
        .read(maintenanceRepositoryProvider)
        .updateItem(
          item.id,
          MaintenanceItemsCompanion(
            intervalKm: Value(result.intervalKm),
            intervalMonths: Value(result.intervalMonths),
            lastReplacedDate: Value(result.lastReplacedDate),
            lastReplacedOdometerKm: Value(result.lastReplacedOdometerKm),
          ),
        );
  }

  Future<void> _addCustom(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('項目を追加'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: '名称',
            hintText: 'コーティング、下回り洗浄 など',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('追加'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    await ref
        .read(maintenanceRepositoryProvider)
        .createItem(
          MaintenanceItemsCompanion.insert(
            vehicleId: vehicleId,
            category: MaintenanceCategory.custom,
            customName: Value(name),
            sortOrder: const Value(999),
          ),
        );
  }
}

class _IntervalInput {
  const _IntervalInput({
    this.intervalKm,
    this.intervalMonths,
    this.lastReplacedDate,
    this.lastReplacedOdometerKm,
  });

  final double? intervalKm;
  final int? intervalMonths;
  final DateTime? lastReplacedDate;
  final double? lastReplacedOdometerKm;
}

class _IntervalSheet extends StatefulWidget {
  const _IntervalSheet({required this.item, required this.title});

  final MaintenanceItem item;
  final String title;

  @override
  State<_IntervalSheet> createState() => _IntervalSheetState();
}

class _IntervalSheetState extends State<_IntervalSheet> {
  late final _km = TextEditingController(
    text: widget.item.intervalKm?.toStringAsFixed(0) ?? '',
  );
  late final _months = TextEditingController(
    text: widget.item.intervalMonths?.toString() ?? '',
  );
  late final _lastOdometer = TextEditingController(
    text: widget.item.lastReplacedOdometerKm?.toStringAsFixed(0) ?? '',
  );

  late DateTime? _lastDate = widget.item.lastReplacedDate;

  @override
  void dispose() {
    _km.dispose();
    _months.dispose();
    _lastOdometer.dispose();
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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: context.texts.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '距離と期間の、早く来る方で判定します。片方だけでも構いません。',
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (widget.item.note != null) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 16,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.item.note!,
                    style: context.texts.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _km,
                  decoration: const InputDecoration(
                    labelText: '交換間隔（距離）',
                    suffixText: 'km',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _months,
                  decoration: const InputDecoration(
                    labelText: '交換間隔（期間）',
                    suffixText: 'ヶ月',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('前回の交換', style: context.texts.titleSmall),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _lastDate ?? DateTime.now(),
                firstDate: DateTime(1990),
                lastDate: DateTime.now(),
              );
              if (picked != null) setState(() => _lastDate = picked);
            },
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: '交換日',
                suffixIcon: _lastDate == null
                    ? const Icon(Icons.calendar_today, size: 18)
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () => setState(() => _lastDate = null),
                      ),
              ),
              child: Text(_lastDate == null ? '未記録' : Fmt.date(_lastDate)),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _lastOdometer,
            decoration: const InputDecoration(
              labelText: '交換時の走行距離',
              suffixText: 'km',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              _IntervalInput(
                intervalKm: double.tryParse(_km.text.trim()),
                intervalMonths: int.tryParse(_months.text.trim()),
                lastReplacedDate: _lastDate,
                lastReplacedOdometerKm: double.tryParse(
                  _lastOdometer.text.trim(),
                ),
              ),
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    ),
  );
}
