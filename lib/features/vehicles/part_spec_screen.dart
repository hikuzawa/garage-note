import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

/// パーツ適合情報の編集。
///
/// ここが埋まっているほど「パーツを探す」の検索精度が上がる。
/// ただし **入力を必須にはしない**。空でもメーカー・車種ベースの検索は成立する。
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('パーツ適合情報'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('保存'),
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
                      'わかる範囲で大丈夫です。空欄でも、メーカーと車種からパーツを探せます。',
                      style: context.texts.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'ワイパー',
            icon: Icons.water_drop_outlined,
            child: Column(
              children: [
                _hint('ワイパーを立てて実測するか、取扱説明書で確認できます。'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(_wiperDriver, '運転席', 'mm'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(_wiperPassenger, '助手席', 'mm'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _numberField(_wiperRear, 'リア', 'mm')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'バッテリー',
            icon: Icons.battery_charging_full,
            child: Column(
              children: [
                _hint('ボンネットを開け、バッテリー上面のラベルに書かれています。'),
                const SizedBox(height: 12),
                TextField(
                  controller: _battery,
                  decoration: const InputDecoration(
                    labelText: '型番',
                    hintText: '60B24L など',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'エンジンオイル',
            icon: Icons.oil_barrel_outlined,
            child: Column(
              children: [
                _hint('取扱説明書、またはオイルフィラーキャップに表記があります。'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _oilViscosity,
                        decoration: const InputDecoration(
                          labelText: '粘度',
                          hintText: '0W-20',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _oilSpec,
                        decoration: const InputDecoration(
                          labelText: '規格',
                          hintText: 'SP GF-6A',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _numberField(_oilCapacity, 'オイル量', 'L', decimal: true),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'その他',
            icon: Icons.more_horiz,
            child: Column(
              children: [
                TextField(
                  controller: _tireSize,
                  decoration: const InputDecoration(
                    labelText: 'タイヤサイズ',
                    hintText: '195/65R15 91H',
                    helperText: 'タイヤ側面に表記されています',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _cabinFilter,
                  decoration: const InputDecoration(
                    labelText: 'エアコンフィルター品番',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _engineFilter,
                  decoration: const InputDecoration(
                    labelText: 'エアクリーナー品番',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _sparkPlug,
                  decoration: const InputDecoration(labelText: 'スパークプラグ型番'),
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
