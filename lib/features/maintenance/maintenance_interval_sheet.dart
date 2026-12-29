import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';

/// 交換間隔と前回交換の入力結果。
class MaintenanceIntervalInput {
  const MaintenanceIntervalInput({
    this.intervalKm,
    this.intervalMonths,
    this.lastReplacedDate,
    this.lastReplacedOdometerKm,
    this.customName,
  });

  final double? intervalKm;
  final int? intervalMonths;
  final DateTime? lastReplacedDate;
  final double? lastReplacedOdometerKm;

  /// ユーザー定義の項目名。`category == custom` のときだけ使う。
  final String? customName;

  MaintenanceItemsCompanion toCompanion() => MaintenanceItemsCompanion(
    intervalKm: Value(intervalKm),
    intervalMonths: Value(intervalMonths),
    lastReplacedDate: Value(lastReplacedDate),
    lastReplacedOdometerKm: Value(lastReplacedOdometerKm),
    customName: customName == null ? const Value.absent() : Value(customName),
  );
}

/// 交換間隔の設定シートを開く。
Future<MaintenanceIntervalInput?> showMaintenanceIntervalSheet(
  BuildContext context, {
  required String title,
  MaintenanceItem? item,
  bool askName = false,
}) => showModalBottomSheet<MaintenanceIntervalInput>(
  context: context,
  isScrollControlled: true,
  builder: (context) =>
      _IntervalSheet(item: item, title: title, askName: askName),
);

/// シートの結果を保存する。新規なら作成、既存なら更新。
Future<void> applyIntervalInput(
  WidgetRef ref, {
  required MaintenanceIntervalInput input,
  required String vehicleId,
  MaintenanceItem? item,
}) async {
  final repo = ref.read(maintenanceRepositoryProvider);

  if (item == null) {
    await repo.createItem(
      MaintenanceItemsCompanion.insert(
        vehicleId: vehicleId,
        category: MaintenanceCategory.custom,
        customName: Value(input.customName),
        intervalKm: Value(input.intervalKm),
        intervalMonths: Value(input.intervalMonths),
        lastReplacedDate: Value(input.lastReplacedDate),
        lastReplacedOdometerKm: Value(input.lastReplacedOdometerKm),
        sortOrder: const Value(999),
      ),
    );
  } else {
    await repo.updateItem(item.id, input.toCompanion());
  }
}

class _IntervalSheet extends StatefulWidget {
  const _IntervalSheet({
    required this.title,
    required this.askName,
    this.item,
  });

  final MaintenanceItem? item;
  final String title;
  final bool askName;

  @override
  State<_IntervalSheet> createState() => _IntervalSheetState();
}

class _IntervalSheetState extends State<_IntervalSheet> {
  late final _name = TextEditingController(
    text: widget.item?.customName ?? '',
  );
  late final _km = TextEditingController(
    text: widget.item?.intervalKm?.toStringAsFixed(0) ?? '',
  );
  late final _months = TextEditingController(
    text: widget.item?.intervalMonths?.toString() ?? '',
  );
  late final _lastOdometer = TextEditingController(
    text: widget.item?.lastReplacedOdometerKm?.toStringAsFixed(0) ?? '',
  );

  late DateTime? _lastDate = widget.item?.lastReplacedDate;

  @override
  void dispose() {
    for (final c in [_name, _km, _months, _lastOdometer]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _canSave => !widget.askName || _name.text.trim().isNotEmpty;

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
            if (widget.askName) ...[
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.t('項目名 *', 'Item Name *'),
                  hintText: l10n.t(
                    'コーティング、下回り洗浄、クラッチ など',
                    'e.g. Ceramic coating, clutch, underbody wash',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.t(
                '距離と期間の、早く来る方で判定します。片方だけでも構いません。'
                '両方とも空にすると、期限判定なしの「記録だけ残す項目」になります。',
                'Tracked by whichever comes first (distance or time). '
                'Leave both blank to track as log-only without due dates.',
              ),
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (widget.item?.note != null) ...[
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
                      widget.item!.note!,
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
                    decoration: InputDecoration(
                      labelText: l10n.t('交換間隔（距離）', 'Distance Interval'),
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
                    decoration: InputDecoration(
                      labelText: l10n.t('交換間隔（期間）', 'Time Interval'),
                      suffixText: l10n.t('ヶ月', 'mo'),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Text(
              l10n.t('前回の交換', 'Last Replacement'),
              style: context.texts.titleSmall,
            ),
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
                  labelText: l10n.t('交換日', 'Date'),
                  suffixIcon: _lastDate == null
                      ? const Icon(Icons.calendar_today, size: 18)
                      : IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() => _lastDate = null),
                        ),
                ),
                child: Text(
                  _lastDate == null
                      ? l10n.notRecorded
                      : Fmt.date(_lastDate, isEn: l10n.isEnglish),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lastOdometer,
              decoration: InputDecoration(
                labelText: l10n.t('交換時の走行距離', 'Odometer at Replacement'),
                suffixText: 'km',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _canSave
                  ? () => Navigator.pop(
                      context,
                      MaintenanceIntervalInput(
                        intervalKm: double.tryParse(_km.text.trim()),
                        intervalMonths: int.tryParse(_months.text.trim()),
                        lastReplacedDate: _lastDate,
                        lastReplacedOdometerKm: double.tryParse(
                          _lastOdometer.text.trim(),
                        ),
                        customName: widget.askName
                            ? _name.text.trim()
                            : widget.item?.customName,
                      ),
                    )
                  : null,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
