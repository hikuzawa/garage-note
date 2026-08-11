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
  });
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
  'year': vehicle.firstRegistrationDate?.year.toString(),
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
