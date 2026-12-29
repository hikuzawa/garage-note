import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/app/providers.dart';
import 'package:garage_note/app/theme.dart';
import 'package:garage_note/core/app_l10n.dart';
import 'package:garage_note/core/formatters.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/fuel_repository.dart';
import 'package:garage_note/data/repositories/settings_repository.dart';
import 'package:garage_note/data/repositories/vehicle_repository.dart';
import 'package:garage_note/features/costs/cost_screen.dart';
import 'package:garage_note/features/dashboard/dashboard_screen.dart';
import 'package:garage_note/features/fuel/fuel_list_screen.dart';
import 'package:garage_note/features/maintenance/maintenance_screen.dart';
import 'package:garage_note/features/obd/obd_controller.dart';
import 'package:garage_note/features/obd/obd_screen.dart';
import 'package:garage_note/features/reminders/reminders_screen.dart';
import 'package:garage_note/features/settings/settings_screen.dart';
import 'package:garage_note/features/vehicles/vehicle_detail_screen.dart';
import 'package:garage_note/features/vehicles/vehicle_list_screen.dart';
import 'package:garage_note/services/affiliate/amazon_search_link_resolver.dart';
import 'package:garage_note/services/csv_export_service.dart';
import 'package:garage_note/services/obd/obd_protocol.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  late AppDatabase db;

  setUpAll(() async {
    await initializeDateFormatting('ja');
    await initializeDateFormatting('en');
  });

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));

  tearDown(() => db.close());

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    required Locale locale,
    ObdState? obdState,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            await SettingsRepository(db).load(),
          ),
          if (obdState != null)
            obdControllerProvider.overrideWith(() => _StubObd(obdState)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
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

  Future<String> seedVehicle() async {
    final id = await VehicleRepository(db).create(
      VehiclesCompanion.insert(
        name: 'Daily Civic',
        kind: VehicleKind.car,
        maker: const Value('Honda'),
        model: const Value('Civic'),
        currentOdometerKm: const Value(42000),
        firstRegistrationDate: Value(DateTime(2022, 4, 15)),
      ),
      now: DateTime(2026, 8, 11),
    );
    await SettingsRepository(db).setSelectedVehicleId(id);
    return id;
  }

  group('AppL10n & Fmt unit tests', () {
    test('AppL10n switches labels cleanly between ja and en', () {
      const ja = AppL10n(Locale('ja'));
      const en = AppL10n(Locale('en'));

      expect(ja.isJapanese, isTrue);
      expect(en.isEnglish, isTrue);
      expect(ja.currencySymbol, '¥');
      expect(en.currencySymbol, '\$');
      expect(ja.maintenanceCategoryLabel(MaintenanceCategory.engineOil), 'エンジンオイル');
      expect(en.maintenanceCategoryLabel(MaintenanceCategory.engineOil), 'Engine Oil');
      expect(ja.maintenanceStatusLabel(MaintenanceStatus.overdue), '超過');
      expect(en.maintenanceStatusLabel(MaintenanceStatus.overdue), 'Overdue');
      expect(ja.legalEventTypeLabel(LegalEventType.shaken), '車検');
      expect(en.legalEventTypeLabel(LegalEventType.shaken), 'Inspection');
      expect(ja.obdPidLabel(ObdPid.rpm), 'エンジン回転数');
      expect(en.obdPidLabel(ObdPid.rpm), 'Engine RPM');
    });

    test('Fmt formats currency, dates, and remaining values for ja and en', () {
      expect(Fmt.yen(12500), '¥12,500');
      expect(Fmt.yen(12500, isEn: true), '\$12,500');
      expect(Fmt.yenCompact(25000), '¥2.5万');
      expect(Fmt.yenCompact(25000, isEn: true), '\$25.0K');

      expect(Fmt.distance(1000, unit: DistanceUnit.mile, isEn: true), '621 mi');
      expect(Fmt.remainingDays(5), 'あと5日');
      expect(Fmt.remainingDays(5, isEn: true), 'In 5 days');
      expect(Fmt.remainingDays(1, isEn: true), 'In 1 day');
      expect(Fmt.remainingDays(-3, isEn: true), '3 days overdue');
      expect(Fmt.remainingDays(0, isEn: true), 'Today');

      expect(Fmt.remainingDistance(1500), 'あと1,500km');
      expect(Fmt.remainingDistance(1500, isEn: true), '1,500 km left');
      expect(Fmt.remainingDistance(-500, isEn: true), '500 km overdue');

      expect(Fmt.date(DateTime(2026, 8, 11)), '2026/08/11');
      expect(Fmt.date(DateTime(2026, 8, 11), isEn: true), 'Aug 11, 2026');
    });

    test('AmazonSearchLinkResolver uses amazon.co.jp in ja and amazon.com in en', () async {
      final id = await seedVehicle();
      final vehicle = (await VehicleRepository(db).getById(id))!;
      const resolver = AmazonSearchLinkResolver(
        associateTag: 'jp-tag-22',
        usAssociateTag: 'us-tag-20',
      );

      final jpUri = resolver.buildSearchUrl(
        vehicle: vehicle,
        spec: null,
        category: MaintenanceCategory.engineOil,
        isEnglish: false,
      )!;
      expect(jpUri.host, 'www.amazon.co.jp');
      expect(jpUri.queryParameters['tag'], 'jp-tag-22');
      expect(jpUri.queryParameters['k'], contains('エンジンオイル'));

      final enUri = resolver.buildSearchUrl(
        vehicle: vehicle,
        spec: null,
        category: MaintenanceCategory.engineOil,
        isEnglish: true,
      )!;
      expect(enUri.host, 'www.amazon.com');
      expect(enUri.queryParameters['tag'], 'us-tag-20');
      expect(enUri.queryParameters['k'], contains('engine oil'));
    });

    test('SettingsRepository persists AppLanguage', () async {
      final repo = SettingsRepository(db);
      expect((await repo.load()).appLanguage, AppLanguage.system);

      await repo.setAppLanguage(AppLanguage.en);
      expect((await repo.load()).appLanguage, AppLanguage.en);

      await repo.setAppLanguage(AppLanguage.ja);
      expect((await repo.load()).appLanguage, AppLanguage.ja);
    });

    test('validateFuelInput and CsvExportService support English', () async {
      final warnings = validateFuelInput(
        odometerKm: 1000,
        volume: 80,
        isFullTank: true,
        previousOdometerKm: 1200,
        tankCapacityL: 50,
        isEn: true,
      );
      expect(warnings.length, 2);
      expect(warnings.first.message, contains('previous entry'));
      expect(warnings.last.message, contains('tank capacity'));

      final id = await seedVehicle();
      await FuelRepository(db).create(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime(2026, 8, 1),
          odometerKm: 42500,
          volume: 35,
          totalCost: const Value(50),
        ),
      );
      final enCsv = await CsvExportService(db).buildCsv(
        CsvExportKind.fuel,
        isEn: true,
      );
      expect(enCsv, startsWith('Vehicle,Date,Odometer (km)'));
      expect(enCsv, contains('Yes'));
    });
  });

  group('Bilingual widget rendering (ja + en)', () {
    testWidgets('Dashboard renders in both ja and en', (tester) async {
      await seedVehicle();

      await pumpScreen(tester, const DashboardScreen(), locale: const Locale('ja'));
      expect(find.text('現在総走行距離'), findsOneWidget);
      expect(find.text('次にやること'), findsOneWidget);
      expect(find.text('給油を記録'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(tester, const DashboardScreen(), locale: const Locale('en'));
      expect(find.text('Current Odometer'), findsOneWidget);
      expect(find.text('Up Next'), findsOneWidget);
      expect(find.text('Log Fuel'), findsOneWidget);

      await disposeScreen(tester);
    });

    testWidgets('Maintenance, Fuel, Costs, Reminders render cleanly in en', (tester) async {
      final id = await seedVehicle();
      await db.fuelDao.insertRecord(
        FuelRecordsCompanion.insert(
          vehicleId: id,
          filledAt: DateTime.now(),
          odometerKm: 42300,
          volume: 30,
          totalCost: const Value(48),
        ),
      );

      await pumpScreen(tester, const MaintenanceScreen(), locale: const Locale('en'));
      expect(find.text('Items & Deadlines'), findsOneWidget);
      expect(find.text('Engine Oil'), findsOneWidget);
      expect(find.text('Replaced'), findsWidgets);
      await disposeScreen(tester);

      await pumpScreen(tester, const FuelListScreen(), locale: const Locale('en'));
      expect(find.text('Log Fuel'), findsOneWidget);
      expect(find.text('Fuel History'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(tester, const CostScreen(), locale: const Locale('en'));
      expect(find.text('Yearly'), findsOneWidget);
      expect(find.text('Monthly'), findsOneWidget);
      expect(find.text('All Time'), findsOneWidget);
      expect(find.text('Breakdown by Category'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(tester, const RemindersScreen(), locale: const Locale('en'));
      expect(find.text('Deadlines'), findsOneWidget);
      expect(find.text('Add Deadline'), findsOneWidget);

      await disposeScreen(tester);
    });

    testWidgets('Settings shows Language selector in ja and en', (tester) async {
      await seedVehicle();

      await pumpScreen(tester, const SettingsScreen(), locale: const Locale('ja'));
      expect(find.text('設定'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('言語'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('言語'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(tester, const SettingsScreen(), locale: const Locale('en'));
      expect(find.text('Settings'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Language'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('System Default'), findsOneWidget);

      await disposeScreen(tester);
    });

    testWidgets('Vehicles and OBD screens render cleanly in en', (tester) async {
      final id = await seedVehicle();

      await pumpScreen(tester, const VehicleListScreen(), locale: const Locale('en'));
      expect(find.text('Vehicles'), findsOneWidget);
      expect(find.text('Add Vehicle'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(tester, VehicleDetailScreen(vehicleId: id), locale: const Locale('en'));
      expect(find.text('Vehicle Details'), findsOneWidget);
      expect(find.text('Frequently Used Part Specs'), findsOneWidget);
      await disposeScreen(tester);

      await pumpScreen(
        tester,
        ObdScreen(vehicleId: id),
        locale: const Locale('en'),
        obdState: const ObdConnected(
          deviceName: 'ELM327',
          values: {ObdPid.rpm: 2100, ObdPid.coolantTemp: 88},
        ),
      );
      expect(find.text('Disconnect'), findsOneWidget);
      expect(find.text('Live Gauges'), findsOneWidget);
      expect(find.text('Engine RPM'), findsOneWidget);
      expect(find.text('Coolant Temp'), findsOneWidget);

      await disposeScreen(tester);
    });
  });
}

class _StubObd extends ObdController {
  _StubObd(this._initial);

  final ObdState _initial;

  @override
  ObdState build() => _initial;
}
