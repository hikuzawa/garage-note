import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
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

/// メーカー → 車種 → 世代 → 前期/後期 → 型式 の順に絞り込む。
///
/// **どの段階でも中断できる。** 型式まで分からない人がほとんどなので、
/// 「わからない」で抜けてもそこまでの選択は保存される。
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

  /// 1つ前の段階へ。先頭なら画面を閉じる。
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

  /// 現時点の選択内容で確定して閉じる。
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
        // 年式は「その区分の開始年」を初期値にしておく。
        // 正確な年式はフォームで直せる。
        modelYear: _phase?.from ?? _generation?.from,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == _Step.maker,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(_title),
        leading: IconButton(
          icon: Icon(_step == _Step.maker ? Icons.close : Icons.arrow_back),
          onPressed: _back,
        ),
        actions: [
          // 一覧の末尾までスクロールしないと手入力に抜けられない、
          // という状態にしないための出口。どの段階からでも押せる。
          TextButton(
            onPressed: () => _finish(),
            child: const Text('手入力する'),
          ),
          const SizedBox(width: 8),
        ],
        bottom: _breadcrumb,
      ),
      body: AsyncBuilder(
        value: ref.watch(vehicleCatalogProvider),
        builder: (catalog) => switch (_step) {
          _Step.maker => _makerList(catalog),
          _Step.model => _modelList(),
          _Step.generation => _generationList(),
          _Step.phase => _phaseList(),
          _Step.modelCode => _modelCodeList(),
        },
      ),
    ),
  );

  String get _title => switch (_step) {
    _Step.maker => 'メーカーを選ぶ',
    _Step.model => '車種を選ぶ',
    _Step.generation => '年式・世代を選ぶ',
    _Step.phase => '前期・後期を選ぶ',
    _Step.modelCode => '型式を選ぶ',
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

  /// 「リストにない」で手入力に逃がす。カタログに縛らないための出口。
  Widget _manualEntryTile({required String label, required VoidCallback onTap}) =>
      Card(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(label),
          subtitle: const Text('あとから手入力で登録できます'),
          onTap: onTap,
        ),
      );

  // --- メーカー -------------------------------------------------------------

  Widget _makerList(VehicleCatalog catalog) {
    final query = _search.text.trim();
    final makers = catalog.makersFor(widget.kind);
    final filtered = query.isEmpty
        ? makers
        : makers
              .where((m) => m.name.contains(query) || m.kana.contains(query))
              .toList();

    // メーカー名で見つからないときは、車種名でも横断検索する。
    // 「デミオ」しか覚えていない人がメーカーで詰まらないように。
    final modelHits = query.isEmpty
        ? const <CatalogSearchHit>[]
        : catalog.searchModels(query, widget.kind);

    return ListView(
      children: [
        _searchField('メーカー名・車種名で検索'),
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
              '車種名で一致',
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
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: EmptyState(
              icon: Icons.search_off,
              title: '見つかりませんでした',
              message: 'メーカー名を手入力で登録することもできます。',
            ),
          ),
        _manualEntryTile(
          label: 'リストにないメーカー',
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
      // 世代の登録がない車種は、ここで確定させる。
      _step = model.hasGenerations ? _Step.generation : _Step.model;
    });
    if (!model.hasGenerations) _finish();
  }

  // --- 車種 -----------------------------------------------------------------

  Widget _modelList() {
    final maker = _maker!;
    final query = _search.text.trim();
    final models = maker.modelsFor(widget.kind);
    final filtered = query.isEmpty
        ? models
        : models.where((m) => m.name.contains(query)).toList();

    return ListView(
      children: [
        _searchField('${maker.name} の車種を検索'),
        for (final model in filtered)
          ListTile(
            title: Text(model.name),
            subtitle: model.hasGenerations
                ? Text(
                    '${model.generations.length}世代',
                    style: context.texts.bodySmall,
                  )
                : null,
            trailing: Icon(
              model.hasGenerations ? Icons.chevron_right : Icons.check,
            ),
            onTap: () => _selectModel(maker, model),
          ),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: EmptyState(
              icon: Icons.search_off,
              title: '見つかりませんでした',
            ),
          ),
        _manualEntryTile(
          label: 'リストにない車種',
          onTap: () => Navigator.pop(
            context,
            VehicleCatalogSelection(makerId: maker.id, makerName: maker.name),
          ),
        ),
      ],
    );
  }

  // --- 世代 -----------------------------------------------------------------

  Widget _generationList() {
    final model = _model!;

    return ListView(
      children: [
        _hint('新しい順に並んでいます。年式から選んでください。'),
        for (final generation in model.generations)
          ListTile(
            title: Text(generation.code),
            subtitle: Text(generation.yearRange),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _generation = generation;
                _step = generation.phases.isEmpty ? _Step.generation : _Step.phase;
              });
              if (generation.phases.isEmpty) _finish();
            },
          ),
        _manualEntryTile(
          label: 'わからない / 該当しない',
          onTap: _finish,
        ),
      ],
    );
  }

  // --- 前期・後期 -----------------------------------------------------------

  Widget _phaseList() {
    final generation = _generation!;

    return ListView(
      children: [
        _hint('前期と後期では部品が違うことがあります。年式で選んでください。'),
        for (final phase in generation.phases)
          ListTile(
            title: Text(phase.label),
            subtitle: Text(
              phase.modelCodes.isEmpty
                  ? phase.yearRange
                  : '${phase.yearRange}\n型式: ${phase.modelCodes.join(" / ")}',
            ),
            isThreeLine: phase.modelCodes.isNotEmpty,
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              setState(() {
                _phase = phase;
                _step = _Step.modelCode;
              });
              // 型式が1つしかないなら選ばせる意味がないので確定する。
              if (phase.modelCodes.length <= 1) {
                _finish(
                  modelCode: phase.modelCodes.isEmpty
                      ? null
                      : phase.modelCodes.single,
                );
              }
            },
          ),
        _manualEntryTile(label: 'わからない / 該当しない', onTap: _finish),
      ],
    );
  }

  // --- 型式 -----------------------------------------------------------------

  Widget _modelCodeList() {
    final phase = _phase!;

    return ListView(
      children: [
        _hint(
          '車検証の「型式」欄で確認できます。\n'
          '車検証には「DBA-」などの識別記号が前に付きますが、'
          '後ろの部分が一致していれば同じ型式です。',
        ),
        for (final code in phase.modelCodes)
          ListTile(
            title: Text(code, style: context.texts.titleMedium),
            trailing: const Icon(Icons.check),
            onTap: () => _finish(modelCode: code),
          ),
        _manualEntryTile(label: 'わからない / あとで入力する', onTap: _finish),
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
