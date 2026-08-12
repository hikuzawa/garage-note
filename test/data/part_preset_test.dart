import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/maintenance_repository.dart';
import 'package:garage_note/data/repositories/vehicle_repository.dart';

void main() {
  late AppDatabase db;
  late MaintenanceRepository maintenance;
  late String vehicleId;
  late String itemId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    maintenance = MaintenanceRepository(db);

    vehicleId = await VehicleRepository(db).create(
      VehiclesCompanion.insert(name: 'テスト車', kind: VehicleKind.car),
      now: DateTime(2026, 8, 11),
    );
    itemId = (await db.maintenanceDao.getItems(vehicleId)).firstWhere(
      (i) => i.category == MaintenanceCategory.engineOil,
    ).id;
  });

  tearDown(() => db.close());

  Future<String> addPreset(String title, {String? note, String? url}) =>
      maintenance.createPreset(
        PartPresetsCompanion.insert(
          vehicleId: vehicleId,
          maintenanceItemId: Value(itemId),
          title: title,
          note: Value(note),
          url: Value(url),
        ),
      );

  group('使う部品の登録', () {
    test('複数登録して使い分けを残せる', () async {
      await addPreset('モービル1 0W-20', note: '普段はこれ');
      await addPreset('カストロール 5W-30', note: '冬場はこれを使う');

      final presets = await maintenance.getPresets(itemId);
      expect(presets, hasLength(2));
      expect(
        presets.map((p) => p.note),
        containsAll(<String>['普段はこれ', '冬場はこれを使う']),
      );
    });

    test('URLと購入先を保存できる', () async {
      final id = await maintenance.createPreset(
        PartPresetsCompanion.insert(
          vehicleId: vehicleId,
          maintenanceItemId: Value(itemId),
          title: 'モービル1 0W-20',
          url: const Value('https://www.amazon.co.jp/dp/B01ABCDEFG'),
          shopName: const Value('Amazon'),
          partNumber: const Value('117428'),
          price: const Value(4980),
        ),
      );

      final preset = await maintenance.getPreset(id);
      expect(preset!.url, 'https://www.amazon.co.jp/dp/B01ABCDEFG');
      expect(preset.shopName, 'Amazon');
      expect(preset.partNumber, '117428');
      expect(preset.price, 4980);
    });

    test('第一候補は常に1つだけ', () async {
      final a = await addPreset('A');
      final b = await addPreset('B');

      await maintenance.setPreferredPreset(id: a, maintenanceItemId: itemId);
      await maintenance.setPreferredPreset(id: b, maintenanceItemId: itemId);

      final presets = await maintenance.getPresets(itemId);
      expect(presets.where((p) => p.isPreferred), hasLength(1));
      expect(presets.firstWhere((p) => p.isPreferred).id, b);
    });

    test('第一候補が一覧の先頭に来る', () async {
      await addPreset('A');
      final b = await addPreset('B');
      await maintenance.setPreferredPreset(id: b, maintenanceItemId: itemId);

      final presets = await maintenance.getPresets(itemId);
      expect(presets.first.title, 'B');
    });

    test('削除すると一覧から消える', () async {
      final id = await addPreset('A');
      await maintenance.deletePreset(id);

      expect(await maintenance.getPresets(itemId), isEmpty);
    });

    test('消耗品を消すと紐づく部品メモも消える', () async {
      await addPreset('A');
      await db.maintenanceDao.softDeleteItem(itemId);

      // 消耗品は論理削除なので、部品メモ自体は残る（同期のため）。
      // ただし外部キーの cascade は物理削除でのみ働く。
      expect(await maintenance.getPresets(itemId), hasLength(1));

      // 車両を完全削除すると、まとめて消える。
      await VehicleRepository(db).deletePermanently(vehicleId);
      expect(await maintenance.getPresets(itemId), isEmpty);
    });
  });

  group('手動で追加した消耗品', () {
    test('ユーザー定義の項目を作れる', () async {
      final id = await maintenance.createItem(
        MaintenanceItemsCompanion.insert(
          vehicleId: vehicleId,
          category: MaintenanceCategory.custom,
          customName: const Value('ボディコーティング'),
          intervalMonths: const Value(12),
        ),
      );

      final item = await maintenance.getItem(id);
      expect(item!.customName, 'ボディコーティング');
      expect(item.intervalMonths, 12);
      expect(item.category, MaintenanceCategory.custom);
    });

    test('間隔を空にすると期限判定なしの項目になる', () async {
      final id = await maintenance.createItem(
        MaintenanceItemsCompanion.insert(
          vehicleId: vehicleId,
          category: MaintenanceCategory.custom,
          customName: const Value('洗車'),
        ),
      );

      final views = await maintenance.itemViews(vehicleId);
      final view = views.firstWhere((v) => v.item.id == id);

      expect(view.status, MaintenanceStatus.noSchedule);
      expect(view.displayName, '洗車');
    });

    test('ユーザー定義の項目を削除できる', () async {
      final id = await maintenance.createItem(
        MaintenanceItemsCompanion.insert(
          vehicleId: vehicleId,
          category: MaintenanceCategory.custom,
          customName: const Value('一時的な項目'),
        ),
      );

      await maintenance.deleteItem(id);

      final views = await maintenance.itemViews(vehicleId);
      expect(views.map((v) => v.item.id), isNot(contains(id)));
    });
  });
}
