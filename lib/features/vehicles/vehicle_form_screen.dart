import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../../domain/services/shaken_calculator.dart';
import '../../services/vehicle_icon_service.dart';
import '../../services/vehicle_photo_service.dart';
import '../shared/widgets.dart';
import 'vehicle_catalog_picker.dart';
import 'vehicle_icon_studio_screen.dart';

/// 車両の登録・編集。
///
/// 入力項目が多いので、必須の「基本」だけ先に見せ、
/// 残りは折りたたんでおく。最初の1台を登録するハードルを下げるため。
class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.vehicleId, this.initialKarteSlug});

  /// null なら新規登録。
  final String? vehicleId;

  /// 姉妹Web「クルマ点検カルテ」から `garagenote://import?slug=...` で渡された型式スラッグ。
  final String? initialKarteSlug;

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

  String? _photoPath;
  VehicleIconShape? _pendingIconShape;
  final _photoService = const VehiclePhotoService();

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
      if (widget.initialKarteSlug != null &&
          widget.initialKarteSlug!.isNotEmpty) {
        unawaited(_prefillFromKarte(widget.initialKarteSlug!));
      }
    } else {
      _load();
    }
    for (final c in _allControllers) {
      c.addListener(_markDirty);
    }
  }

  Future<void> _prefillFromKarte(String slug) async {
    try {
      final catalog = await ref.read(kurumaKarteCatalogProvider.future);
      final entry = catalog.bySlug(slug);
      if (!mounted || entry == null) return;
      setState(() {
        _name.text = '${entry.modelName} ${entry.modelCode}';
        _maker.text = entry.maker;
        _model.text = entry.modelName;
        _modelCode.text = entry.modelCode;
        _grade.text = entry.specGrade;
        _displacement.text = entry.displacementCc.toString();
        _kind = entry.bodyType == 'kei' ? VehicleKind.kei : VehicleKind.car;
        _fuelType = switch (entry.fuelType) {
          'premium' => FuelType.premium,
          'diesel' => FuelType.diesel,
          _ => FuelType.regular,
        };
        _showDetails = true;
        _dirty = false;
      });
    } catch (_) {
      // カタログ読み込み失敗時は通常の空フォームとして続行する。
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
      _photoPath = vehicle.photoPath;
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
      photoPath: Value(_photoPath),
      note: Value(_toText(_note)),
    );

    final repo = ref.read(vehicleRepositoryProvider);
    try {
      if (widget.isNew) {
        final id = await repo.create(companion);
        if (_pendingIconShape != null) {
          await ref
              .read(settingsRepositoryProvider)
              .setVehicleIconShape(id, _pendingIconShape!.name);
        }
        await ref.read(settingsProvider.notifier).selectVehicle(id);
        await ref.read(settingsProvider.notifier).completeOnboarding();
      } else {
        await repo.update(widget.vehicleId!, companion);
        if (_pendingIconShape != null) {
          await ref
              .read(settingsRepositoryProvider)
              .setVehicleIconShape(widget.vehicleId!, _pendingIconShape!.name);
        }
        await repo.refreshShakenRecurrence(widget.vehicleId!);
      }
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final l10n = context.l10n;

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
          title: Text(
            widget.isNew
                ? l10n.t('車両を登録', 'Add Vehicle')
                : l10n.t('車両を編集', 'Edit Vehicle'),
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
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
                  label: Text(
                    l10n.t(
                      '詳しい情報を入力する（あとからでも編集できます）',
                      'Add more details (optional, editable anytime)',
                    ),
                  ),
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

  Widget _basicSection() {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('基本', 'Basic Info'),
      icon: Icons.directions_car,
      child: Column(
        children: [
          Center(child: _photoPicker()),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            decoration: InputDecoration(
              labelText: l10n.t('愛称 *', 'Nickname *'),
              hintText: l10n.t('通勤号、パパの車 など', 'e.g. Daily Driver, Family SUV'),
            ),
            textInputAction: TextInputAction.next,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? l10n.t('愛称を入力してください', 'Please enter a vehicle name')
                : null,
          ),
          const SizedBox(height: 16),
          _kindSelector(),
          const SizedBox(height: 16),
          _catalogPickerTile(),
          const SizedBox(height: 16),
          TextFormField(
            controller: _currentOdometer,
            decoration: InputDecoration(
              labelText: l10n.t('現在の走行距離 *', 'Current Odometer *'),
              suffixText: 'km',
              helperText: l10n.t(
                '交換時期の予測に使います',
                'Used to forecast upcoming maintenance',
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return l10n.t('走行距離を入力してください', 'Please enter odometer reading');
              }
              return double.tryParse(v.trim()) == null
                  ? l10n.t('数値を入力してください', 'Please enter a valid number')
                  : null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<FuelType>(
            initialValue: _fuelType,
            decoration: InputDecoration(
              labelText: l10n.t('燃料', 'Fuel Type'),
            ),
            items: [
              for (final type in FuelType.values)
                DropdownMenuItem(
                  value: type,
                  child: Text(l10n.fuelTypeLabel(type)),
                ),
            ],
            onChanged: (v) => setState(() {
              _fuelType = v ?? FuelType.regular;
              _dirty = true;
            }),
          ),
          const SizedBox(height: 16),
          _dateField(
            label: l10n.t('初度登録年月', 'First Registration'),
            helper: l10n.t(
              '車検証に記載。車検の満了日を自動で見積もります',
              'Used to estimate inspection renewal cycles',
            ),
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
              decoration: InputDecoration(
                labelText: l10n.t('排気量', 'Displacement'),
                suffixText: 'cc',
                helperText: l10n.t(
                  '250cc以下は車検がないため、期限の項目を作りません',
                  'Motorcycles 250cc or under skip periodic inspection items',
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        ],
      ),
    );
  }

  Widget _catalogPickerTile() {
    final l10n = context.l10n;
    final selected = _maker.text.isNotEmpty || _model.text.isNotEmpty;
    final detail = [
      if (_generationCode.text.isNotEmpty) _generationCode.text,
      if (_generationPhase.text.isNotEmpty) _generationPhase.text,
      if (_modelCode.text.isNotEmpty)
        l10n.t('型式 ${_modelCode.text}', 'Code ${_modelCode.text}'),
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
              : l10n.t('メーカー・車種を選ぶ', 'Select Make & Model'),
          style: context.texts.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? context.colors.onPrimaryContainer : null,
          ),
        ),
        subtitle: Text(
          selected
              ? (detail.isEmpty
                    ? l10n.t('タップして選び直す', 'Tap to change')
                    : detail)
              : l10n.t(
                  'リストから選ぶと、適合するパーツを探しやすくなります',
                  'Choose from catalog for easier part lookup',
                ),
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

  /// 車両の写真。タップで選択・変更・削除を行う。
  Widget _photoPicker() => Stack(
    clipBehavior: Clip.none,
    children: [
      InkWell(
        borderRadius: BorderRadius.circular(48),
        onTap: _choosePhoto,
        child: VehiclePhoto(photoPath: _photoPath, kind: _kind, size: 96),
      ),
      Positioned(
        right: -4,
        bottom: -4,
        child: Material(
          color: context.colors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _choosePhoto,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.camera_alt,
                size: 18,
                color: context.colors.onPrimary,
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Future<void> _choosePhoto() async {
    final l10n = context.l10n;
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(l10n.t('アイコンスタジオで作成', 'Create in Icon Studio')),
              subtitle: Text(
                l10n.t(
                  '背景切り抜き・カラー背景で仕上げる',
                  'Cut out subject & customize backdrop',
                ),
              ),
              onTap: () => Navigator.pop(context, _PhotoAction.studio),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.t('写真を撮る', 'Take Photo')),
              onTap: () => Navigator.pop(context, _PhotoAction.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.t('ギャラリーから選ぶ', 'Choose from Library')),
              onTap: () => Navigator.pop(context, _PhotoAction.gallery),
            ),
            if (_photoPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.t('写真を削除', 'Remove Photo')),
                onTap: () => Navigator.pop(context, _PhotoAction.remove),
              ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    if (action == _PhotoAction.remove) {
      _replacePhoto(null);
      return;
    }

    if (action == _PhotoAction.studio) {
      final result = await Navigator.of(context).push<VehicleIconResult>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => VehicleIconStudioScreen(
            initialPhotoPath: _photoPath,
            vehicleKind: _kind,
            vehicleName: _name.text.trim().isEmpty
                ? l10n.t('愛車', 'My Vehicle')
                : _name.text.trim(),
            odometerKm: _toDouble(_currentOdometer) ?? 0,
          ),
        ),
      );
      if (result != null && mounted) {
        _pendingIconShape = result.shape;
        _replacePhoto(result.photoPath);
      }
      return;
    }

    try {
      final path = await _photoService.pickAndSave(
        action == _PhotoAction.camera
            ? ImageSource.camera
            : ImageSource.gallery,
      );
      if (path != null) _replacePhoto(path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.t('写真を取得できませんでした', 'Could not load photo')),
        ),
      );
    }
  }

  void _replacePhoto(String? newPath) {
    final old = _photoPath;
    setState(() {
      _photoPath = newPath;
      _dirty = true;
    });
    if (old != null && old != newPath) {
      unawaited(_photoService.deleteIfLocalFile(old));
    }
  }

  Widget _kindSelector() {
    final l10n = context.l10n;
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final kind in VehicleKind.values)
            ChoiceChip(
              selected: _kind == kind,
              avatar: Icon(vehicleIcon(kind), size: 18),
              label: Text(l10n.vehicleKindLabel(kind)),
              onSelected: (_) => setState(() {
                _kind = kind;
                _dirty = true;
              }),
            ),
        ],
      ),
    );
  }

  Widget _shakenPreview() {
    final l10n = context.l10n;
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
                        ? l10n.t(
                            'この車両には車検の項目を作りません',
                            'No periodic inspection item will be created',
                          )
                        : l10n.t(
                            '次回の車検満了日（見込み）：${Fmt.date(due)}',
                            'Estimated Next Inspection: ${Fmt.date(due, isEn: true)}',
                          ),
                    style: context.texts.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rule == null
                        ? l10n.t(
                            '車検が必要な場合は、登録後に「期限」から手動で追加できます。',
                            'You can add an inspection deadline manually later from Deadlines.',
                          )
                        : l10n.t(
                            '一般的な周期からの見積もりです。登録後、車検証を見て正しい満了日に修正してください。',
                            'Estimated from standard cycles. Adjust to match your official documents after saving.',
                          ),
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

  Widget _identitySection() {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('車両情報', 'Vehicle Info'),
      icon: Icons.badge_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _maker,
                  decoration: InputDecoration(
                    labelText: l10n.t('メーカー', 'Make'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _model,
                  decoration: InputDecoration(
                    labelText: l10n.t('車種', 'Model'),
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
                  controller: _generationCode,
                  decoration: InputDecoration(
                    labelText: l10n.t('世代', 'Generation'),
                    hintText: l10n.t('DE系(3代目)', 'e.g. Gen 3'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _generationPhase,
                  decoration: InputDecoration(
                    labelText: l10n.t('前期・後期', 'Phase / Facelift'),
                    hintText: l10n.t('前期', 'e.g. Pre-facelift'),
                    helperText: l10n.t(
                      '部品はここで変わることがあります',
                      'Parts often vary by facelift',
                    ),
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
                  decoration: InputDecoration(
                    labelText: l10n.t('型式', 'Model Code'),
                    hintText: 'DE3FS',
                    helperText: l10n.t('車検証の「型式」欄', 'Chassis / model code'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _modelYear,
                  decoration: InputDecoration(
                    labelText: l10n.t('年式', 'Model Year'),
                    suffixText: l10n.t('年', ''),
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
                  decoration: InputDecoration(
                    labelText: l10n.t('グレード', 'Trim / Grade'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _color,
                  decoration: InputDecoration(
                    labelText: l10n.t('色', 'Color'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.t('ナンバー', 'License Plate'),
            style: context.texts.labelMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _plateRegion,
                  decoration: InputDecoration(
                    labelText: l10n.t('地域', 'Region'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _plateClass,
                  decoration: InputDecoration(
                    labelText: l10n.t('分類', 'Class'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: _plateKana,
                  decoration: InputDecoration(
                    labelText: l10n.t('かな', 'Code'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: _plateNumber,
                  decoration: InputDecoration(
                    labelText: l10n.t('番号', 'Number'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _purchaseSection() {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('購入時の情報', 'Purchase Info'),
      icon: Icons.receipt_long_outlined,
      child: Column(
        children: [
          _dateField(
            label: l10n.t('購入日', 'Purchase Date'),
            helper: l10n.t('走行ペースの推定に使います', 'Used to estimate driving pace'),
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
                  decoration: InputDecoration(
                    labelText: l10n.t('購入時の走行距離', 'Odometer at Purchase'),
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
                  decoration: InputDecoration(
                    labelText: l10n.t('購入価格', 'Purchase Price'),
                    prefixText: l10n.currencySymbol,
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
              labelText: l10n.t('タンク容量', 'Tank Capacity'),
              suffixText: _fuelType.unit,
              helperText: l10n.t(
                '給油量の入力ミスを検出するのに使います',
                'Helps detect fuel volume typos',
              ),
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
    );
  }

  Widget _conditionSection() {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.t('使い方', 'Driving Conditions'),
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
            title: Text(l10n.t('シビアコンディションで使っている', 'Severe Driving Conditions')),
            subtitle: Text(
              l10n.t(
                '短距離の繰り返し、悪路、山道、渋滞が多い場合。'
                '消耗品の交換間隔を通常の半分で作成します（登録時のみ反映）',
                'Frequent short trips, rough roads, hills, or heavy traffic. '
                'Halves default maintenance intervals (applied when creating vehicle).',
              ),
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
              title: Text(l10n.t('貨物登録（4ナンバーなど）', 'Commercial / Cargo Registration')),
              subtitle: Text(
                l10n.t(
                  '乗用車と車検の周期が異なります',
                  'Uses commercial inspection schedule',
                ),
              ),
            ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _note,
            decoration: InputDecoration(labelText: l10n.notes),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime?> onChanged,
    String? helper,
  }) {
    final l10n = context.l10n;
    return InkWell(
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
        child: Text(
          value == null ? l10n.notSet : Fmt.date(value, isEn: l10n.isEnglish),
        ),
      ),
    );
  }
}

enum _PhotoAction { studio, camera, gallery, remove }
