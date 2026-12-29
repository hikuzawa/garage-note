import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/legal_event_repository.dart';
import '../shared/widgets.dart';

/// 車検・保険・税などの期限一覧。
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final vehicle = ref.watch(currentVehicleProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('期限', 'Deadlines'))),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addCustom(context, ref, vehicle.id),
              icon: const Icon(Icons.add),
              label: Text(l10n.t('期限を追加', 'Add Deadline')),
            ),
      body: vehicle == null
          ? EmptyState(
              icon: Icons.event_outlined,
              title: l10n.t('車両を登録すると管理できます', 'Add a vehicle to manage deadlines'),
            )
          : AsyncBuilder(
              value: ref.watch(legalEventsProvider(vehicle.id)),
              builder: (views) => ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                children: [
                  Card(
                    color: context.colors.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 20,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.t(
                                '初期値は一般的な周期からの見積もりです。'
                                '車検証や保険証券を確認して、正しい日付に修正してください。',
                                'Initial dates are estimates based on standard cycles. '
                                'Please check your registration or policy documents and adjust as needed.',
                              ),
                              style: context.texts.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final view in views)
                    _EventCard(view: view, vehicleId: vehicle.id),
                ],
              ),
            ),
    );
  }

  Future<void> _addCustom(
    BuildContext context,
    WidgetRef ref,
    String vehicleId,
  ) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.t('期限を追加', 'Add Deadline')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.t('名称', 'Title'),
            hintText: l10n.t(
              '駐車場の更新、ETCカードの有効期限 など',
              'e.g. Parking permit, registration renewal',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;

    await ref
        .read(legalEventRepositoryProvider)
        .create(
          LegalEventsCompanion.insert(
            vehicleId: vehicleId,
            type: LegalEventType.custom,
            title: Value(name),
            recurrenceMonths: const Value(12),
          ),
        );
  }
}

class _EventCard extends ConsumerWidget {
  const _EventCard({required this.view, required this.vehicleId});

  final LegalEventView view;
  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isEn = l10n.isEnglish;
    final name = l10n.legalEventName(view.event);
    final days = view.remainingDays;
    final status = days == null
        ? MaintenanceStatus.unknown
        : days < 0
        ? MaintenanceStatus.overdue
        : days <= 30
        ? MaintenanceStatus.dueSoon
        : days <= 60
        ? MaintenanceStatus.caution
        : MaintenanceStatus.ok;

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
                    name,
                    style: context.texts.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusChip(status: status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              view.event.dueDate == null
                  ? l10n.t('期限が未設定です', 'Due date not set')
                  : isEn
                  ? '${Fmt.date(view.event.dueDate, isEn: true)} (${Fmt.remainingDays(days, isEn: true)})'
                  : '${Fmt.date(view.event.dueDate)}  （${Fmt.remainingDays(days)}）',
              style: context.texts.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: view.event.dueDate == null
                    ? context.colors.onSurfaceVariant
                    : context.statusColors.forStatus(status),
              ),
            ),
            if (view.event.lastDoneDate != null)
              Text(
                l10n.t(
                  '前回：${Fmt.date(view.event.lastDoneDate)}${view.event.lastCost == null ? "" : " / ${Fmt.yen(view.event.lastCost)}"}',
                  'Last: ${Fmt.date(view.event.lastDoneDate, isEn: true)}${view.event.lastCost == null ? "" : " / ${Fmt.yen(view.event.lastCost, isEn: true)}"}',
                ),
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            if (view.event.note != null && view.event.note!.isNotEmpty)
              Text(
                view.event.note!,
                style: context.texts.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _edit(context, ref),
                  child: Text(l10n.edit),
                ),
                const SizedBox(width: 4),
                FilledButton(
                  onPressed: () => _markDone(context, ref, name),
                  child: Text(l10n.t('完了した', 'Mark Done')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<_EventInput>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EventSheet(view: view),
    );
    if (result == null) return;

    await ref
        .read(legalEventRepositoryProvider)
        .update(
          view.event.id,
          LegalEventsCompanion(
            dueDate: Value(result.dueDate),
            recurrenceMonths: Value(result.recurrenceMonths),
            note: Value(result.note),
          ),
        );
  }

  Future<void> _markDone(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    final l10n = context.l10n;
    final costController = TextEditingController(
      text: view.event.lastCost?.toString() ?? '',
    );
    var date = DateTime.now();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.t('$name を完了', 'Complete $name')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.t('実施日', 'Date Completed')),
                subtitle: Text(Fmt.date(date, isEn: l10n.isEnglish)),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => date = picked);
                },
              ),
              TextField(
                controller: costController,
                decoration: InputDecoration(
                  labelText: l10n.t('かかった費用', 'Cost'),
                  prefixText: l10n.currencySymbol,
                  helperText: l10n.t(
                    '維持費の集計に反映されます',
                    'Added to your ownership cost summary',
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.t('完了にする', 'Confirm')),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    await ref
        .read(legalEventRepositoryProvider)
        .markDone(
          id: view.event.id,
          doneDate: date,
          cost: int.tryParse(costController.text.trim()),
        );
  }
}

class _EventInput {
  const _EventInput({this.dueDate, this.recurrenceMonths, this.note});

  final DateTime? dueDate;
  final int? recurrenceMonths;
  final String? note;
}

class _EventSheet extends StatefulWidget {
  const _EventSheet({required this.view});

  final LegalEventView view;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  late final _note = TextEditingController(text: widget.view.event.note ?? '');
  late final _recurrence = TextEditingController(
    text: widget.view.event.recurrenceMonths?.toString() ?? '',
  );
  late DateTime? _dueDate = widget.view.event.dueDate;

  @override
  void dispose() {
    _note.dispose();
    _recurrence.dispose();
    super.dispose();
  }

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
              l10n.legalEventName(widget.view.event),
              style: context.texts.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dueDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _dueDate = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.t('次回の期限', 'Next Due Date'),
                  suffixIcon: const Icon(Icons.calendar_today, size: 18),
                ),
                child: Text(
                  _dueDate == null
                      ? l10n.notSet
                      : Fmt.date(_dueDate, isEn: l10n.isEnglish),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _recurrence,
              decoration: InputDecoration(
                labelText: l10n.t('更新の周期', 'Renewal Cycle'),
                suffixText: l10n.t('ヶ月', 'months'),
                helperText: l10n.t(
                  '「完了した」を押したときの、次回日の計算に使います',
                  'Used to calculate the next due date when marked done',
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: l10n.notes,
                hintText: l10n.t(
                  '保険会社、証券番号 など',
                  'e.g. Insurer, policy number',
                ),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                _EventInput(
                  dueDate: _dueDate,
                  recurrenceMonths: int.tryParse(_recurrence.text.trim()),
                  note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                ),
              ),
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
