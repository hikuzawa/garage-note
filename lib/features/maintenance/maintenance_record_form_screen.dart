import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

/// 整備記録の入力。
///
/// 対象の消耗品を選ぶと、その消耗品の「最終交換」も自動で更新される。
class MaintenanceRecordFormScreen extends ConsumerStatefulWidget {
  const MaintenanceRecordFormScreen({
    required this.vehicleId,
    super.key,
    this.recordId,
  });

  final String vehicleId;
  final String? recordId;

  bool get isNew => recordId == null;

  @override
  ConsumerState<MaintenanceRecordFormScreen> createState() =>
      _MaintenanceRecordFormScreenState();
}

class _MaintenanceRecordFormScreenState
    extends ConsumerState<MaintenanceRecordFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _detail = TextEditingController();
  final _odometer = TextEditingController();
  final _cost = TextEditingController();
  final _shop = TextEditingController();

  DateTime _performedAt = DateTime.now();
  String? _itemId;
  bool _isDiy = false;

  bool _loading = true;
  bool _saving = false;
  List<MaintenanceItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(maintenanceRepositoryProvider);
    final vehicle = await ref
        .read(vehicleRepositoryProvider)
        .getById(widget.vehicleId);
    final items = await ref
        .read(databaseProvider)
        .maintenanceDao
        .getItems(widget.vehicleId, onlyEnabled: false);

    MaintenanceRecord? record;
    if (!widget.isNew) record = await repo.getRecord(widget.recordId!);

    if (!mounted) return;

    if (record != null) {
      _title.text = record.title;
      _detail.text = record.detail ?? '';
      _odometer.text = record.odometerKm.toStringAsFixed(0);
      _cost.text = record.cost?.toString() ?? '';
      _shop.text = record.shopName ?? '';
      _performedAt = record.performedAt;
      _itemId = record.maintenanceItemId;
      _isDiy = record.isDiy;
    } else {
      _odometer.text = vehicle?.currentOdometerKm.toStringAsFixed(0) ?? '';
    }

    setState(() {
      _items = items;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [_title, _detail, _odometer, _cost, _shop]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final companion = MaintenanceRecordsCompanion(
      vehicleId: Value(widget.vehicleId),
      maintenanceItemId: Value(_itemId),
      performedAt: Value(_performedAt),
      odometerKm: Value(double.parse(_odometer.text.trim())),
      title: Value(_title.text.trim()),
      detail: Value(_detail.text.trim().isEmpty ? null : _detail.text.trim()),
      cost: Value(int.tryParse(_cost.text.trim())),
      shopName: Value(_shop.text.trim().isEmpty ? null : _shop.text.trim()),
      isDiy: Value(_isDiy),
    );

    final repo = ref.read(maintenanceRepositoryProvider);
    try {
      if (widget.isNew) {
        await repo.createRecord(companion);
      } else {
        await repo.updateRecord(widget.recordId!, companion);
      }
      unawaited(ref.read(reviewPromptServiceProvider).maybePromptAfterAction());
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final ok = await confirmDelete(
      context,
      title: l10n.t('この整備記録を削除しますか？', 'Delete this service record?'),
      message: l10n.t(
        '対象の消耗品の「前回交換」も、残りの記録から引き直されます。',
        'The linked item\'s last replacement will be recalculated from remaining records.',
      ),
    );
    if (!ok) return;
    await ref
        .read(maintenanceRepositoryProvider)
        .deleteRecord(widget.recordId!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNew
              ? l10n.t('整備を記録', 'Log Service')
              : l10n.t('整備記録を編集', 'Edit Service Record'),
        ),
        actions: [
          if (!widget.isNew)
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: l10n.t('作業内容', 'Service Details'),
              icon: Icons.build_outlined,
              child: Column(
                children: [
                  DropdownButtonFormField<String?>(
                    initialValue: _itemId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.t('対象の消耗品', 'Linked Maintenance Item'),
                      helperText: l10n.t(
                        '選ぶと、その項目の「前回交換」が更新されます',
                        'Selecting an item updates its last replacement date & odometer',
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.t('指定しない', 'None')),
                      ),
                      for (final item in _items)
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(l10n.maintenanceItemName(item)),
                        ),
                    ],
                    onChanged: (v) {
                      setState(() {
                        _itemId = v;
                        if (v != null && _title.text.trim().isEmpty) {
                          final item = _items.firstWhere((i) => i.id == v);
                          final name = l10n.maintenanceItemName(item);
                          _title.text = l10n.t(
                            '$name 交換',
                            '$name Replacement',
                          );
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    decoration: InputDecoration(
                      labelText: l10n.t('作業名 *', 'Work Title *'),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.t('作業名を入力してください', 'Please enter a work title')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _detail,
                    decoration: InputDecoration(
                      labelText: l10n.t('詳細', 'Notes / Details'),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: l10n.t('実施情報', 'Record Info'),
              icon: Icons.event,
              child: Column(
                children: [
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _performedAt,
                        firstDate: DateTime(1990),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => _performedAt = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.t('実施日', 'Service Date'),
                        suffixIcon: const Icon(Icons.calendar_today, size: 18),
                      ),
                      child: Text(Fmt.date(_performedAt, isEn: l10n.isEnglish)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _odometer,
                    decoration: InputDecoration(
                      labelText: l10n.t('走行距離 *', 'Odometer *'),
                      suffixText: 'km',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) =>
                        (v == null || double.tryParse(v.trim()) == null)
                        ? l10n.t('走行距離を入力してください', 'Please enter odometer reading')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cost,
                          decoration: InputDecoration(
                            labelText: l10n.t('費用', 'Cost'),
                            prefixText: l10n.currencySymbol,
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _shop,
                          decoration: InputDecoration(
                            labelText: l10n.t('ショップ', 'Shop'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isDiy,
                    onChanged: (v) => setState(() => _isDiy = v),
                    title: Text(l10n.t('自分で作業した（DIY）', 'Did it myself (DIY)')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
