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

  /// English display name.
  static String labelEn(MaintenanceCategory category) => switch (category) {
    MaintenanceCategory.engineOil => 'Engine Oil',
    MaintenanceCategory.oilFilter => 'Oil Filter',
    MaintenanceCategory.tire => 'Tires',
    MaintenanceCategory.tireRotation => 'Tire Rotation',
    MaintenanceCategory.tireFront => 'Front Tire',
    MaintenanceCategory.tireRear => 'Rear Tire',
    MaintenanceCategory.battery => 'Battery',
    MaintenanceCategory.wiperRubber => 'Wiper Refill',
    MaintenanceCategory.wiperBlade => 'Wiper Blades',
    MaintenanceCategory.brakePad => 'Brake Pads',
    MaintenanceCategory.brakePadFront => 'Front Brake Pads',
    MaintenanceCategory.brakePadRear => 'Rear Brake Pads',
    MaintenanceCategory.brakeFluid => 'Brake Fluid',
    MaintenanceCategory.coolant => 'Coolant',
    MaintenanceCategory.engineAirFilter => 'Engine Air Filter',
    MaintenanceCategory.cabinAirFilter => 'Cabin Air Filter',
    MaintenanceCategory.sparkPlug => 'Spark Plugs',
    MaintenanceCategory.transmissionFluid => 'ATF / CVTF',
    MaintenanceCategory.timingBelt => 'Timing Belt',
    MaintenanceCategory.emergencyFlare => 'Emergency Flare',
    MaintenanceCategory.differentialOil => 'Differential Oil',
    MaintenanceCategory.powerSteeringFluid => 'Power Steering Fluid',
    MaintenanceCategory.chainLube => 'Chain Clean & Lube',
    MaintenanceCategory.chain => 'Drive Chain',
    MaintenanceCategory.sprocket => 'Sprocket',
    MaintenanceCategory.custom => 'Other',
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

  /// Amazon 検索クエリのテンプレート候補。**優先順**に並べる。
  ///
  /// `{...}` はプレースホルダ。すべて埋まる最初の候補が採用される
  /// （評価は `buildSearchQueryFromTemplates` が行う）。
  ///
  /// 上位ほど絞り込みが効くが、必要なスペックが未登録だと使えない。
  /// 下位は車種と前期・後期だけで成立する、常に使える候補を置く。
  static List<String> searchTemplates(MaintenanceCategory category) =>
      switch (category) {
        MaintenanceCategory.engineOil => const [
          'エンジンオイル {oil_viscosity} {oil_spec} 4L',
          'エンジンオイル {oil_viscosity} 4L',
          'エンジンオイル 4L',
        ],
        MaintenanceCategory.oilFilter => const [
          'オイルフィルター {maker} {model} {model_code}',
          'オイルフィルター {maker} {model} {phase}',
          'オイルフィルター {maker} {model}',
        ],
        MaintenanceCategory.tire => const [
          'タイヤ {tire_size}',
          'タイヤ {maker} {model} 純正サイズ',
        ],
        MaintenanceCategory.tireFront => const [
          'バイク タイヤ フロント {maker} {model}',
        ],
        MaintenanceCategory.tireRear => const [
          'バイク タイヤ リア {maker} {model}',
        ],
        MaintenanceCategory.tireRotation => const ['トルクレンチ 車 ジャッキ'],
        MaintenanceCategory.battery => const [
          'カーバッテリー {battery_model}',
          'カーバッテリー {maker} {model} {model_code} 適合',
          'カーバッテリー {maker} {model} 適合',
        ],
        // ワイパーは長さが分かれば確実。分からなければ車種と前期・後期で探す。
        MaintenanceCategory.wiperRubber => const [
          'ワイパー 替えゴム {wiper_driver_mm} {wiper_passenger_mm}',
          'ワイパー 替えゴム {wiper_driver_mm}',
          'ワイパー 替えゴム {maker} {model} {model_code}',
          'ワイパー 替えゴム {maker} {model} {phase}',
          'ワイパー 替えゴム {maker} {model}',
        ],
        MaintenanceCategory.wiperBlade => const [
          'ワイパーブレード {maker} {model} {model_code}',
          'ワイパーブレード {maker} {model} {phase} {year}',
          'ワイパーブレード {maker} {model}',
        ],
        MaintenanceCategory.brakePad => const [
          'ブレーキパッド {maker} {model} {model_code}',
          'ブレーキパッド {maker} {model} {phase}',
          'ブレーキパッド {maker} {model}',
        ],
        MaintenanceCategory.brakePadFront => const [
          'ブレーキパッド フロント {maker} {model}',
        ],
        MaintenanceCategory.brakePadRear => const [
          'ブレーキパッド リア {maker} {model}',
        ],
        MaintenanceCategory.brakeFluid => const ['ブレーキフルード DOT4'],
        MaintenanceCategory.coolant => const ['クーラント LLC 2L'],
        MaintenanceCategory.engineAirFilter => const [
          'エアクリーナー {maker} {model} {model_code}',
          'エアクリーナー {maker} {model} {phase}',
          'エアクリーナー {maker} {model}',
        ],
        MaintenanceCategory.cabinAirFilter => const [
          'エアコンフィルター {maker} {model} {model_code}',
          'エアコンフィルター {maker} {model} {phase}',
          'エアコンフィルター {maker} {model}',
        ],
        MaintenanceCategory.sparkPlug => const [
          'スパークプラグ {spark_plug_model}',
          'スパークプラグ {maker} {model} {model_code}',
          'スパークプラグ {maker} {model}',
        ],
        MaintenanceCategory.transmissionFluid => const [
          'ATF CVTフルード {maker}',
          'ATF CVTフルード',
        ],
        MaintenanceCategory.timingBelt => const [
          'タイミングベルト {maker} {model} {model_code}',
          'タイミングベルト {maker} {model}',
        ],
        MaintenanceCategory.emergencyFlare => const ['発炎筒 車 非常信号灯'],
        MaintenanceCategory.differentialOil => const ['デフオイル ギアオイル'],
        MaintenanceCategory.powerSteeringFluid => const [
          'パワーステアリングフルード',
        ],
        MaintenanceCategory.chainLube => const ['チェーンルブ バイク'],
        MaintenanceCategory.chain => const ['ドライブチェーン {maker} {model}'],
        MaintenanceCategory.sprocket => const ['スプロケット {maker} {model}'],
        MaintenanceCategory.custom => const [
          '{custom_name} {maker} {model} {model_code}',
          '{custom_name} {maker} {model}',
        ],
      };

  /// English Amazon search query templates, in priority order.
  static List<String> searchTemplatesEn(MaintenanceCategory category) =>
      switch (category) {
        MaintenanceCategory.engineOil => const [
          'engine oil {oil_viscosity} {oil_spec}',
          'engine oil {oil_viscosity}',
          'engine oil synthetic',
        ],
        MaintenanceCategory.oilFilter => const [
          'oil filter {maker} {model} {model_code}',
          'oil filter {maker} {model} {year}',
          'oil filter {maker} {model}',
        ],
        MaintenanceCategory.tire => const [
          'car tire {tire_size}',
          'car tire {maker} {model}',
        ],
        MaintenanceCategory.tireFront => const [
          'motorcycle front tire {maker} {model}',
        ],
        MaintenanceCategory.tireRear => const [
          'motorcycle rear tire {maker} {model}',
        ],
        MaintenanceCategory.tireRotation => const ['car torque wrench jack'],
        MaintenanceCategory.battery => const [
          'car battery {battery_model}',
          'car battery {maker} {model} {model_code}',
          'car battery {maker} {model}',
        ],
        MaintenanceCategory.wiperRubber => const [
          'wiper blade refill {wiper_driver_mm} {wiper_passenger_mm}',
          'wiper blade refill {wiper_driver_mm}',
          'wiper blade refill {maker} {model} {model_code}',
          'wiper blade refill {maker} {model}',
        ],
        MaintenanceCategory.wiperBlade => const [
          'wiper blades {maker} {model} {model_code}',
          'wiper blades {maker} {model} {year}',
          'wiper blades {maker} {model}',
        ],
        MaintenanceCategory.brakePad => const [
          'brake pads {maker} {model} {model_code}',
          'brake pads {maker} {model} {year}',
          'brake pads {maker} {model}',
        ],
        MaintenanceCategory.brakePadFront => const [
          'front brake pads {maker} {model}',
        ],
        MaintenanceCategory.brakePadRear => const [
          'rear brake pads {maker} {model}',
        ],
        MaintenanceCategory.brakeFluid => const ['brake fluid DOT4'],
        MaintenanceCategory.coolant => const ['engine coolant antifreeze'],
        MaintenanceCategory.engineAirFilter => const [
          'engine air filter {maker} {model} {model_code}',
          'engine air filter {maker} {model}',
        ],
        MaintenanceCategory.cabinAirFilter => const [
          'cabin air filter {maker} {model} {model_code}',
          'cabin air filter {maker} {model}',
        ],
        MaintenanceCategory.sparkPlug => const [
          'spark plug {spark_plug_model}',
          'spark plug {maker} {model} {model_code}',
          'spark plug {maker} {model}',
        ],
        MaintenanceCategory.transmissionFluid => const [
          'ATF CVT transmission fluid {maker}',
          'ATF CVT transmission fluid',
        ],
        MaintenanceCategory.timingBelt => const [
          'timing belt kit {maker} {model} {model_code}',
          'timing belt kit {maker} {model}',
        ],
        MaintenanceCategory.emergencyFlare => const ['car emergency LED road flare'],
        MaintenanceCategory.differentialOil => const ['differential gear oil'],
        MaintenanceCategory.powerSteeringFluid => const [
          'power steering fluid',
        ],
        MaintenanceCategory.chainLube => const ['motorcycle chain lube'],
        MaintenanceCategory.chain => const [
          'motorcycle drive chain {maker} {model}',
        ],
        MaintenanceCategory.sprocket => const [
          'motorcycle sprocket {maker} {model}',
        ],
        MaintenanceCategory.custom => const [
          '{custom_name} {maker} {model} {model_code}',
          '{custom_name} {maker} {model}',
        ],
      };

  /// English spec hint when encouraging spec registration.
  static String? requiredSpecHintEn(MaintenanceCategory category) =>
      switch (category) {
        MaintenanceCategory.wiperRubber ||
        MaintenanceCategory.wiperBlade => 'wiper size',
        MaintenanceCategory.battery => 'battery model',
        MaintenanceCategory.tire => 'tire size',
        MaintenanceCategory.engineOil => 'oil viscosity',
        MaintenanceCategory.sparkPlug => 'spark plug model',
        _ => null,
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
