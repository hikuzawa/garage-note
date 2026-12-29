import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/app_l10n.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/vehicle_catalog.dart';
import '../shared/widgets.dart';

/// 車種の選択画面を開き、選ばれた内容を返す。キャンセルなら null。
Future<VehicleCatalogSelection?> showVehicleCatalogPicker(
  BuildContext context, {
  required VehicleKind kind,
}) => Navigator.of(context).push<VehicleCatalogSelection>(
  MaterialPageRoute(
    builder: (context) => _VehicleCatalogPicker(kind: kind),
    fullscreenDialog: true,
  ),
);

enum _Step { maker, model, generation, phase, modelCode }

class _VehicleCatalogPicker extends ConsumerStatefulWidget {
  const _VehicleCatalogPicker({required this.kind});

  final VehicleKind kind;

  @override
  ConsumerState<_VehicleCatalogPicker> createState() =>
      _VehicleCatalogPickerState();
}

class _VehicleCatalogPickerState extends ConsumerState<_VehicleCatalogPicker> {
  final _search = TextEditingController();

  _Step _step = _Step.maker;
  CatalogMaker? _maker;
  CatalogModel? _model;
  CatalogGeneration? _generation;
  CatalogPhase? _phase;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _back() {
    switch (_step) {
      case _Step.maker:
        Navigator.pop(context);
      case _Step.model:
        setState(() {
          _maker = null;
          _step = _Step.maker;
          _search.clear();
        });
      case _Step.generation:
        setState(() {
          _model = null;
          _step = _Step.model;
          _search.clear();
        });
      case _Step.phase:
        setState(() {
          _generation = null;
          _step = _Step.generation;
        });
      case _Step.modelCode:
        setState(() {
          _phase = null;
          _step = _Step.phase;
        });
    }
  }

  void _finish({String? modelCode}) {
    Navigator.pop(
      context,
      VehicleCatalogSelection(
        makerId: _maker?.id,
        makerName: _maker?.name,
        modelName: _model?.name,
        generationCode: _generation?.code,
        generationPhase: _phase?.label,
        modelCode: modelCode,
        modelYear: _phase?.from ?? _generation?.from,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _step == _Step.maker,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title(l10n)),
          leading: IconButton(
            icon: Icon(_step == _Step.maker ? Icons.close : Icons.arrow_back),
            onPressed: _back,
          ),
          actions: [
            TextButton(
              onPressed: () => _finish(),
              child: Text(l10n.t('手入力する', 'Enter Manually')),
            ),
            const SizedBox(width: 8),
          ],
          bottom: _breadcrumb,
        ),
        body: AsyncBuilder(
          value: ref.watch(vehicleCatalogProvider),
          builder: (catalog) => switch (_step) {
            _Step.maker => _makerList(catalog, l10n),
            _Step.model => _modelList(l10n),
            _Step.generation => _generationList(l10n),
            _Step.phase => _phaseList(l10n),
            _Step.modelCode => _modelCodeList(l10n),
          },
        ),
      ),
    );
  }

  String _title(AppL10n l10n) => switch (_step) {
    _Step.maker => l10n.t('メーカーを選ぶ', 'Select Make'),
    _Step.model => l10n.t('車種を選ぶ', 'Select Model'),
    _Step.generation => l10n.t('年式・世代を選ぶ', 'Select Generation'),
    _Step.phase => l10n.t('前期・後期を選ぶ', 'Select Phase'),
    _Step.modelCode => l10n.t('型式を選ぶ', 'Select Model Code'),
  };

  PreferredSizeWidget? get _breadcrumb {
    final parts = [
      _maker?.name,
      _model?.name,
      _generation?.code,
      _phase?.label,
    ].whereType<String>().toList();
    if (parts.isEmpty) return null;

    return PreferredSize(
      preferredSize: const Size.fromHeight(28),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            parts.join(' › '),
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(String hint) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: TextField(
      controller: _search,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
        isDense: true,
        suffixIcon: _search.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(_search.clear),
              ),
      ),
    ),
  );

  Widget _manualEntryTile({
    required String label,
    required AppL10n l10n,
    required VoidCallback onTap,
  }) => Card(
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    child: ListTile(
      leading: const Icon(Icons.edit_outlined),
      title: Text(label),
      subtitle: Text(
        l10n.t('あとから手入力で登録できます', 'You can enter details manually instead'),
      ),
      onTap: onTap,
    ),
  );

  Widget _makerList(VehicleCatalog catalog, AppL10n l10n) {
    final query = _search.text.trim();
    final makers = catalog.makersFor(widget.kind);
    final filtered = query.isEmpty
        ? makers
        : makers
              .where(
                (m) =>
                    m.name.toLowerCase().contains(query.toLowerCase()) ||
                    m.kana.contains(query) ||
                    m.id.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();

    final modelHits = query.isEmpty
        ? const <CatalogSearchHit>[]
        : catalog.searchModels(query, widget.kind);

    return ListView(
      children: [
        _searchField(
          l10n.t('メーカー名・車種名で検索', 'Search make or model'),
        ),
        for (final maker in filtered)
          ListTile(
            title: Text(maker.name),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _maker = maker;
                _step = _Step.model;
                _search.clear();
              });
            },
          ),
        if (modelHits.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.t('車種名で一致', 'Matching Models'),
              style: context.texts.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          for (final hit in modelHits.take(20))
            ListTile(
              title: Text(hit.model.name),
              subtitle: Text(hit.maker.name),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _selectModel(hit.maker, hit.model),
            ),
        ],
        if (filtered.isEmpty && modelHits.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: EmptyState(
              icon: Icons.search_off,
              title: l10n.t('見つかりませんでした', 'No matches found'),
              message: l10n.t(
                'メーカー名を手入力で登録することもできます。',
                'You can enter your make and model manually.',
              ),
            ),
          ),
        _manualEntryTile(
          label: l10n.t('リストにないメーカー', 'Make not listed'),
          l10n: l10n,
          onTap: () => Navigator.pop(context, const VehicleCatalogSelection()),
        ),
      ],
    );
  }

  void _selectModel(CatalogMaker maker, CatalogModel model) {
    setState(() {
      _maker = maker;
      _model = model;
      _search.clear();
      _step = model.hasGenerations ? _Step.generation : _Step.model;
    });
    if (!model.hasGenerations) _finish();
  }

  Widget _modelList(AppL10n l10n) {
    final maker = _maker!;
    final query = _search.text.trim();
    final models = maker.modelsFor(widget.kind);
    final filtered = query.isEmpty
        ? models
        : models
              .where(
                (m) => m.name.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();

    return ListView(
      children: [
        _searchField(
          l10n.t('${maker.name} の車種を検索', 'Search ${maker.name} models'),
        ),
        for (final model in filtered)
          ListTile(
            title: Text(model.name),
            subtitle: model.hasGenerations
                ? Text(
                    l10n.t(
                      '${model.generations.length}世代',
                      '${model.generations.length} generations',
                    ),
                    style: context.texts.bodySmall,
                  )
                : null,
            trailing: Icon(
              model.hasGenerations ? Icons.chevron_right : Icons.check,
            ),
            onTap: () => _selectModel(maker, model),
          ),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: EmptyState(
              icon: Icons.search_off,
              title: l10n.t('見つかりませんでした', 'No matches found'),
            ),
          ),
        _manualEntryTile(
          label: l10n.t('リストにない車種', 'Model not listed'),
          l10n: l10n,
          onTap: () => Navigator.pop(
            context,
            VehicleCatalogSelection(makerId: maker.id, makerName: maker.name),
          ),
        ),
      ],
    );
  }

  Widget _generationList(AppL10n l10n) {
    final model = _model!;

    return ListView(
      children: [
        _hint(
          l10n.t(
            '新しい順に並んでいます。年式から選んでください。',
            'Listed newest first. Choose by model year.',
          ),
        ),
        for (final generation in model.generations)
          ListTile(
            title: Text(generation.code),
            subtitle: Text(generation.yearRange),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _generation = generation;
                _step =
                    generation.phases.isEmpty ? _Step.generation : _Step.phase;
              });
              if (generation.phases.isEmpty) _finish();
            },
          ),
        _manualEntryTile(
          label: l10n.t('わからない / 該当しない', 'Not sure / Skip'),
          l10n: l10n,
          onTap: _finish,
        ),
      ],
    );
  }

  Widget _phaseList(AppL10n l10n) {
    final generation = _generation!;

    return ListView(
      children: [
        _hint(
          l10n.t(
            '前期と後期では部品が違うことがあります。年式で選んでください。',
            'Parts can differ before and after a facelift. Choose by year.',
          ),
        ),
        for (final phase in generation.phases)
          ListTile(
            title: Text(phase.label),
            subtitle: Text(
              phase.modelCodes.isEmpty
                  ? phase.yearRange
                  : '${phase.yearRange}\n${l10n.t('型式', 'Codes')}: ${phase.modelCodes.join(" / ")}',
            ),
            isThreeLine: phase.modelCodes.isNotEmpty,
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _phase = phase;
                _step = _Step.modelCode;
              });
              if (phase.modelCodes.length <= 1) {
                _finish(
                  modelCode: phase.modelCodes.isEmpty
                      ? null
                      : phase.modelCodes.single,
                );
              }
            },
          ),
        _manualEntryTile(
          label: l10n.t('わからない / 該当しない', 'Not sure / Skip'),
          l10n: l10n,
          onTap: _finish,
        ),
      ],
    );
  }

  Widget _modelCodeList(AppL10n l10n) {
    final phase = _phase!;

    return ListView(
      children: [
        _hint(
          l10n.t(
            '車検証の「型式」欄で確認できます。\n'
            '車検証には「DBA-」などの識別記号が前に付きますが、'
            '後ろの部分が一致していれば同じ型式です。',
            'Match the chassis/model code suffix on your vehicle registration.',
          ),
        ),
        for (final code in phase.modelCodes)
          ListTile(
            title: Text(code, style: context.texts.titleMedium),
            trailing: const Icon(Icons.check),
            onTap: () => _finish(modelCode: code),
          ),
        _manualEntryTile(
          label: l10n.t('わからない / あとで入力する', 'Not sure / Enter later'),
          l10n: l10n,
          onTap: _finish,
        ),
      ],
    );
  }

  Widget _hint(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 18, color: context.colors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: context.texts.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}
