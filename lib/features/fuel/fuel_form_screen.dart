import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../data/repositories/fuel_repository.dart';
import '../shared/widgets.dart';

/// 給油記録の入力。
///
/// 入力コストを最小にするのが最優先。必須は「走行距離・給油量・金額」の3つだけ。
/// 単価は金額から自動計算し、区間燃費もその場で見せる。
class FuelFormScreen extends ConsumerStatefulWidget {
  const FuelFormScreen({required this.vehicleId, super.key, this.recordId});

  final String vehicleId;

  /// null なら新規。
  final String? recordId;

  bool get isNew => recordId == null;

  @override
  ConsumerState<FuelFormScreen> createState() => _FuelFormScreenState();
}

class _FuelFormScreenState extends ConsumerState<FuelFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _odometer = TextEditingController();
  final _volume = TextEditingController();
  final _totalCost = TextEditingController();
  final _unitPrice = TextEditingController();
  final _station = TextEditingController();
  final _note = TextEditingController();

  DateTime _filledAt = DateTime.now();
  bool _isFullTank = true;
  bool _missedPrevious = false;

  bool _loading = true;
  bool _saving = false;

  /// 単価と金額の相互計算が無限ループしないようにするフラグ。
  bool _syncing = false;

  Vehicle? _vehicle;
  FuelRecord? _previous;

  @override
  void initState() {
    super.initState();
    _volume.addListener(_recalculate);
    _totalCost.addListener(_onTotalCostChanged);
    _unitPrice.addListener(_onUnitPriceChanged);
    _odometer.addListener(_refresh);
    _load();
  }

  Future<void> _load() async {
    final vehicle = await ref
        .read(vehicleRepositoryProvider)
        .getById(widget.vehicleId);
    final repo = ref.read(fuelRepositoryProvider);

    FuelRecord? record;
    if (!widget.isNew) {
      record = await repo.getById(widget.recordId!);
    }

    // 妥当性チェックの基準にする直前の記録。
    // 編集時は自分自身を除外する必要があるため、全件から探す。
    final all = await repo.getByVehicle(widget.vehicleId);
    final candidates = all.where((r) => r.id != widget.recordId).toList();

    if (!mounted) return;

    if (record != null) {
      _odometer.text = record.odometerKm.toStringAsFixed(0);
      _volume.text = record.volume.toString();
      _totalCost.text = record.totalCost?.toString() ?? '';
      _unitPrice.text = record.unitPrice?.toString() ?? '';
      _station.text = record.stationName ?? '';
      _note.text = record.note ?? '';
      _filledAt = record.filledAt;
      _isFullTank = record.isFullTank;
      _missedPrevious = record.missedPrevious;
      _previous = candidates
          .where((r) => r.odometerKm < record!.odometerKm)
          .lastOrNull;
    } else {
      _previous = candidates.lastOrNull;
      // 前回の走行距離を初期値にすると入力が楽になる…が、
      // そのまま保存されると距離が進んでいない記録になるので空のままにする。
      _station.text = _previous?.stationName ?? '';
    }

    setState(() {
      _vehicle = vehicle;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _odometer,
      _volume,
      _totalCost,
      _unitPrice,
      _station,
      _note,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _refresh() => setState(() {});

  void _recalculate() {
    // 給油量が変わったら、入っている方（金額優先）からもう一方を引き直す。
    if (_totalCost.text.trim().isNotEmpty) {
      _onTotalCostChanged();
    } else if (_unitPrice.text.trim().isNotEmpty) {
      _onUnitPriceChanged();
    } else {
      _refresh();
    }
  }

  void _onTotalCostChanged() {
    if (_syncing) return;
    final volume = double.tryParse(_volume.text.trim());
    final total = double.tryParse(_totalCost.text.trim());
    _syncing = true;
    if (volume != null && volume > 0 && total != null) {
      _unitPrice.text = (total / volume).toStringAsFixed(1);
    }
    _syncing = false;
    _refresh();
  }

  void _onUnitPriceChanged() {
    if (_syncing) return;
    // 金額が手入力されているときは、単価から金額を上書きしない。
    if (_totalCost.text.trim().isNotEmpty) return;
    final volume = double.tryParse(_volume.text.trim());
    final price = double.tryParse(_unitPrice.text.trim());
    _syncing = true;
    if (volume != null && volume > 0 && price != null) {
      _totalCost.text = (price * volume).round().toString();
    }
    _syncing = false;
    _refresh();
  }

  List<FuelInputWarning> get _warnings {
    final odo = double.tryParse(_odometer.text.trim());
    final volume = double.tryParse(_volume.text.trim());
    if (odo == null || volume == null || volume <= 0) return const [];

    return validateFuelInput(
      odometerKm: odo,
      volume: volume,
      isFullTank: _isFullTank,
      previousOdometerKm: _missedPrevious ? null : _previous?.odometerKm,
      tankCapacityL: _vehicle?.tankCapacityL,
      economyUnit: _vehicle?.fuelType.economyUnit ?? 'km/L',
    );
  }

  /// この給油で確定する区間燃費のプレビュー。
  double? get _previewEconomy {
    if (!_isFullTank || _missedPrevious) return null;
    final odo = double.tryParse(_odometer.text.trim());
    final volume = double.tryParse(_volume.text.trim());
    final prev = _previous;
    if (odo == null || volume == null || volume <= 0 || prev == null) {
      return null;
    }
    final distance = odo - prev.odometerKm;
    return distance > 0 ? distance / volume : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final companion = FuelRecordsCompanion(
      vehicleId: Value(widget.vehicleId),
      filledAt: Value(_filledAt),
      odometerKm: Value(double.parse(_odometer.text.trim())),
      volume: Value(double.parse(_volume.text.trim())),
      unitPrice: Value(double.tryParse(_unitPrice.text.trim())),
      totalCost: Value(int.tryParse(_totalCost.text.trim())),
      isFullTank: Value(_isFullTank),
      missedPrevious: Value(_missedPrevious),
      stationName: Value(
        _station.text.trim().isEmpty ? null : _station.text.trim(),
      ),
      note: Value(_note.text.trim().isEmpty ? null : _note.text.trim()),
    );

    final repo = ref.read(fuelRepositoryProvider);
    try {
      if (widget.isNew) {
        await repo.create(companion);
      } else {
        await repo.update(widget.recordId!, companion);
      }
      unawaited(ref.read(reviewPromptServiceProvider).maybePromptAfterAction());
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDelete(
      context,
      title: 'この記録を削除しますか？',
      message: '削除すると燃費の計算からも除かれます。',
    );
    if (!ok) return;
    await ref.read(fuelRepositoryProvider).delete(widget.recordId!);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final fuelType = _vehicle?.fuelType ?? FuelType.regular;
    final unit = fuelType.unit;
    final warnings = _warnings;
    final preview = _previewEconomy;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNew ? '${fuelType.refuelLabel}を記録' : '記録を編集',
        ),
        actions: [
          if (!widget.isNew)
            IconButton(
              tooltip: '削除',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('保存'),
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
              title: '入力',
              icon: Icons.local_gas_station,
              child: Column(
                children: [
                  _dateTimeField(),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _odometer,
                    autofocus: widget.isNew,
                    decoration: InputDecoration(
                      labelText: '走行距離 *',
                      suffixText: 'km',
                      helperText: _previous == null
                          ? null
                          : '前回：${Fmt.distance(_previous!.odometerKm)}',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) =>
                        (v == null || double.tryParse(v.trim()) == null)
                        ? '走行距離を入力してください'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _volume,
                    decoration: InputDecoration(
                      labelText:
                          '${fuelType == FuelType.ev ? "充電量" : "給油量"} *',
                      suffixText: unit,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null) return '数値を入力してください';
                      return parsed <= 0 ? '0より大きい値を入力してください' : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _totalCost,
                          decoration: const InputDecoration(
                            labelText: '金額',
                            prefixText: '¥',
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
                          controller: _unitPrice,
                          decoration: InputDecoration(
                            labelText: '単価',
                            prefixText: '¥',
                            suffixText: '/$unit',
                          ),
                          keyboardType:
                              const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'どちらか入力すると、もう一方を自動計算します',
                      style: context.texts.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: 16),
              Card(
                color: context.colors.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.speed,
                        color: context.colors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'この区間の燃費：'
                          '${Fmt.fuelEconomy(preview, isEv: fuelType == FuelType.ev)}',
                          style: context.texts.titleMedium?.copyWith(
                            color: context.colors.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (warnings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                color: context.statusColors.dueSoon.withValues(alpha: 0.12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final warning in warnings)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 18,
                                color: context.statusColors.dueSoon,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(warning.message)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'このまま保存もできます。',
                        style: context.texts.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SectionCard(
              title: '詳細',
              icon: Icons.tune,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isFullTank,
                    onChanged: (v) => setState(() => _isFullTank = v),
                    title: const Text('満タンにした'),
                    subtitle: const Text('燃費の計算はこれを基準にします'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _missedPrevious,
                    onChanged: (v) => setState(() => _missedPrevious = v),
                    title: const Text('前回の記録を忘れた'),
                    subtitle: const Text('この区間を燃費の計算から外します'),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _station,
                    decoration: const InputDecoration(labelText: 'スタンド名'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    decoration: const InputDecoration(labelText: 'メモ'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dateTimeField() => InkWell(
    onTap: () async {
      final date = await showDatePicker(
        context: context,
        initialDate: _filledAt,
        firstDate: DateTime(2000),
        lastDate: DateTime.now().add(const Duration(days: 1)),
      );
      if (date == null || !mounted) return;
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_filledAt),
      );
      setState(() {
        _filledAt = DateTime(
          date.year,
          date.month,
          date.day,
          time?.hour ?? _filledAt.hour,
          time?.minute ?? _filledAt.minute,
        );
      });
    },
    child: InputDecorator(
      decoration: const InputDecoration(
        labelText: '日時',
        suffixIcon: Icon(Icons.calendar_today, size: 18),
      ),
      child: Text(Fmt.dateTime(_filledAt)),
    ),
  );
}
