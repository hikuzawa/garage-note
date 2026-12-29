/// アプリ全体で使う列挙型。
///
/// DB には `textEnum` により **enum の名前（文字列）** として保存する。
/// 序数（INTEGER）で保存すると、後から値を途中に挿入したときに
/// 既存データの意味がすべてずれるため使わない。
library;

/// 車両の種別。消耗品セットと車検周期の既定値を決める。
enum VehicleKind {
  car('普通車'),
  kei('軽自動車'),
  motorcycle('バイク'),
  truck('貨物・商用車'),
  other('その他');

  const VehicleKind(this.label);
  final String label;

  /// 二輪かどうか。消耗品セットの分岐に使う。
  bool get isTwoWheeler => this == VehicleKind.motorcycle;
}

/// 燃料の種別。
enum FuelType {
  regular('レギュラー', 'L'),
  premium('ハイオク', 'L'),
  diesel('軽油', 'L'),
  ev('電気', 'kWh'),
  other('その他', 'L');

  const FuelType(this.label, this.unit);

  final String label;

  /// 給油量の単位。EV のみ kWh。
  final String unit;

  /// 燃費の単位ラベル（EV は電費）。
  String get economyUnit => this == FuelType.ev ? 'km/kWh' : 'km/L';

  /// 「給油」か「充電」か。UI の文言切り替えに使う。
  String get refuelLabel => this == FuelType.ev ? '充電' : '給油';
}

/// 消耗品のカテゴリ。四輪・二輪の項目をまとめて1つの列挙で持つ。
///
/// 車両種別ごとにどれを既定で有効にするかは
/// [MaintenanceCatalog] が決める。
enum MaintenanceCategory {
  engineOil,
  oilFilter,
  tire,
  tireRotation,
  tireFront,
  tireRear,
  battery,
  wiperRubber,
  wiperBlade,
  brakePad,
  brakePadFront,
  brakePadRear,
  brakeFluid,
  coolant,
  engineAirFilter,
  cabinAirFilter,
  sparkPlug,
  transmissionFluid,
  timingBelt,
  emergencyFlare,
  differentialOil,
  powerSteeringFluid,
  chainLube,
  chain,
  sprocket,

  /// ユーザー定義。名称は `maintenance_items.custom_name` に入る。
  custom,
}

/// 車検・保険・税など、日付で管理する法定イベント。
enum LegalEventType {
  shaken('車検', 24),
  inspection12m('12ヶ月点検', 12),
  jibaiseki('自賠責保険', 24),
  voluntaryInsurance('任意保険', 12),
  autoTax('自動車税', 12),
  custom('その他', null);

  const LegalEventType(this.label, this.defaultRecurrenceMonths);

  final String label;

  /// 既定の更新周期（月）。null はユーザー指定。
  final int? defaultRecurrenceMonths;
}

/// 給油・整備以外の出費のカテゴリ。ユーザーが手入力するときの選択肢。
enum ExpenseCategory {
  tax('税金'),
  insurance('保険'),
  shaken('車検'),
  parking('駐車場'),
  toll('高速・有料道路'),
  carWash('洗車'),
  accessory('用品・パーツ'),
  loan('ローン'),
  other('その他');

  const ExpenseCategory(this.label);
  final String label;

  CostCategory get asCostCategory => switch (this) {
    ExpenseCategory.tax => CostCategory.tax,
    ExpenseCategory.insurance => CostCategory.insurance,
    ExpenseCategory.shaken => CostCategory.shaken,
    ExpenseCategory.parking => CostCategory.parking,
    ExpenseCategory.toll => CostCategory.toll,
    ExpenseCategory.carWash => CostCategory.carWash,
    ExpenseCategory.accessory => CostCategory.accessory,
    ExpenseCategory.loan => CostCategory.loan,
    ExpenseCategory.other => CostCategory.other,
  };
}

/// コスト集計上のカテゴリ。
///
/// [ExpenseCategory] に、給油記録と整備記録から来る2つを足したもの。
/// 集計専用で DB には保存しない（ユーザーが「燃料費」を手入力の
/// カテゴリとして選べてしまうと二重計上になるため、入力用とは分けている）。
enum CostCategory {
  fuel('燃料費'),
  maintenance('整備費'),
  tax('税金'),
  insurance('保険'),
  shaken('車検'),
  parking('駐車場'),
  toll('高速・有料道路'),
  carWash('洗車'),
  accessory('用品・パーツ'),
  loan('ローン'),
  other('その他');

  const CostCategory(this.label);
  final String label;
}

/// オドメーター記録の出所。元レコードが消えたら連動して消すために持つ。
///
/// `obd` だけは元レコードを持たない（車から直接読んだ値なので
/// `sourceRecordId` は null になる）。
enum OdometerSource { manual, fuel, maintenance, obd }

/// 消耗品の交換ステータス。並び順はこの宣言順（緊急度の高い順）。
enum MaintenanceStatus {
  /// 予定日・予定距離を過ぎている。
  overdue('超過'),

  /// 残り30日以内、または残り1,000km以内。
  dueSoon('間もなく'),

  /// 進捗が 80% 以上。
  caution('注意'),

  /// まだ余裕がある。
  ok('良好'),

  /// 前回交換の記録がなく、判定できない。
  unknown('未記録'),

  /// 交換間隔が設定されておらず、記録だけを残す項目。
  noSchedule('期限なし');

  const MaintenanceStatus(this.label);
  final String label;

  /// パーツ購入導線を出すか。
  bool get shouldSuggestParts =>
      this == MaintenanceStatus.overdue || this == MaintenanceStatus.dueSoon;
}

/// 走行ペースをどの情報から推定したか。UI での注記に使う。
enum PaceSource {
  /// 直近180日のオドメーター記録から算出。もっとも信頼できる。
  recentReadings('直近の走行記録から'),

  /// 全期間のオドメーター記録から算出。
  allReadings('これまでの走行記録から'),

  /// 購入時からの平均。
  sincePurchase('購入時からの平均'),

  /// 記録が足りず既定値を使用。予測は参考値。
  fallbackDefault('記録が少ないため概算');

  const PaceSource(this.label);
  final String label;

  /// 予測日を「参考値」として弱く表示すべきか。
  bool get isRough => this == PaceSource.fallbackDefault;
}

/// アプリの表示言語設定。
enum AppLanguage {
  system,
  ja,
  en;

  /// `null` は端末のシステム設定に従う。
  String? get languageCode => switch (this) {
    AppLanguage.system => null,
    AppLanguage.ja => 'ja',
    AppLanguage.en => 'en',
  };
}

/// 距離の表示単位。内部は常に km で保持する。
enum DistanceUnit {
  km('km', 1),
  mile('mile', 0.621371);

  const DistanceUnit(this.label, this.fromKm);
  final String label;
  final double fromKm;
}

/// 燃費の表示単位。内部は常に km/L で保持する。
enum FuelEconomyUnit {
  kmPerLiter('km/L'),
  litersPer100km('L/100km'),
  mpgUs('MPG (US)'),
  mpgUk('MPG (UK)');

  const FuelEconomyUnit(this.label);
  final String label;

  /// km/L の値をこの単位に変換する。
  double fromKmPerLiter(double kmPerLiter) => switch (this) {
    FuelEconomyUnit.kmPerLiter => kmPerLiter,
    FuelEconomyUnit.litersPer100km =>
      kmPerLiter <= 0 ? 0 : 100 / kmPerLiter,
    FuelEconomyUnit.mpgUs => kmPerLiter * 2.35215,
    FuelEconomyUnit.mpgUk => kmPerLiter * 2.82481,
  };
}
