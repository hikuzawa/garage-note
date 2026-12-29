import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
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

  List<FuelInputWarning> _warnings(bool isEn) {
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
      isEn: isEn,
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
    final l10n = context.l10n;
    final ok = await confirmDelete(
      context,
      title: l10n.t('この記録を削除しますか？', 'Delete this record?'),
      message: l10n.t(
        '削除すると燃費の計算からも除かれます。',
        'It will also be excluded from fuel economy calculations.',
      ),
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

    final l10n = context.l10n;
    final fuelType = _vehicle?.fuelType ?? FuelType.regular;
    final unit = fuelType.unit;
    final warnings = _warnings(l10n.isEnglish);
    final preview = _previewEconomy;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isNew
              ? l10n.recordRefuelLabel(fuelType)
              : l10n.t('記録を編集', 'Edit Record'),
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
              title: l10n.t('入力', 'Details'),
              icon: Icons.local_gas_station,
              child: Column(
                children: [
                  _dateTimeField(l10n),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _odometer,
                    autofocus: widget.isNew,
                    decoration: InputDecoration(
                      labelText: l10n.t('走行距離 *', 'Odometer *'),
                      suffixText: 'km',
                      helperText: _previous == null
                          ? null
                          : l10n.t(
                              '前回：${Fmt.distance(_previous!.odometerKm)}',
                              'Previous: ${Fmt.distance(_previous!.odometerKm, isEn: true)}',
                            ),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) =>
                        (v == null || double.tryParse(v.trim()) == null)
                        ? l10n.t('走行距離を入力してください', 'Please enter odometer reading')
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _volume,
                    decoration: InputDecoration(
                      labelText: '${l10n.fuelVolumeLabel(fuelType)} *',
                      suffixText: unit,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) {
                      final parsed = double.tryParse(v?.trim() ?? '');
                      if (parsed == null) {
                        return l10n.t('数値を入力してください', 'Please enter a number');
                      }
                      return parsed <= 0
                          ? l10n.t(
                              '0より大きい値を入力してください',
                              'Must be greater than 0',
                            )
                          : null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _totalCost,
                          decoration: InputDecoration(
                            labelText: l10n.t('金額', 'Total Cost'),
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
                          controller: _unitPrice,
                          decoration: InputDecoration(
                            labelText: l10n.t('単価', 'Unit Price'),
                            prefixText: l10n.currencySymbol,
                            suffixText: '/$unit',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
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
                      l10n.t(
                        'どちらか入力すると、もう一方を自動計算します',
                        'Enter either value to calculate the other automatically',
                      ),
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
                          l10n.t(
                            'この区間の燃費：${Fmt.fuelEconomy(preview, isEv: fuelType == FuelType.ev)}',
                            'Trip economy: ${Fmt.fuelEconomy(preview, isEv: fuelType == FuelType.ev)}',
                          ),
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
                        l10n.t('このまま保存もできます。', 'You can still save as-is.'),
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
              title: l10n.t('詳細', 'Options'),
              icon: Icons.tune,
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _isFullTank,
                    onChanged: (v) => setState(() => _isFullTank = v),
                    title: Text(l10n.t('満タンにした', 'Full Tank')),
                    subtitle: Text(
                      l10n.t(
                        '燃費の計算はこれを基準にします',
                        'Used as baseline for fuel economy calculations',
                      ),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _missedPrevious,
                    onChanged: (v) => setState(() => _missedPrevious = v),
                    title: Text(l10n.t('前回の記録を忘れた', 'Missed Previous Fill-Up')),
                    subtitle: Text(
                      l10n.t(
                        'この区間を燃費の計算から外します',
                        'Excludes this segment from fuel economy averages',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _station,
                    decoration: InputDecoration(
                      labelText: l10n.t('スタンド名', 'Station Name'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    decoration: InputDecoration(labelText: l10n.notes),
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

  Widget _dateTimeField(AppL10n l10n) => InkWell(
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
      decoration: InputDecoration(
        labelText: l10n.t('日時', 'Date & Time'),
        suffixIcon: const Icon(Icons.calendar_today, size: 18),
      ),
      child: Text(Fmt.dateTime(_filledAt, isEn: l10n.isEnglish)),
    ),
  );
}
