import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/models/maintenance_catalog.dart';
import '../shared/widgets.dart';
import 'maintenance_interval_sheet.dart';
import 'part_presets_screen.dart';

/// 消耗品の一覧・有効無効の切り替え・手動での追加。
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
        label: const Text('項目を自分で追加'),
      ),
      body: AsyncBuilder(
        value: itemsAsync,
        builder: (items) {
          // 有効なものを上に集める。オフにした項目を探し回らずに済むように。
          final enabled = items.where((i) => i.isEnabled).toList();
          final disabled = items.where((i) => !i.isEnabled).toList();

          return ListView(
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
              for (final item in enabled)
                _ItemTile(vehicleId: vehicleId, item: item),
              if (disabled.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  '管理していない項目',
                  style: context.texts.titleSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final item in disabled)
                  _ItemTile(vehicleId: vehicleId, item: item),
              ],
              const SizedBox(height: 16),
              Card(
                color: context.colors.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 20,
                        color: context.colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'リストにない項目は「項目を自分で追加」から登録できます。'
                          'コーティングやクラッチなど、何でも管理できます。',
                          style: context.texts.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String itemName(MaintenanceItem item) =>
      item.category == MaintenanceCategory.custom
      ? (item.customName ?? 'その他')
      : MaintenanceCatalog.label(item.category);

  Future<void> _addCustom(BuildContext context, WidgetRef ref) async {
    final input = await showMaintenanceIntervalSheet(
      context,
      title: '項目を追加',
      askName: true,
    );
    if (input == null) return;

    await applyIntervalInput(ref, input: input, vehicleId: vehicleId);
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.vehicleId, required this.item});

  final String vehicleId;
  final MaintenanceItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = MaintenanceItemsScreen.itemName(item);
    final presets = ref.watch(partPresetsProvider(item.id)).value ?? const [];

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          SwitchListTile(
            value: item.isEnabled,
            onChanged: (v) => ref
                .read(maintenanceRepositoryProvider)
                .setEnabled(item.id, enabled: v),
            title: Text(name),
            subtitle: Text(_intervalText(item)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Row(
              children: [
                if (presets.isNotEmpty) ...[
                  Icon(Icons.star, size: 14, color: context.colors.primary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      presets.first.title,
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ] else
                  const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PartPresetsScreen(
                        vehicleId: vehicleId,
                        maintenanceItemId: item.id,
                        title: name,
                      ),
                    ),
                  ),
                  child: const Text('使う部品'),
                ),
                TextButton(
                  onPressed: () => _editInterval(context, ref, name),
                  child: const Text('間隔を設定'),
                ),
                if (item.category == MaintenanceCategory.custom)
                  IconButton(
                    tooltip: '削除',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => _delete(context, ref, name),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _intervalText(MaintenanceItem item) {
    final parts = <String>[
      if (item.intervalKm != null)
        '${Fmt.distanceValue(item.intervalKm)}kmごと',
      if (item.intervalMonths != null) '${item.intervalMonths}ヶ月ごと',
    ];
    return parts.isEmpty ? '交換間隔なし（記録のみ）' : parts.join(' / ');
  }

  Future<void> _editInterval(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final input = await showMaintenanceIntervalSheet(
      context,
      title: name,
      item: item,
    );
    if (input == null) return;

    await applyIntervalInput(
      ref,
      input: input,
      vehicleId: vehicleId,
      item: item,
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final ok = await confirmDelete(
      context,
      title: '「$name」を削除しますか？',
      message: 'この項目の設定と、登録した部品のメモが削除されます。整備の記録は残ります。',
    );
    if (!ok) return;
    await ref.read(maintenanceRepositoryProvider).deleteItem(item.id);
  }
}
