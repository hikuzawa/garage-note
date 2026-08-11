import 'enums.dart';

/// 消耗品1件分の既定設定。
class MaintenanceDefaults {
  const MaintenanceDefaults({
    this.intervalKm,
    this.intervalMonths,
    this.note,
  });

  /// 交換間隔（km）。null なら距離基準なし。
  final double? intervalKm;

  /// 交換間隔（月）。null なら期間基準なし。
  final int? intervalMonths;

  /// UI に出す補足（「オイル交換2回に1回が目安」など）。
  final String? note;
}

/// 消耗品カタログ。
///
/// ここの値はすべて **一般的な目安** であり正解ではない。
/// 実際の交換時期はメーカーの整備手帳・使用オイルの規格・走行環境で変わる。
/// UI では必ず「メーカー指定を優先してください」と注記すること。
///
/// 詳細は `docs/05-消耗品マスタ.md` を参照。
abstract final class MaintenanceCatalog {
  /// 表示名。
  static String label(MaintenanceCategory category) => switch (category) {
    MaintenanceCategory.engineOil => 'エンジンオイル',
    MaintenanceCategory.oilFilter => 'オイルフィルター',
    MaintenanceCategory.tire => 'タイヤ',
    MaintenanceCategory.tireRotation => 'タイヤローテーション',
    MaintenanceCategory.tireFront => 'タイヤ（フロント）',
    MaintenanceCategory.tireRear => 'タイヤ（リア）',
    MaintenanceCategory.battery => 'バッテリー',
    MaintenanceCategory.wiperRubber => 'ワイパーゴム',
    MaintenanceCategory.wiperBlade => 'ワイパーブレード',
    MaintenanceCategory.brakePad => 'ブレーキパッド',
    MaintenanceCategory.brakePadFront => 'ブレーキパッド（前）',
    MaintenanceCategory.brakePadRear => 'ブレーキパッド（後）',
    MaintenanceCategory.brakeFluid => 'ブレーキフルード',
    MaintenanceCategory.coolant => 'クーラント（LLC）',
    MaintenanceCategory.engineAirFilter => 'エアクリーナー',
    MaintenanceCategory.cabinAirFilter => 'エアコンフィルター',
    MaintenanceCategory.sparkPlug => 'スパークプラグ',
    MaintenanceCategory.transmissionFluid => 'ATF / CVTF',
    MaintenanceCategory.timingBelt => 'タイミングベルト',
    MaintenanceCategory.emergencyFlare => '発炎筒',
    MaintenanceCategory.differentialOil => 'デフオイル',
    MaintenanceCategory.powerSteeringFluid => 'パワステフルード',
    MaintenanceCategory.chainLube => 'チェーン清掃・注油',
    MaintenanceCategory.chain => 'ドライブチェーン',
    MaintenanceCategory.sprocket => 'スプロケット',
    MaintenanceCategory.custom => 'その他',
  };

  /// 既定の交換間隔。車両種別によって変わるものがあるため [kind] を取る。
  static MaintenanceDefaults defaults(
    MaintenanceCategory category,
    VehicleKind kind,
  ) {
    if (kind.isTwoWheeler) {
      final twoWheeler = _twoWheelerDefaults[category];
      if (twoWheeler != null) return twoWheeler;
    }
    return _defaults[category] ?? const MaintenanceDefaults();
  }

  /// 車両登録時に **有効な状態で** 作成される消耗品。
  ///
  /// 最初から20項目並んでいると使う気が失せるので、
  /// 一般ユーザーが気にする項目だけに絞る。残りは [available] から追加する。
  static List<MaintenanceCategory> initialEnabled(VehicleKind kind) =>
      kind.isTwoWheeler
      ? const [
          MaintenanceCategory.engineOil,
          MaintenanceCategory.oilFilter,
          MaintenanceCategory.chainLube,
          MaintenanceCategory.tireFront,
          MaintenanceCategory.tireRear,
          MaintenanceCategory.brakePadFront,
          MaintenanceCategory.brakePadRear,
          MaintenanceCategory.battery,
        ]
      : const [
          MaintenanceCategory.engineOil,
          MaintenanceCategory.oilFilter,
          MaintenanceCategory.tire,
          MaintenanceCategory.battery,
          MaintenanceCategory.wiperRubber,
          MaintenanceCategory.brakePad,
          MaintenanceCategory.brakeFluid,
          MaintenanceCategory.coolant,
          MaintenanceCategory.cabinAirFilter,
        ];

  /// その車両種別で選択できる消耗品の全リスト（表示順）。
  static List<MaintenanceCategory> available(VehicleKind kind) =>
      kind.isTwoWheeler ? _twoWheelerCategories : _fourWheelerCategories;

  /// Amazon 検索クエリのテンプレート。
  ///
  /// `{...}` はプレースホルダ。値が無いものはその語ごと落とす
  /// （置換は `AmazonSearchLinkResolver` が行う）。
  static String searchTemplate(MaintenanceCategory category) =>
      switch (category) {
        MaintenanceCategory.engineOil =>
          'エンジンオイル {oil_viscosity} {oil_spec} 4L',
        MaintenanceCategory.oilFilter =>
          'オイルフィルター {maker} {model} {model_code}',
        MaintenanceCategory.tire => 'タイヤ {tire_size}',
        MaintenanceCategory.tireFront => 'バイク タイヤ フロント {maker} {model}',
        MaintenanceCategory.tireRear => 'バイク タイヤ リア {maker} {model}',
        MaintenanceCategory.tireRotation => 'トルクレンチ 車 ジャッキ',
        MaintenanceCategory.battery => 'カーバッテリー {battery_model}',
        MaintenanceCategory.wiperRubber =>
          'ワイパー 替えゴム {wiper_driver_mm} {wiper_passenger_mm}',
        MaintenanceCategory.wiperBlade =>
          'ワイパーブレード {maker} {model} {year}',
        MaintenanceCategory.brakePad =>
          'ブレーキパッド {maker} {model} {model_code}',
        MaintenanceCategory.brakePadFront =>
          'ブレーキパッド フロント {maker} {model}',
        MaintenanceCategory.brakePadRear => 'ブレーキパッド リア {maker} {model}',
        MaintenanceCategory.brakeFluid => 'ブレーキフルード DOT4',
        MaintenanceCategory.coolant => 'クーラント LLC 2L',
        MaintenanceCategory.engineAirFilter =>
          'エアクリーナー {maker} {model} {model_code}',
        MaintenanceCategory.cabinAirFilter =>
          'エアコンフィルター {maker} {model} {model_code}',
        MaintenanceCategory.sparkPlug => 'スパークプラグ {spark_plug_model}',
        MaintenanceCategory.transmissionFluid => 'ATF CVTフルード {maker}',
        MaintenanceCategory.timingBelt =>
          'タイミングベルト {maker} {model} {model_code}',
        MaintenanceCategory.emergencyFlare => '発炎筒 車 非常信号灯',
        MaintenanceCategory.differentialOil => 'デフオイル ギアオイル',
        MaintenanceCategory.powerSteeringFluid => 'パワーステアリングフルード',
        MaintenanceCategory.chainLube => 'チェーンルブ バイク',
        MaintenanceCategory.chain => 'ドライブチェーン {maker} {model}',
        MaintenanceCategory.sprocket => 'スプロケット {maker} {model}',
        MaintenanceCategory.custom => '{custom_name} {maker} {model}',
      };

  /// 検索精度を上げるために登録しておきたいスペック。
  ///
  /// 未登録なら「パーツを探す」タップ時に入力を促す。
  static String? requiredSpecHint(MaintenanceCategory category) =>
      switch (category) {
        MaintenanceCategory.wiperRubber ||
        MaintenanceCategory.wiperBlade => 'ワイパーの長さ',
        MaintenanceCategory.battery => 'バッテリーの型番',
        MaintenanceCategory.tire => 'タイヤサイズ',
        MaintenanceCategory.engineOil => 'オイルの粘度',
        MaintenanceCategory.sparkPlug => 'プラグの型番',
        _ => null,
      };

  static const _fourWheelerCategories = [
    MaintenanceCategory.engineOil,
    MaintenanceCategory.oilFilter,
    MaintenanceCategory.tire,
    MaintenanceCategory.tireRotation,
    MaintenanceCategory.battery,
    MaintenanceCategory.wiperRubber,
    MaintenanceCategory.wiperBlade,
    MaintenanceCategory.brakePad,
    MaintenanceCategory.brakeFluid,
    MaintenanceCategory.coolant,
    MaintenanceCategory.engineAirFilter,
    MaintenanceCategory.cabinAirFilter,
    MaintenanceCategory.sparkPlug,
    MaintenanceCategory.transmissionFluid,
    MaintenanceCategory.timingBelt,
    MaintenanceCategory.emergencyFlare,
    MaintenanceCategory.differentialOil,
    MaintenanceCategory.powerSteeringFluid,
    MaintenanceCategory.custom,
  ];

  static const _twoWheelerCategories = [
    MaintenanceCategory.engineOil,
    MaintenanceCategory.oilFilter,
    MaintenanceCategory.chainLube,
    MaintenanceCategory.chain,
    MaintenanceCategory.sprocket,
    MaintenanceCategory.tireFront,
    MaintenanceCategory.tireRear,
    MaintenanceCategory.brakePadFront,
    MaintenanceCategory.brakePadRear,
    MaintenanceCategory.brakeFluid,
    MaintenanceCategory.battery,
    MaintenanceCategory.sparkPlug,
    MaintenanceCategory.coolant,
    MaintenanceCategory.engineAirFilter,
    MaintenanceCategory.custom,
  ];

  /// 四輪の既定値。
  static const _defaults = <MaintenanceCategory, MaintenanceDefaults>{
    MaintenanceCategory.engineOil: MaintenanceDefaults(
      intervalKm: 5000,
      intervalMonths: 6,
      note: 'シビアコンディションでの使用は半分が目安',
    ),
    MaintenanceCategory.oilFilter: MaintenanceDefaults(
      intervalKm: 10000,
      intervalMonths: 12,
      note: 'オイル交換2回に1回が目安',
    ),
    MaintenanceCategory.tire: MaintenanceDefaults(
      intervalKm: 40000,
      intervalMonths: 60,
      note: '溝の残りとゴムの経年劣化の、早い方で判断する',
    ),
    MaintenanceCategory.tireRotation: MaintenanceDefaults(intervalKm: 5000),
    MaintenanceCategory.battery: MaintenanceDefaults(
      intervalMonths: 30,
      note: '距離より年数と乗り方に左右される',
    ),
    MaintenanceCategory.wiperRubber: MaintenanceDefaults(intervalMonths: 12),
    MaintenanceCategory.wiperBlade: MaintenanceDefaults(intervalMonths: 24),
    MaintenanceCategory.brakePad: MaintenanceDefaults(
      intervalKm: 40000,
      note: '本来は残厚で判断する。点検時に確認を',
    ),
    MaintenanceCategory.brakeFluid: MaintenanceDefaults(
      intervalMonths: 24,
      note: '車検ごとの交換が一般的',
    ),
    MaintenanceCategory.coolant: MaintenanceDefaults(
      intervalMonths: 24,
      note: 'スーパーLLC は 7年／16万km 程度',
    ),
    MaintenanceCategory.engineAirFilter: MaintenanceDefaults(
      intervalKm: 30000,
      intervalMonths: 24,
    ),
    MaintenanceCategory.cabinAirFilter: MaintenanceDefaults(
      intervalKm: 12000,
      intervalMonths: 12,
    ),
    MaintenanceCategory.sparkPlug: MaintenanceDefaults(
      intervalKm: 20000,
      note: '白金・イリジウムは 100,000km 程度',
    ),
    MaintenanceCategory.transmissionFluid: MaintenanceDefaults(
      intervalKm: 60000,
      note: '無交換指定の車種もある。整備手帳の確認を',
    ),
    MaintenanceCategory.timingBelt: MaintenanceDefaults(
      intervalKm: 100000,
      note: 'チェーン式の車両は不要',
    ),
    MaintenanceCategory.emergencyFlare: MaintenanceDefaults(
      intervalMonths: 48,
      note: '有効期限がある。車検で確認される',
    ),
    MaintenanceCategory.differentialOil: MaintenanceDefaults(intervalKm: 50000),
    MaintenanceCategory.powerSteeringFluid: MaintenanceDefaults(
      intervalMonths: 48,
      note: '電動パワステ車は不要',
    ),
  };

  /// 二輪で四輪と値が異なるもののみ上書きする。
  static const _twoWheelerDefaults = <MaintenanceCategory, MaintenanceDefaults>{
    MaintenanceCategory.engineOil: MaintenanceDefaults(
      intervalKm: 3000,
      intervalMonths: 6,
    ),
    MaintenanceCategory.oilFilter: MaintenanceDefaults(
      intervalKm: 6000,
      intervalMonths: 12,
    ),
    MaintenanceCategory.chainLube: MaintenanceDefaults(
      intervalKm: 500,
      note: '雨天走行後や洗車後にも実施する',
    ),
    MaintenanceCategory.chain: MaintenanceDefaults(
      intervalKm: 20000,
      note: 'スプロケットと同時交換が基本',
    ),
    MaintenanceCategory.sprocket: MaintenanceDefaults(intervalKm: 20000),
    MaintenanceCategory.tireFront: MaintenanceDefaults(
      intervalKm: 12000,
      intervalMonths: 48,
    ),
    MaintenanceCategory.tireRear: MaintenanceDefaults(
      intervalKm: 8000,
      intervalMonths: 48,
      note: 'リアの方が減りが早い',
    ),
    MaintenanceCategory.brakePadFront: MaintenanceDefaults(intervalKm: 15000),
    MaintenanceCategory.brakePadRear: MaintenanceDefaults(intervalKm: 20000),
    MaintenanceCategory.battery: MaintenanceDefaults(intervalMonths: 24),
    MaintenanceCategory.sparkPlug: MaintenanceDefaults(intervalKm: 10000),
    MaintenanceCategory.engineAirFilter: MaintenanceDefaults(intervalKm: 12000),
  };
}
