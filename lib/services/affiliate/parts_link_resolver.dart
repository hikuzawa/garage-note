import '../../data/database/database.dart';

/// 消耗品と車両情報から、購入先へのリンクを組み立てる。
///
/// 将来 楽天 / Yahoo! ショッピングを足せるようにインターフェースを切っている。
/// 詳細は `docs/06-アフィリエイト設計.md`。
abstract interface class PartsLinkResolver {
  /// ボタンに出す名前。
  String get providerLabel;

  /// アフィリエイトの設定（タグ）があるか。
  ///
  /// false でもリンク自体は開ける（素の検索 URL）。
  /// この値は「PR」バッジと収益表記を出すかどうかの判断に使う。
  bool get isAffiliate;

  /// 検索 URL。組み立てられなければ null。
  Uri? buildSearchUrl({
    required Vehicle vehicle,
    required VehiclePartSpec? spec,
    required MaintenanceCategory category,
    String? customName,
    bool isEnglish = false,
  });
}

/// 候補テンプレートを優先順に評価し、**すべて埋まる最初のもの**を使う。
///
/// 例えばワイパーは「サイズが分かるならサイズで探す」のが最良だが、
/// 未登録なら車種と前期・後期で探すしかない。1つのテンプレートだけだと
/// スペック未登録のときに「ワイパー 替えゴム」だけの無意味な検索になる。
///
/// どれも完全には埋まらない場合は、最後の候補を埋まる範囲で使う。
String buildSearchQueryFromTemplates({
  required List<String> templates,
  required Map<String, String?> values,
}) {
  for (final template in templates) {
    if (_allPlaceholdersResolved(template, values)) {
      return buildSearchQuery(template: template, values: values);
    }
  }
  return buildSearchQuery(template: templates.last, values: values);
}

bool _allPlaceholdersResolved(String template, Map<String, String?> values) {
  for (final match in RegExp(r'\{(\w+)\}').allMatches(template)) {
    final value = values[match.group(1)];
    if (value == null || value.trim().isEmpty) return false;
  }
  return true;
}

/// テンプレートに車両情報を差し込んで検索語を作る。
///
/// トークン（空白区切り）の中のプレースホルダが1つでも埋まらなければ、
/// **そのトークンごと落とす**。`ワイパー 替えゴム  ` のように
/// 空白が残った不完全な検索語にしないため。
String buildSearchQuery({
  required String template,
  required Map<String, String?> values,
}) {
  final tokens = template.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  final resolved = <String>[];

  for (final token in tokens) {
    final placeholders = RegExp(r'\{(\w+)\}').allMatches(token);
    if (placeholders.isEmpty) {
      resolved.add(token);
      continue;
    }

    var text = token;
    var complete = true;
    for (final match in placeholders) {
      final value = values[match.group(1)];
      if (value == null || value.trim().isEmpty) {
        complete = false;
        break;
      }
      text = text.replaceFirst(match.group(0)!, value.trim());
    }
    if (complete) resolved.add(text);
  }

  return resolved.join(' ');
}

/// 車両とスペックから、テンプレートに差し込む値を作る。
Map<String, String?> partSearchValues({
  required Vehicle vehicle,
  required VehiclePartSpec? spec,
  String? customName,
}) => {
  'maker': vehicle.maker,
  'model': vehicle.model,
  'model_code': vehicle.modelCode,
  // 年式は登録された値を優先する。無ければ初度登録年で代用する。
  'year': (vehicle.modelYear ?? vehicle.firstRegistrationDate?.year)
      ?.toString(),
  // 前期・後期は部品の適合を大きく左右するので、検索語に入れる。
  'phase': vehicle.generationPhase,
  'generation': vehicle.generationCode,
  'custom_name': customName,
  'oil_viscosity': spec?.oilViscosity,
  'oil_spec': spec?.oilSpec,
  'battery_model': spec?.batteryModel,
  'tire_size': spec?.tireSize,
  'spark_plug_model': spec?.sparkPlugModel,
  'wiper_driver_mm': spec?.wiperDriverMm == null
      ? null
      : '${spec!.wiperDriverMm}mm',
  'wiper_passenger_mm': spec?.wiperPassengerMm == null
      ? null
      : '${spec!.wiperPassengerMm}mm',
  'wiper_rear_mm': spec?.wiperRearMm == null ? null : '${spec!.wiperRearMm}mm',
};
