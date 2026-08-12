import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/shaken_calculator.dart';
import '../../domain/services/shakensho_qr_parser.dart';
import '../shared/widgets.dart';
import 'shakensho_scanner_screen.dart';
import 'vehicle_catalog_picker.dart';

/// 車両の登録・編集。
///
/// 入力項目が多いので、必須の「基本」だけ先に見せ、
/// 残りは折りたたんでおく。最初の1台を登録するハードルを下げるため。
class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.vehicleId});

  /// null なら新規登録。
  final String? vehicleId;

  bool get isNew => vehicleId == null;

  @override
  ConsumerState<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends ConsumerState<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _maker = TextEditingController();
  final _model = TextEditingController();
  final _grade = TextEditingController();
  final _modelCode = TextEditingController();
  final _displacement = TextEditingController();
  final _plateRegion = TextEditingController();
  final _plateClass = TextEditingController();
  final _plateKana = TextEditingController();
  final _plateNumber = TextEditingController();
  final _color = TextEditingController();
  final _tankCapacity = TextEditingController();
  final _purchaseOdometer = TextEditingController();
  final _purchasePrice = TextEditingController();
  final _currentOdometer = TextEditingController();
  final _note = TextEditingController();
  final _generationCode = TextEditingController();
  final _generationPhase = TextEditingController();
  final _modelYear = TextEditingController();

  VehicleKind _kind = VehicleKind.car;
  FuelType _fuelType = FuelType.regular;
  DateTime? _firstRegistration;
  DateTime? _purchaseDate;
  bool _isCargo = false;
  bool _isSevereCondition = false;

  /// カタログのメーカー id。手入力だけで登録した場合は null のまま。
  String? _catalogMakerId;

  /// 車検証から読み取った車検満了日。保存後に期限へ反映する。
  DateTime? _scannedExpiry;

  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    if (widget.isNew) {
      _loading = false;
      _showDetails = false;
    } else {
      _load();
    }
    for (final c in _allControllers) {
      c.addListener(_markDirty);
    }
  }

  List<TextEditingController> get _allControllers => [
    _name,
    _maker,
    _model,
    _grade,
    _modelCode,
    _displacement,
    _plateRegion,
    _plateClass,
    _plateKana,
    _plateNumber,
    _color,
    _tankCapacity,
    _purchaseOdometer,
    _purchasePrice,
    _currentOdometer,
    _note,
    _generationCode,
    _generationPhase,
    _modelYear,
  ];

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _load() async {
    final vehicle = await ref
        .read(vehicleRepositoryProvider)
        .getById(widget.vehicleId!);
    if (!mounted || vehicle == null) return;

    _name.text = vehicle.name;
    _maker.text = vehicle.maker ?? '';
    _model.text = vehicle.model ?? '';
    _grade.text = vehicle.grade ?? '';
    _modelCode.text = vehicle.modelCode ?? '';
    _displacement.text = vehicle.displacementCc?.toString() ?? '';
    _plateRegion.text = vehicle.plateRegion ?? '';
    _plateClass.text = vehicle.plateClass ?? '';
    _plateKana.text = vehicle.plateKana ?? '';
    _plateNumber.text = vehicle.plateNumber ?? '';
    _color.text = vehicle.color ?? '';
    _tankCapacity.text = vehicle.tankCapacityL?.toString() ?? '';
    _purchaseOdometer.text = vehicle.purchaseOdometerKm?.toString() ?? '';
    _purchasePrice.text = vehicle.purchasePrice?.toString() ?? '';
    _currentOdometer.text = vehicle.currentOdometerKm.toStringAsFixed(0);
    _note.text = vehicle.note ?? '';
    _generationCode.text = vehicle.generationCode ?? '';
    _generationPhase.text = vehicle.generationPhase ?? '';
    _modelYear.text = vehicle.modelYear?.toString() ?? '';

    setState(() {
      _catalogMakerId = vehicle.catalogMakerId;
      _kind = vehicle.kind;
      _fuelType = vehicle.fuelType;
      _firstRegistration = vehicle.firstRegistrationDate;
      _purchaseDate = vehicle.purchaseDate;
      _isCargo = vehicle.isCargo;
      _isSevereCondition = vehicle.isSevereCondition;
      _loading = false;
      _showDetails = true;
      _dirty = false;
    });
  }

  @override
  void dispose() {
    for (final c in _allControllers) {
      c.dispose();
    }
    super.dispose();
  }

  double? _toDouble(TextEditingController c) =>
      c.text.trim().isEmpty ? null : double.tryParse(c.text.trim());

  int? _toInt(TextEditingController c) =>
      c.text.trim().isEmpty ? null : int.tryParse(c.text.trim());

  String? _toText(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final companion = VehiclesCompanion(
      name: Value(_name.text.trim()),
      kind: Value(_kind),
      maker: Value(_toText(_maker)),
      model: Value(_toText(_model)),
      grade: Value(_toText(_grade)),
      modelCode: Value(_toText(_modelCode)),
      catalogMakerId: Value(_catalogMakerId),
      generationCode: Value(_toText(_generationCode)),
      generationPhase: Value(_toText(_generationPhase)),
      modelYear: Value(_toInt(_modelYear)),
      displacementCc: Value(_toInt(_displacement)),
      firstRegistrationDate: Value(_firstRegistration),
      plateRegion: Value(_toText(_plateRegion)),
      plateClass: Value(_toText(_plateClass)),
      plateKana: Value(_toText(_plateKana)),
      plateNumber: Value(_toText(_plateNumber)),
      color: Value(_toText(_color)),
      fuelType: Value(_fuelType),
      tankCapacityL: Value(_toDouble(_tankCapacity)),
      purchaseDate: Value(_purchaseDate),
      purchaseOdometerKm: Value(_toDouble(_purchaseOdometer)),
      purchasePrice: Value(_toInt(_purchasePrice)),
      currentOdometerKm: Value(_toDouble(_currentOdometer) ?? 0),
      isCargo: Value(_isCargo),
      isSevereCondition: Value(_isSevereCondition),
      note: Value(_toText(_note)),
    );

    final repo = ref.read(vehicleRepositoryProvider);
    try {
      if (widget.isNew) {
        final id = await repo.create(companion);
        await _applyScannedExpiry(id);
        await ref.read(settingsProvider.notifier).selectVehicle(id);
        await ref.read(settingsProvider.notifier).completeOnboarding();
      } else {
        await repo.update(widget.vehicleId!, companion);
        await repo.refreshShakenRecurrence(widget.vehicleId!);
        await _applyScannedExpiry(widget.vehicleId!);
      }
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 車検証から読み取った満了日を、車検の期限に反映する。
  ///
  /// 初度登録年月からの見積もりより、車検証の実値のほうが当然正しい。
  Future<void> _applyScannedExpiry(String vehicleId) async {
    final expiry = _scannedExpiry;
    if (expiry == null) return;

    final repo = ref.read(legalEventRepositoryProvider);
    final events = await repo.getByVehicle(vehicleId, onlyEnabled: false);
    final shaken = events
        .where((v) => v.event.type == LegalEventType.shaken)
        .firstOrNull;
    if (shaken == null) return;

    await repo.update(
      shaken.event.id,
      LegalEventsCompanion(dueDate: Value(expiry)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmDiscard(context) && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isNew ? '車両を登録' : '車両を編集'),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('保存'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _basicSection(),
              const SizedBox(height: 16),
              _shakenPreview(),
              const SizedBox(height: 16),
              if (!_showDetails)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showDetails = true),
                  icon: const Icon(Icons.expand_more),
                  label: const Text('詳しい情報を入力する（あとからでも編集できます）'),
                )
              else ...[
                _identitySection(),
                const SizedBox(height: 16),
                _purchaseSection(),
                const SizedBox(height: 16),
                _conditionSection(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _basicSection() => SectionCard(
    title: '基本',
    icon: Icons.directions_car,
    child: Column(
      children: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(
            labelText: '愛称 *',
            hintText: '通勤号、パパの車 など',
          ),
          textInputAction: TextInputAction.next,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '愛称を入力してください' : null,
        ),
        const SizedBox(height: 16),
        _kindSelector(),
        const SizedBox(height: 16),
        _scanTile(),
        const SizedBox(height: 8),
        _catalogPickerTile(),
        const SizedBox(height: 16),
        TextFormField(
          controller: _currentOdometer,
          decoration: const InputDecoration(
            labelText: '現在の走行距離 *',
            suffixText: 'km',
            helperText: '交換時期の予測に使います',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) {
            if (v == null || v.trim().isEmpty) return '走行距離を入力してください';
            return double.tryParse(v.trim()) == null ? '数値を入力してください' : null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<FuelType>(
          initialValue: _fuelType,
          decoration: const InputDecoration(labelText: '燃料'),
          items: [
            for (final type in FuelType.values)
              DropdownMenuItem(value: type, child: Text(type.label)),
          ],
          onChanged: (v) => setState(() {
            _fuelType = v ?? FuelType.regular;
            _dirty = true;
          }),
        ),
        const SizedBox(height: 16),
        _dateField(
          label: '初度登録年月',
          helper: '車検証に記載。車検の満了日を自動で見積もります',
          value: _firstRegistration,
          onChanged: (v) => setState(() {
            _firstRegistration = v;
            _dirty = true;
          }),
        ),
        if (_kind == VehicleKind.motorcycle) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _displacement,
            decoration: const InputDecoration(
              labelText: '排気量',
              suffixText: 'cc',
              helperText: '250cc以下は車検がないため、期限の項目を作りません',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ],
      ],
    ),
  );

  /// 車検証の二次元コードから読み取る入口。
  ///
  /// 手入力させている項目の多くが一度に埋まるので、いちばん上に置く。
  Widget _scanTile() => Card(
    color: context.colors.secondaryContainer,
    child: ListTile(
      leading: Icon(
        Icons.qr_code_scanner,
        color: context.colors.onSecondaryContainer,
      ),
      title: Text(
        '車検証から読み取る',
        style: context.texts.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: context.colors.onSecondaryContainer,
        ),
      ),
      subtitle: Text(
        '二次元コードを読むと、型式・初度登録・ナンバーが自動で入ります',
        style: context.texts.bodySmall?.copyWith(
          color: context.colors.onSecondaryContainer,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: _scanShakensho,
    ),
  );

  Future<void> _scanShakensho() async {
    final result = await showShakenshoScanner(context);
    if (result == null || !mounted) return;

    setState(() {
      _dirty = true;
      // 読み取れた項目だけを入れる。空振りした項目で既存の入力を消さない。
      if (result.modelCode != null) _modelCode.text = result.modelCode!;
      if (result.plateRegion != null) _plateRegion.text = result.plateRegion!;
      if (result.plateClass != null) _plateClass.text = result.plateClass!;
      if (result.plateKana != null) _plateKana.text = result.plateKana!;
      if (result.plateNumber != null) _plateNumber.text = result.plateNumber!;
      if (result.firstRegistrationYearMonth != null) {
        _firstRegistration = result.firstRegistrationYearMonth;
        if (_modelYear.text.isEmpty) {
          _modelYear.text = result.firstRegistrationYearMonth!.year.toString();
        }
      }
      final fuel = fuelTypeNameFromCode(result.fuelTypeCode);
      if (fuel != null) {
        _fuelType = FuelType.values.firstWhere(
          (f) => f.name == fuel,
          orElse: () => _fuelType,
        );
      }
      _scannedExpiry = result.inspectionExpiryDate;
      _showDetails = true;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.inspectionExpiryDate == null
              ? '読み取りました。車検の満了日は券面のコードに含まれないため、登録後に「期限」から入力してください'
              : '読み取りました。車検の満了日も取り込みます',
        ),
        duration: const Duration(seconds: 6),
      ),
    );
  }

  /// メーカー・車種の選択入口。
  ///
  /// ここで選んだ内容は下の入力欄に反映されるだけで、あとから自由に直せる。
  /// カタログに無い車もあるので、選択を必須にはしない。
  Widget _catalogPickerTile() {
    final selected = _maker.text.isNotEmpty || _model.text.isNotEmpty;
    final detail = [
      if (_generationCode.text.isNotEmpty) _generationCode.text,
      if (_generationPhase.text.isNotEmpty) _generationPhase.text,
      if (_modelCode.text.isNotEmpty) '型式 ${_modelCode.text}',
    ].join(' / ');

    return Card(
      color: selected
          ? context.colors.primaryContainer
          : context.colors.surfaceContainerHighest,
      child: ListTile(
        leading: Icon(
          selected ? Icons.check_circle_outline : Icons.search,
          color: selected ? context.colors.onPrimaryContainer : null,
        ),
        title: Text(
          selected
              ? [
                  _maker.text,
                  _model.text,
                ].where((s) => s.isNotEmpty).join(' ')
              : 'メーカー・車種を選ぶ',
          style: context.texts.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? context.colors.onPrimaryContainer : null,
          ),
        ),
        subtitle: Text(
          selected
              ? (detail.isEmpty ? 'タップして選び直す' : detail)
              : 'リストから選ぶと、適合するパーツを探しやすくなります',
          style: context.texts.bodySmall?.copyWith(
            color: selected ? context.colors.onPrimaryContainer : null,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _pickFromCatalog,
      ),
    );
  }

  Future<void> _pickFromCatalog() async {
    final selection = await showVehicleCatalogPicker(context, kind: _kind);
    if (selection == null) return;

    setState(() {
      _dirty = true;
      _catalogMakerId = selection.makerId;
      // 選ばれた項目だけを上書きする。
      // 途中で「わからない」を選んだときに、既に入っている値を消さないため。
      if (selection.makerName != null) _maker.text = selection.makerName!;
      if (selection.modelName != null) _model.text = selection.modelName!;
      if (selection.generationCode != null) {
        _generationCode.text = selection.generationCode!;
      }
      if (selection.generationPhase != null) {
        _generationPhase.text = selection.generationPhase!;
      }
      if (selection.modelCode != null) _modelCode.text = selection.modelCode!;
      if (selection.modelYear != null && _modelYear.text.isEmpty) {
        _modelYear.text = selection.modelYear!.toString();
      }
      // 車種まで選べたなら、詳細欄を開いて確認・修正を促す。
      if (selection.modelName != null) _showDetails = true;
    });
  }

  Widget _kindSelector() => Align(
    alignment: Alignment.centerLeft,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final kind in VehicleKind.values)
          ChoiceChip(
            selected: _kind == kind,
            avatar: Icon(vehicleIcon(kind), size: 18),
            label: Text(kind.label),
            onSelected: (_) => setState(() {
              _kind = kind;
              _dirty = true;
            }),
          ),
      ],
    ),
  );

  /// 入力した初度登録年月から、車検満了日の見積もりをその場で見せる。
  ///
  /// 「アプリが勝手に決めた値」ではなく「これで合っていますか？」と
  /// 確認してもらうために、保存前に見せる。
  Widget _shakenPreview() {
    final due = ShakenCalculator.nextDueDate(
      kind: _kind,
      firstRegistrationDate: _firstRegistration,
      today: DateTime.now(),
      displacementCc: _toInt(_displacement),
      isCargo: _isCargo,
    );

    if (_firstRegistration == null) return const SizedBox.shrink();

    final rule = ShakenCalculator.ruleFor(
      kind: _kind,
      displacementCc: _toInt(_displacement),
      isCargo: _isCargo,
    );

    return Card(
      color: context.colors.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              rule == null ? Icons.info_outline : Icons.event_available,
              size: 20,
              color: context.colors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rule == null
                        ? 'この車両には車検の項目を作りません'
                        : '次回の車検満了日（見込み）：${Fmt.date(due)}',
                    style: context.texts.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rule == null
                        ? '車検が必要な場合は、登録後に「期限」から手動で追加できます。'
                        : '一般的な周期からの見積もりです。登録後、車検証を見て正しい満了日に修正してください。',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _identitySection() => SectionCard(
    title: '車両情報',
    icon: Icons.badge_outlined,
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _maker,
                decoration: const InputDecoration(labelText: 'メーカー'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _model,
                decoration: const InputDecoration(labelText: '車種'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _generationCode,
                decoration: const InputDecoration(
                  labelText: '世代',
                  hintText: 'DE系(3代目)',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _generationPhase,
                decoration: const InputDecoration(
                  labelText: '前期・後期',
                  hintText: '前期',
                  helperText: '部品はここで変わることがあります',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _modelCode,
                decoration: const InputDecoration(
                  labelText: '型式',
                  hintText: 'DE3FS',
                  helperText: '車検証の「型式」欄',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _modelYear,
                decoration: const InputDecoration(
                  labelText: '年式',
                  suffixText: '年',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _grade,
                decoration: const InputDecoration(labelText: 'グレード'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _color,
                decoration: const InputDecoration(labelText: '色'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('ナンバー', style: context.texts.labelMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _plateRegion,
                decoration: const InputDecoration(labelText: '地域'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _plateClass,
                decoration: const InputDecoration(labelText: '分類'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _plateKana,
                decoration: const InputDecoration(labelText: 'かな'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _plateNumber,
                decoration: const InputDecoration(labelText: '番号'),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _purchaseSection() => SectionCard(
    title: '購入時の情報',
    icon: Icons.receipt_long_outlined,
    child: Column(
      children: [
        _dateField(
          label: '購入日',
          helper: '走行ペースの推定に使います',
          value: _purchaseDate,
          onChanged: (v) => setState(() {
            _purchaseDate = v;
            _dirty = true;
          }),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _purchaseOdometer,
                decoration: const InputDecoration(
                  labelText: '購入時の走行距離',
                  suffixText: 'km',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _purchasePrice,
                decoration: const InputDecoration(
                  labelText: '購入価格',
                  prefixText: '¥',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _tankCapacity,
          decoration: InputDecoration(
            labelText: 'タンク容量',
            suffixText: _fuelType.unit,
            helperText: '給油量の入力ミスを検出するのに使います',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    ),
  );

  Widget _conditionSection() => SectionCard(
    title: '使い方',
    icon: Icons.tune,
    child: Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _isSevereCondition,
          onChanged: (v) => setState(() {
            _isSevereCondition = v;
            _dirty = true;
          }),
          title: const Text('シビアコンディションで使っている'),
          subtitle: const Text(
            '短距離の繰り返し、悪路、山道、渋滞が多い場合。'
            '消耗品の交換間隔を通常の半分で作成します（登録時のみ反映）',
          ),
          isThreeLine: true,
        ),
        if (_kind == VehicleKind.car || _kind == VehicleKind.kei)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _isCargo,
            onChanged: (v) => setState(() {
              _isCargo = v;
              _dirty = true;
            }),
            title: const Text('貨物登録（4ナンバーなど）'),
            subtitle: const Text('乗用車と車検の周期が異なります'),
          ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _note,
          decoration: const InputDecoration(labelText: 'メモ'),
          maxLines: 3,
        ),
      ],
    ),
  );

  Widget _dateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onChanged,
    String? helper,
  }) => InkWell(
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: value ?? DateTime.now(),
        firstDate: DateTime(1950),
        lastDate: DateTime.now().add(const Duration(days: 365)),
        initialDatePickerMode: DatePickerMode.year,
      );
      if (picked != null) onChanged(picked);
    },
    child: InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        suffixIcon: value == null
            ? const Icon(Icons.calendar_today, size: 18)
            : IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () => onChanged(null),
              ),
      ),
      child: Text(value == null ? '未設定' : Fmt.date(value)),
    ),
  );
}
