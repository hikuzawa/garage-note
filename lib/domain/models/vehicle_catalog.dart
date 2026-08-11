import 'dart:convert';

import 'enums.dart';

/// 同梱の車種カタログ。
///
/// サーバーは持たず、アプリに JSON を同梱する。新型車が出たら
/// `assets/catalog/vehicle_catalog.json` を更新してアプリを配信する。
///
/// **カタログは入力の補助でしかない。** 載っていない車も必ず手入力で
/// 登録できるようにすること。カタログに縛られると使えないアプリになる。
///
/// 詳細は `docs/09-車種カタログ.md`。
class VehicleCatalog {
  const VehicleCatalog({
    required this.version,
    required this.updatedAt,
    required this.makers,
  });

  factory VehicleCatalog.fromJson(Map<String, Object?> json) => VehicleCatalog(
    version: json['version'] as int? ?? 0,
    updatedAt: json['updatedAt'] as String? ?? '',
    makers: (json['makers'] as List? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(CatalogMaker.fromJson)
        .toList(),
  );

  factory VehicleCatalog.parse(String source) =>
      VehicleCatalog.fromJson(jsonDecode(source) as Map<String, Object?>);

  static const empty = VehicleCatalog(version: 0, updatedAt: '', makers: []);

  /// カタログの版。更新したら上げる。
  final int version;

  /// 最終更新日（表示用）。
  final String updatedAt;

  final List<CatalogMaker> makers;

  /// その車両種別を扱うメーカーだけを返す。
  ///
  /// 車を登録するときにヤマハやカワサキが並んでいると邪魔になる。
  List<CatalogMaker> makersFor(VehicleKind kind) =>
      makers.where((m) => m.covers(kind)).toList();

  CatalogMaker? makerById(String? id) {
    if (id == null) return null;
    for (final maker in makers) {
      if (maker.id == id) return maker;
    }
    return null;
  }

  /// メーカー名から探す。手入力された車両をカタログに結びつけ直すのに使う。
  CatalogMaker? makerByName(String? name) {
    if (name == null) return null;
    for (final maker in makers) {
      if (maker.name == name) return maker;
    }
    return null;
  }

  /// 全メーカー横断で車種を検索する。「デミオ」とだけ覚えている人向け。
  List<CatalogSearchHit> searchModels(String query, VehicleKind kind) {
    final normalized = query.trim();
    if (normalized.isEmpty) return const [];

    final hits = <CatalogSearchHit>[];
    for (final maker in makersFor(kind)) {
      for (final model in maker.modelsFor(kind)) {
        if (model.name.contains(normalized) ||
            maker.name.contains(normalized)) {
          hits.add(CatalogSearchHit(maker: maker, model: model));
        }
      }
    }
    return hits;
  }
}

class CatalogSearchHit {
  const CatalogSearchHit({required this.maker, required this.model});

  final CatalogMaker maker;
  final CatalogModel model;
}

class CatalogMaker {
  const CatalogMaker({
    required this.id,
    required this.name,
    required this.kana,
    required this.kinds,
    required this.models,
  });

  factory CatalogMaker.fromJson(Map<String, Object?> json) => CatalogMaker(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    kana: json['kana'] as String? ?? '',
    kinds: (json['kinds'] as List? ?? const [])
        .whereType<String>()
        .map(parseVehicleKind)
        .whereType<VehicleKind>()
        .toSet(),
    models: (json['models'] as List? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(CatalogModel.fromJson)
        .toList(),
  );

  final String id;
  final String name;
  final String kana;
  final Set<VehicleKind> kinds;
  final List<CatalogModel> models;

  /// この種別の車両を扱うメーカーか。
  ///
  /// `other` はどのメーカーでも選べるようにする（分類に迷う乗り物のため）。
  bool covers(VehicleKind kind) =>
      kind == VehicleKind.other || kinds.contains(kind);

  /// その種別で選べる車種。
  ///
  /// 二輪と四輪は明確に分ける。それ以外（普通車・軽・貨物）は絞り込まず、
  /// 一致するものを先に並べるだけにする。ユーザーが軽自動車を「普通車」として
  /// 登録していても目的の車種にたどり着けるようにするため。
  List<CatalogModel> modelsFor(VehicleKind kind) {
    final wantsTwoWheeler = kind == VehicleKind.motorcycle;

    final filtered = models.where((model) {
      final isTwoWheeler = model.kind == VehicleKind.motorcycle;
      if (kind == VehicleKind.other) return true;
      return isTwoWheeler == wantsTwoWheeler;
    }).toList();

    filtered.sort((a, b) {
      final aExact = a.kind == kind ? 0 : 1;
      final bExact = b.kind == kind ? 0 : 1;
      return aExact != bExact ? aExact - bExact : 0;
    });

    return filtered;
  }
}

class CatalogModel {
  const CatalogModel({
    required this.name,
    this.kind,
    this.generations = const [],
  });

  factory CatalogModel.fromJson(Map<String, Object?> json) => CatalogModel(
    name: json['name'] as String? ?? '',
    kind: parseVehicleKind(json['kind'] as String?),
    generations: (json['generations'] as List? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(CatalogGeneration.fromJson)
        .toList(),
  );

  final String name;

  /// この車種の種別。null なら種別を問わない。
  final VehicleKind? kind;

  /// 世代（型式の系統）。新しい順に並べる。
  final List<CatalogGeneration> generations;

  bool get hasGenerations => generations.isNotEmpty;

  /// 年式から該当しそうな世代を推定する。年式入力からの補助。
  CatalogGeneration? generationForYear(int year) {
    for (final generation in generations) {
      if (generation.includes(year)) return generation;
    }
    return null;
  }
}

/// 世代。「DE系」「50系」のような型式の系統。
class CatalogGeneration {
  const CatalogGeneration({
    required this.code,
    required this.from,
    this.to,
    this.phases = const [],
  });

  factory CatalogGeneration.fromJson(Map<String, Object?> json) =>
      CatalogGeneration(
        code: json['code'] as String? ?? '',
        from: json['from'] as int? ?? 0,
        to: json['to'] as int?,
        phases: (json['phases'] as List? ?? const [])
            .whereType<Map<String, Object?>>()
            .map(CatalogPhase.fromJson)
            .toList(),
      );

  final String code;
  final int from;

  /// 生産終了年。null なら現行。
  final int? to;

  /// 前期・後期などのマイナーチェンジ区分。
  final List<CatalogPhase> phases;

  bool includes(int year) => year >= from && (to == null || year <= to!);

  String get yearRange => formatYearRange(from, to);

  String get displayLabel => '$code（$yearRange）';

  /// この世代に属する型式の全候補（重複を除く）。
  List<String> get allModelCodes => {
    for (final phase in phases) ...phase.modelCodes,
  }.toList();
}

/// 前期／後期などの区分。**部品はここで変わることが多い。**
class CatalogPhase {
  const CatalogPhase({
    required this.label,
    required this.from,
    this.to,
    this.modelCodes = const [],
  });

  factory CatalogPhase.fromJson(Map<String, Object?> json) => CatalogPhase(
    label: json['label'] as String? ?? '',
    from: json['from'] as int? ?? 0,
    to: json['to'] as int?,
    modelCodes: (json['modelCodes'] as List? ?? const [])
        .whereType<String>()
        .toList(),
  );

  /// 「前期」「後期」「1型」など。
  final String label;

  final int from;
  final int? to;

  /// 型式の候補（例: `DE3FS`）。
  ///
  /// 車検証には `DBA-DE3FS` のように排出ガス規制の識別記号が前に付く。
  /// ここには識別記号なしの本体だけを持つ。
  final List<String> modelCodes;

  bool includes(int year) => year >= from && (to == null || year <= to!);

  String get yearRange => formatYearRange(from, to);

  String get displayLabel => '$label（$yearRange）';
}

/// 「2007〜2014年」「2023年〜」の形に整える。
String formatYearRange(int from, int? to) =>
    to == null ? '$from年〜' : '$from〜$to年';

VehicleKind? parseVehicleKind(String? name) {
  if (name == null) return null;
  for (final kind in VehicleKind.values) {
    if (kind.name == name) return kind;
  }
  return null;
}

/// 車種選択の結果。フォームに戻す値。
class VehicleCatalogSelection {
  const VehicleCatalogSelection({
    this.makerId,
    this.makerName,
    this.modelName,
    this.generationCode,
    this.generationPhase,
    this.modelCode,
    this.modelYear,
  });

  final String? makerId;
  final String? makerName;
  final String? modelName;

  /// 世代（例: `DE系(3代目)`）。
  final String? generationCode;

  /// 前期／後期（例: `前期`）。
  final String? generationPhase;

  /// 型式（例: `DE3FS`）。
  final String? modelCode;

  /// 年式。
  final int? modelYear;

  /// 一行の要約。フォームに表示する。
  String get summary {
    final parts = [
      makerName,
      modelName,
      if (generationCode != null && generationPhase != null)
        '$generationCode $generationPhase'
      else
        generationCode,
      modelCode,
    ].whereType<String>().where((s) => s.isNotEmpty);
    return parts.isEmpty ? '未選択' : parts.join(' / ');
  }
}
