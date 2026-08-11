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
import 'package:garage_note/features/dashboard/dashboard_screen.dart';
import 'package:garage_note/features/fuel/fuel_list_screen.dart';
import 'package:garage_note/features/maintenance/maintenance_screen.dart';
import 'package:garage_note/features/vehicles/vehicle_list_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

/// 画面を実データベースに対して描画する。
///
/// go_router ごと通すと画面遷移アニメーションと Drift のストリーム後始末が
/// 絡んでテストが不安定になるため、画面単位で検証する。
/// 遷移そのものは薄いので、実装の中身はこちらで押さえられる。
void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('ja'));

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

  /// ツリーを片付けてから終える。
  ///
  /// Drift はクエリストリームの購読解除時に `Timer(Duration.zero)` を積むため、
  /// ProviderScope を張ったままテストを抜けると
  /// 「タイマーが残っている」と判定されて失敗する。
  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    // 引数なしの pump() は擬似時計を進めないため、Duration.zero の
    // タイマーが発火しない。明示的に時間を進めて消化する。
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<String> seedVehicle({
    String name = '通勤号',
    double odometer = 42000,
    VehicleKind kind = VehicleKind.car,
  }) async {
    final id = await VehicleRepository(db).create(
      VehiclesCompanion.insert(
        name: name,
        kind: kind,
        currentOdometerKm: Value(odometer),
        maker: const Value('トヨタ'),
        model: const Value('カローラ'),
        firstRegistrationDate: Value(DateTime(2022, 4, 15)),
      ),
      now: DateTime(2026, 8, 11),
    );
    await SettingsRepository(db).setSelectedVehicleId(id);
    return id;
  }

  testWidgets('車両がないダッシュボードは登録を促す', (tester) async {
    await pumpScreen(tester, const DashboardScreen());

    expect(find.text('まずは車両を登録しましょう'), findsOneWidget);
    expect(find.text('車両を登録する'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('登録済みの車両がダッシュボードに表示される', (tester) async {
    await seedVehicle();
    await pumpScreen(tester, const DashboardScreen());

    expect(find.text('通勤号'), findsOneWidget);
    expect(find.text('トヨタ カローラ'), findsOneWidget);
    expect(find.text('42,000 km'), findsOneWidget);
    expect(find.text('次にやること'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('車検の期限がダッシュボードの「次にやること」に出る', (tester) async {
    // 2022-04-15 初度登録 → 初回車検 2025-04-15、以降2年ごと。
    // 今日が 2026-08-11 なら次回は 2027-04-15 で、60日以上先なので出ない。
    // 期限を直近に書き換えて、拾われることを確かめる。
    final id = await seedVehicle();
    final shaken = (await db.legalEventDao.getByVehicle(
      id,
    )).firstWhere((e) => e.type == LegalEventType.shaken);
    await db.legalEventDao.updateEvent(
      shaken.id,
      LegalEventsCompanion(
        dueDate: Value(DateTime.now().add(const Duration(days: 20))),
      ),
    );

    await pumpScreen(tester, const DashboardScreen());

    expect(find.text('車検'), findsOneWidget);
    expect(find.textContaining('あと20日'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('消耗品タブに項目が並び、未記録として扱われる', (tester) async {
    await seedVehicle();
    await pumpScreen(tester, const MaintenanceScreen());

    // 一覧は遅延生成なので、画面に入る先頭付近の項目だけを確かめる。
    expect(find.text('エンジンオイル'), findsOneWidget);
    expect(find.text('オイルフィルター'), findsOneWidget);

    // 前回交換の記録がないので推測はしない。
    expect(find.text('前回の交換を登録すると、次回の時期がわかります'), findsWidgets);

    await disposeScreen(tester);
  });

  testWidgets('交換時期を過ぎた消耗品は「超過」として先頭に出る', (tester) async {
    final id = await seedVehicle(odometer: 50000);
    final oil = (await db.maintenanceDao.getItems(id)).firstWhere(
      (i) => i.category == MaintenanceCategory.engineOil,
    );
    // 交換間隔 5,000km に対し 10,000km 走った状態。
    await db.maintenanceDao.markReplaced(
      itemId: oil.id,
      date: DateTime(2025, 1, 1),
      odometerKm: 40000,
    );

    await pumpScreen(tester, const MaintenanceScreen());

    expect(find.text('超過'), findsWidgets);
    expect(find.textContaining('5,000km超過'), findsOneWidget);
    // 交換時期が来たものにはパーツ購入の導線が出る。
    expect(find.text('パーツを探す'), findsWidgets);

    await disposeScreen(tester);
  });

  testWidgets('給油記録がないときは案内が出る', (tester) async {
    await seedVehicle();
    await pumpScreen(tester, const FuelListScreen());

    expect(find.text('給油の記録がありません'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('給油記録から燃費が表示される', (tester) async {
    final id = await seedVehicle(odometer: 0);
    for (final (day, odo, volume) in [(1, 10000.0, 30.0), (10, 10450.0, 30.0)]) {
      await db.fuelDao.insertRecord(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, day),
          odometerKm: odo,
          volume: volume,
          totalCost: const Value(4800),
        ),
      );
    }

    await pumpScreen(tester, const FuelListScreen());

    // 450km ÷ 30L = 15.0 km/L
    expect(find.text('15.0 km/L'), findsWidgets);
    expect(find.text('生涯平均'), findsOneWidget);

    await disposeScreen(tester);
  });

  testWidgets('車両一覧に登録済みの車両が並ぶ', (tester) async {
    await seedVehicle();
    await seedVehicle(name: 'バイク', kind: VehicleKind.motorcycle);

    await pumpScreen(tester, const VehicleListScreen());

    expect(find.text('通勤号'), findsOneWidget);
    expect(find.text('バイク'), findsOneWidget);

    await disposeScreen(tester);
  });
}
