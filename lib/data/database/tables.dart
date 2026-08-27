import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/enums.dart';

/// 主キー生成用。
///
/// 生成コード（database.g.dart）が `clientDefault` の式をそのまま複製するため、
/// private にすると別ライブラリから解決できずコンパイルが通らない。
const appUuid = Uuid();

/// 全テーブル共通の列。
///
/// 将来クラウド同期を足したときにマイグレーションで詰まないよう、
/// 最初からこの形にしておく。詳細は `docs/03-データモデル.md` §1.1。
///
/// - [id] は UUID。自動採番の INTEGER は端末間で衝突する。
/// - [deletedAt] は論理削除。物理削除すると同期先に削除が伝わらない。
///   読み取りは常に `deletedAt IS NULL` で絞ること。
mixin SyncableTable on Table {
  TextColumn get id => text().clientDefault(appUuid.v4)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 車両。
@DataClassName('Vehicle')
class Vehicles extends Table with SyncableTable {
  /// 愛称。一覧の表示名。
  TextColumn get name => text().withLength(min: 1, max: 60)();

  TextColumn get kind => textEnum<VehicleKind>()();
  TextColumn get maker => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get grade => text().nullable()();

  /// 車検証記載の型式（例: `DE3FS`）。パーツ適合の検索精度に効く。
  TextColumn get modelCode => text().nullable()();

  /// カタログのメーカー id。カタログを更新したときに結び直すために持つ。
  TextColumn get catalogMakerId => text().nullable()();

  /// 世代（型式の系統。例: `DE系(3代目)`）。
  TextColumn get generationCode => text().nullable()();

  /// 前期・後期などの区分。**部品はここで変わることが多い。**
  TextColumn get generationPhase => text().nullable()();

  /// 年式。初度登録年と一致しないことがあるため別に持つ。
  IntColumn get modelYear => integer().nullable()();

  /// 初度登録年月（その月の1日として保存）。車検満了日の算出に使う。
  DateTimeColumn get firstRegistrationDate => dateTime().nullable()();

  /// 排気量（cc）。二輪は 250cc 以下だと車検が不要なため、周期の判定に使う。
  IntColumn get displacementCc => integer().nullable()();

  /// 貨物登録か。乗用と車検周期が異なる。
  BoolColumn get isCargo => boolean().withDefault(const Constant(false))();

  TextColumn get plateRegion => text().nullable()();
  TextColumn get plateClass => text().nullable()();
  TextColumn get plateKana => text().nullable()();
  TextColumn get plateNumber => text().nullable()();
  TextColumn get color => text().nullable()();

  TextColumn get fuelType =>
      textEnum<FuelType>().withDefault(const Constant('regular'))();

  /// タンク容量（L）。給油量の妥当性チェックに使う。
  RealColumn get tankCapacityL => real().nullable()();

  DateTimeColumn get purchaseDate => dateTime().nullable()();
  RealColumn get purchaseOdometerKm => real().nullable()();
  IntColumn get purchasePrice => integer().nullable()();

  /// 現在の総走行距離。`odometer_readings` の最新値のキャッシュ。
  RealColumn get currentOdometerKm => real().withDefault(const Constant(0))();

  TextColumn get photoPath => text().nullable()();

  /// 手放した車。記録は残したまま一覧から隠す。
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// シビアコンディションでの使用。消耗品の既定間隔を半分にする。
  BoolColumn get isSevereCondition =>
      boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
}

/// パーツ適合情報。アフィリエイト検索の精度を上げるための任意入力。車両と 1:1。
@DataClassName('VehiclePartSpec')
class VehiclePartSpecs extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  IntColumn get wiperDriverMm => integer().nullable()();
  IntColumn get wiperPassengerMm => integer().nullable()();
  IntColumn get wiperRearMm => integer().nullable()();

  /// 取付形状（Uフックなど）。
  TextColumn get wiperAttachment => text().nullable()();

  /// 例: `60B24L`
  TextColumn get batteryModel => text().nullable()();

  /// 例: `0W-20`
  TextColumn get oilViscosity => text().nullable()();

  /// 例: `SP GF-6A`
  TextColumn get oilSpec => text().nullable()();

  RealColumn get oilCapacityL => real().nullable()();

  /// 例: `195/65R15 91H`
  TextColumn get tireSize => text().nullable()();

  TextColumn get engineAirFilterNo => text().nullable()();
  TextColumn get cabinAirFilterNo => text().nullable()();
  TextColumn get sparkPlugModel => text().nullable()();
  TextColumn get note => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {vehicleId},
  ];
}

/// オドメーター履歴。走行ペース推定と各種期限計算の土台。
///
/// 給油・整備の記録を書くと自動で積まれる。
@DataClassName('OdometerReading')
class OdometerReadings extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get recordedAt => dateTime()();
  RealColumn get odometerKm => real()();
  TextColumn get source => textEnum<OdometerSource>()();

  /// 元レコードの id。元が消えたらこの行も消す。
  TextColumn get sourceRecordId => text().nullable()();
}

/// 給油記録。
@DataClassName('FuelRecord')
class FuelRecords extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get filledAt => dateTime()();
  RealColumn get odometerKm => real()();

  /// 給油量（L）。EV は kWh。
  RealColumn get volume => real()();

  RealColumn get unitPrice => real().nullable()();

  /// 支払金額（円）。端数処理の都合で `unitPrice * volume` と一致しないことが
  /// あるため、集計では常にこちらを正とする。
  IntColumn get totalCost => integer().nullable()();

  /// 満タン給油か。燃費計算の基準になる。
  BoolColumn get isFullTank => boolean().withDefault(const Constant(true))();

  /// 前回の給油を記録し忘れた。true ならこの区間の燃費を無効化する。
  BoolColumn get missedPrevious =>
      boolean().withDefault(const Constant(false))();

  TextColumn get stationName => text().nullable()();
  TextColumn get note => text().nullable()();
}

/// 消耗品（車両ごとの交換間隔の設定）。
@DataClassName('MaintenanceItem')
class MaintenanceItems extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  TextColumn get category => textEnum<MaintenanceCategory>()();

  /// `category == custom` のときの名称。
  TextColumn get customName => text().nullable()();

  /// 交換間隔（km）。null なら距離基準なし。
  RealColumn get intervalKm => real().nullable()();

  /// 交換間隔（月）。null なら期間基準なし。
  /// [intervalKm] と両方 null なら「記録のみ・期限判定なし」。
  IntColumn get intervalMonths => integer().nullable()();

  DateTimeColumn get lastReplacedDate => dateTime().nullable()();
  RealColumn get lastReplacedOdometerKm => real().nullable()();

  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get note => text().nullable()();
}

/// 整備記録。
@DataClassName('MaintenanceRecord')
class MaintenanceRecords extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  /// 対象の消耗品。指定すると保存時に最終交換情報を更新する。
  TextColumn get maintenanceItemId => text()
      .nullable()
      .references(MaintenanceItems, #id, onDelete: KeyAction.setNull)();

  DateTimeColumn get performedAt => dateTime()();
  RealColumn get odometerKm => real()();
  TextColumn get title => text()();
  TextColumn get detail => text().nullable()();
  IntColumn get cost => integer().nullable()();
  TextColumn get shopName => text().nullable()();
  BoolColumn get isDiy => boolean().withDefault(const Constant(false))();

  /// 画像パスの JSON 配列。
  TextColumn get photoPaths => text().nullable()();

  TextColumn get note => text().nullable()();
}

/// 「この消耗品にはこれを使う」という部品と購入先のメモ。
///
/// 1つの消耗品に複数登録できる。「普段はこれ、冬場はこれ」のように
/// 使い分けを残せるようにするため。
@DataClassName('PartPreset')
class PartPresets extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  /// 紐づく消耗品。null なら車両全体のメモ。
  TextColumn get maintenanceItemId => text()
      .nullable()
      .references(MaintenanceItems, #id, onDelete: KeyAction.cascade)();

  /// 部品の名前（例: `モービル1 0W-20`）。
  TextColumn get title => text()();

  /// 購入先の URL。
  TextColumn get url => text().nullable()();

  /// 購入先の名前（例: `オートバックス`、`Amazon`）。
  TextColumn get shopName => text().nullable()();

  /// 型番・品番。
  TextColumn get partNumber => text().nullable()();

  IntColumn get price => integer().nullable()();

  /// 「冬場はこれを使う」のような使い分けのメモ。
  TextColumn get note => text().nullable()();

  /// 第一候補。一覧と交換時の提案で優先する。
  BoolColumn get isPreferred => boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// 車検・保険・税などの期限。
@DataClassName('LegalEvent')
class LegalEvents extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  TextColumn get type => textEnum<LegalEventType>()();

  /// `type == custom` のときの名称。
  TextColumn get title => text().nullable()();

  /// 次回の満了日・期限。
  DateTimeColumn get dueDate => dateTime().nullable()();

  DateTimeColumn get lastDoneDate => dateTime().nullable()();

  /// 更新周期（月）。完了時の次回日算出に使う。
  IntColumn get recurrenceMonths => integer().nullable()();

  IntColumn get lastCost => integer().nullable()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();

  /// 保険会社名、証券番号など。
  TextColumn get note => text().nullable()();
}

/// 給油・整備以外の維持費。
@DataClassName('Expense')
class Expenses extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  TextColumn get category => textEnum<ExpenseCategory>()();
  DateTimeColumn get spentAt => dateTime()();
  IntColumn get amount => integer()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
}

/// OBD2 アダプタから読んだ計測値。
///
/// 走行中は毎秒のように値が届くが、**それを全部保存はしない**。
/// リアルタイム表示は画面上のストリームで流し、ここに残すのは
/// 「記録する」と決めた時点のスナップショットだけにする
/// （毎秒保存すると1時間の走行で数千行になり、DB が実用に耐えない）。
@DataClassName('ObdReading')
class ObdReadings extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  DateTimeColumn get recordedAt => dateTime()();

  /// OBD2 の PID（例: `010C`）。車種ごとの対応可否を後から追う手がかり。
  TextColumn get pid => text()();

  /// 表示名（例: `エンジン回転数`）。CSV に出したときに読めるよう文字列で持つ。
  TextColumn get pidLabel => text()();

  RealColumn get value => real()();
  TextColumn get unit => text()();
}

/// 故障コード（DTC）の検出履歴。
///
/// 消去してもここには残す。「いつ何が出て、いつ消したか」が
/// 後から整備記録と突き合わせられるようにするため。
@DataClassName('ObdTroubleCode')
class ObdTroubleCodes extends Table with SyncableTable {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();

  /// 例: `P0301`。
  TextColumn get code => text()();

  /// 日本語の説明。辞書に無いコードは null（コードだけ表示する）。
  TextColumn get description => text().nullable()();

  DateTimeColumn get detectedAt => dateTime()();

  /// アプリから消去した日時。車側で自然に消えた場合は null のまま。
  DateTimeColumn get clearedAt => dateTime().nullable()();
}

/// アプリ設定。値は JSON 文字列。
///
/// `shared_preferences` ではなく DB に置くのは、
/// 設定もバックアップ・エクスポートの対象に含めたいため。
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
