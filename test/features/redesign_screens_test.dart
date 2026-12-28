import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/app/providers.dart';
import 'package:garage_note/app/theme.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/settings_repository.dart';
import 'package:garage_note/data/repositories/vehicle_repository.dart';
import 'package:garage_note/domain/models/kuruma_karte_catalog.dart';
import 'package:garage_note/features/costs/cost_screen.dart';
import 'package:garage_note/features/dashboard/dashboard_screen.dart';
import 'package:garage_note/features/fuel/fuel_list_screen.dart';
import 'package:garage_note/features/maintenance/maintenance_screen.dart';
import 'package:garage_note/features/settings/settings_screen.dart';
import 'package:garage_note/features/synergy/kuruma_karte_screen.dart';
import 'package:garage_note/features/vehicles/vehicle_detail_screen.dart';
import 'package:garage_note/features/vehicles/vehicle_icon_studio_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  late AppDatabase db;
  late KurumaKarteCatalog karteCatalog;

  setUpAll(() async {
    await initializeDateFormatting('ja');
    karteCatalog = KurumaKarteCatalog.parse(
      File('assets/catalog/kuruma_karte_50.json').readAsStringSync(),
    );
  });

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));

  tearDown(() => db.close());

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            await SettingsRepository(db).load(),
          ),
          kurumaKarteCatalogProvider.overrideWith((ref) => karteCatalog),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ja'),
          supportedLocales: const [Locale('ja')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<String> seedLevorg() async {
    final id = await VehicleRepository(db).create(
      VehiclesCompanion.insert(
        name: 'レヴォーグ GT-H',
        kind: VehicleKind.car,
        maker: const Value('スバル'),
        model: const Value('レヴォーグ'),
        modelCode: const Value('4BA-VN5'),
        displacementCc: const Value(1795),
        tankCapacityL: const Value(63),
        currentOdometerKm: const Value(42850),
        firstRegistrationDate: Value(DateTime(2022, 2, 1)),
      ),
      now: DateTime(2026, 12, 28),
    );
    await SettingsRepository(db).setSelectedVehicleId(id);
    return id;
  }

  testWidgets('ホーム画面に複数車両クイック切替とクイック導線が表示される', (tester) async {
    await seedLevorg();
    await VehicleRepository(db).create(
      VehiclesCompanion.insert(
        name: 'CB400SF',
        kind: VehicleKind.motorcycle,
        currentOdometerKm: const Value(18200),
      ),
      now: DateTime(2026, 12, 28),
    );

    await pumpScreen(tester, const DashboardScreen());

    expect(find.text('レヴォーグ GT-H'), findsOneWidget);
    expect(find.text('CB400SF'), findsOneWidget);
    expect(find.text('給油を記録'), findsOneWidget);
    expect(find.text('整備を記録'), findsOneWidget);
    expect(find.text('42,850 km'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('給油画面にインライングラフとWLTC比バッジが表示される', (tester) async {
    final id = await seedLevorg();
    for (final (day, odo, vol) in [
      (1, 41681.0, 38.0),
      (10, 42266.0, 40.1),
      (22, 42850.0, 38.4),
    ]) {
      await db.fuelDao.insertRecord(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 12, day),
          odometerKm: odo,
          volume: vol,
          totalCost: const Value(6682),
          unitPrice: const Value(174),
        ),
      );
    }

    await pumpScreen(tester, const FuelListScreen());

    expect(find.textContaining('WLTC比'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('燃費推移'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('燃費推移'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('給油履歴'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('給油履歴'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('整備画面にデュアル進捗バーと法定イベントが表示される', (tester) async {
    final id = await seedLevorg();
    final oil = (await db.maintenanceDao.getItems(id)).firstWhere(
      (i) => i.category == MaintenanceCategory.engineOil,
    );
    await db.maintenanceDao.markReplaced(
      itemId: oil.id,
      date: DateTime(2026, 7, 1),
      odometerKm: 38000,
    );

    await pumpScreen(tester, const MaintenanceScreen());

    expect(find.text('走行距離'), findsWidgets);
    expect(find.text('経過期間'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('法定イベント（車検・点検・保険・税）'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('法定イベント（車検・点検・保険・税）'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('コスト分析画面に年間・月別・全期間切替とドーナツ内訳が出る', (tester) async {
    final id = await seedLevorg();
    await db.fuelDao.insertRecord(
      FuelRecordsCompanion.insert(
        vehicleId: id,
        filledAt: DateTime.now(),
        odometerKm: 42850,
        volume: 38.4,
        totalCost: const Value(6682),
      ),
    );

    await pumpScreen(tester, const CostScreen());

    expect(find.text('年間'), findsOneWidget);
    expect(find.text('月別'), findsOneWidget);
    expect(find.text('全期間'), findsOneWidget);
    expect(find.text('カテゴリ別内訳'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('車両詳細画面に点検カルテ連携カードが表示される', (tester) async {
    final id = await seedLevorg();
    await pumpScreen(tester, VehicleDetailScreen(vehicleId: id));

    expect(find.text('よく使うパーツ型番'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('型式 VN5 一致'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('型式 VN5 一致'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('OBD2 連携ステータス'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('OBD2 連携ステータス'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('点検カルテ連携画面でWLTC比較と重点チェックが操作できる', (tester) async {
    final id = await seedLevorg();
    await pumpScreen(tester, KurumaKarteScreen(vehicleId: id));

    expect(find.text('クルマ点検カルテ 連携中'), findsOneWidget);
    expect(find.text('燃費ベンチマーク比較'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('VN5 の重点確認ポイント'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('VN5 の重点確認ポイント'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('型式カルテを見る'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('型式カルテを見る'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('設定画面にグループ一覧とクルマ点検カルテ導線が出る', (tester) async {
    await seedLevorg();
    await pumpScreen(tester, const SettingsScreen());

    expect(find.text('車両の管理'), findsOneWidget);
    expect(find.text('法定イベント・期限'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('クルマ点検カルテ（Web）'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('バックアップ・復元・CSV書き出し'), findsOneWidget);
    expect(find.text('クルマ点検カルテ（Web）'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('愛車アイコンスタジオ画面が例外なく描画される', (tester) async {
    await seedLevorg();
    await pumpScreen(
      tester,
      const VehicleIconStudioScreen(
        vehicleName: 'レヴォーグ GT-H',
        odometerKm: 42850,
      ),
    );

    expect(find.text('愛車アイコンを作成'), findsOneWidget);
    expect(find.text('表現スタイル'), findsOneWidget);
    expect(find.text('背景切り抜き'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('アプリ内での見え方'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('アプリ内での見え方'), findsOneWidget);

    await disposeScreen(tester);
  });
}
