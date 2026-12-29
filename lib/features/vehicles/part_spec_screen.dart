import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

/// パーツ適合情報の編集。
class PartSpecScreen extends ConsumerStatefulWidget {
  const PartSpecScreen({required this.vehicleId, super.key});

  final String vehicleId;

  @override
  ConsumerState<PartSpecScreen> createState() => _PartSpecScreenState();
}

class _PartSpecScreenState extends ConsumerState<PartSpecScreen> {
  final _wiperDriver = TextEditingController();
  final _wiperPassenger = TextEditingController();
  final _wiperRear = TextEditingController();
  final _battery = TextEditingController();
  final _oilViscosity = TextEditingController();
  final _oilSpec = TextEditingController();
  final _oilCapacity = TextEditingController();
  final _tireSize = TextEditingController();
  final _engineFilter = TextEditingController();
  final _cabinFilter = TextEditingController();
  final _sparkPlug = TextEditingController();

  bool _loading = true;
  bool _saving = false;

  List<TextEditingController> get _controllers => [
    _wiperDriver,
    _wiperPassenger,
    _wiperRear,
    _battery,
    _oilViscosity,
    _oilSpec,
    _oilCapacity,
    _tireSize,
    _engineFilter,
    _cabinFilter,
    _sparkPlug,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final spec = await ref
        .read(vehicleRepositoryProvider)
        .getPartSpec(widget.vehicleId);
    if (!mounted) return;

    if (spec != null) {
      _wiperDriver.text = spec.wiperDriverMm?.toString() ?? '';
      _wiperPassenger.text = spec.wiperPassengerMm?.toString() ?? '';
      _wiperRear.text = spec.wiperRearMm?.toString() ?? '';
      _battery.text = spec.batteryModel ?? '';
      _oilViscosity.text = spec.oilViscosity ?? '';
      _oilSpec.text = spec.oilSpec ?? '';
      _oilCapacity.text = spec.oilCapacityL?.toString() ?? '';
      _tireSize.text = spec.tireSize ?? '';
      _engineFilter.text = spec.engineAirFilterNo ?? '';
      _cabinFilter.text = spec.cabinAirFilterNo ?? '';
      _sparkPlug.text = spec.sparkPlugModel ?? '';
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  int? _int(TextEditingController c) =>
      c.text.trim().isEmpty ? null : int.tryParse(c.text.trim());

  double? _double(TextEditingController c) =>
      c.text.trim().isEmpty ? null : double.tryParse(c.text.trim());

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(vehicleRepositoryProvider)
        .savePartSpec(
          widget.vehicleId,
          VehiclePartSpecsCompanion(
            vehicleId: Value(widget.vehicleId),
            wiperDriverMm: Value(_int(_wiperDriver)),
            wiperPassengerMm: Value(_int(_wiperPassenger)),
            wiperRearMm: Value(_int(_wiperRear)),
            batteryModel: Value(_text(_battery)),
            oilViscosity: Value(_text(_oilViscosity)),
            oilSpec: Value(_text(_oilSpec)),
            oilCapacityL: Value(_double(_oilCapacity)),
            tireSize: Value(_text(_tireSize)),
            engineAirFilterNo: Value(_text(_engineFilter)),
            cabinAirFilterNo: Value(_text(_cabinFilter)),
            sparkPlugModel: Value(_text(_sparkPlug)),
          ),
        );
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
        title: Text(l10n.t('パーツ適合情報', 'Parts & Specs')),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: Text(l10n.save),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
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
                      l10n.t(
                        'わかる範囲で大丈夫です。空欄でも、メーカーと車種からパーツを探せます。',
                        'Fill in whatever you know. Even if blank, you can still search parts by make & model.',
                      ),
                      style: context.texts.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('ワイパー', 'Wipers'),
            icon: Icons.water_drop_outlined,
            child: Column(
              children: [
                _hint(
                  l10n.t(
                    'ワイパーを立てて実測するか、取扱説明書で確認できます。',
                    'Measure the blades directly or check your owner\'s manual.',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        _wiperDriver,
                        l10n.t('運転席', 'Driver'),
                        'mm',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        _wiperPassenger,
                        l10n.t('助手席', 'Passenger'),
                        'mm',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        _wiperRear,
                        l10n.t('リア', 'Rear'),
                        'mm',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('バッテリー', 'Battery'),
            icon: Icons.battery_charging_full,
            child: Column(
              children: [
                _hint(
                  l10n.t(
                    'ボンネットを開け、バッテリー上面のラベルに書かれています。',
                    'Check the group size / model label on top of the battery.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _battery,
                  decoration: InputDecoration(
                    labelText: l10n.t('型番', 'Model / Group Size'),
                    hintText: l10n.t('60B24L など', 'e.g. Group 35 / 60B24L'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('エンジンオイル', 'Engine Oil'),
            icon: Icons.oil_barrel_outlined,
            child: Column(
              children: [
                _hint(
                  l10n.t(
                    '取扱説明書、またはオイルフィラーキャップに表記があります。',
                    'Found on the oil filler cap or in your owner\'s manual.',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _oilViscosity,
                        decoration: InputDecoration(
                          labelText: l10n.t('粘度', 'Viscosity'),
                          hintText: '0W-20',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _oilSpec,
                        decoration: InputDecoration(
                          labelText: l10n.t('規格', 'Spec'),
                          hintText: 'SP GF-6A',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _numberField(
                  _oilCapacity,
                  l10n.t('オイル量', 'Capacity'),
                  'L',
                  decimal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: l10n.t('その他', 'Other'),
            icon: Icons.more_horiz,
            child: Column(
              children: [
                TextField(
                  controller: _tireSize,
                  decoration: InputDecoration(
                    labelText: l10n.t('タイヤサイズ', 'Tire Size'),
                    hintText: '195/65R15 91H',
                    helperText: l10n.t(
                      'タイヤ側面に表記されています',
                      'Printed on the tire sidewall',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _cabinFilter,
                  decoration: InputDecoration(
                    labelText: l10n.t('エアコンフィルター品番', 'Cabin Air Filter Part #'),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _engineFilter,
                  decoration: InputDecoration(
                    labelText: l10n.t('エアクリーナー品番', 'Engine Air Filter Part #'),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _sparkPlug,
                  decoration: InputDecoration(
                    labelText: l10n.t('スパークプラグ型番', 'Spark Plug Model'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hint(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: context.texts.bodySmall?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );

  Widget _numberField(
    TextEditingController controller,
    String label,
    String suffix, {
    bool decimal = false,
  }) => TextField(
    controller: controller,
    decoration: InputDecoration(labelText: label, suffixText: suffix),
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    inputFormatters: decimal
        ? null
        : [FilteringTextInputFormatter.digitsOnly],
  );
}
