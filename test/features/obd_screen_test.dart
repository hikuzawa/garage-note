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
import 'package:garage_note/features/obd/obd_controller.dart';
import 'package:garage_note/features/obd/obd_screen.dart';
import 'package:garage_note/services/obd/obd_protocol.dart';
import 'package:intl/date_symbol_data_local.dart';

/// OBD2 画面の描画。
///
/// **実車とアダプタが無いと通信は試せない**ため、ここでは
/// 「状態ごとに正しい画面が出るか」「保存済みの故障コードが読めるか」
/// といった、通信に依らない部分を確認する。
void main() {
  late AppDatabase db;
  late String vehicleId;

  setUpAll(() => initializeDateFormatting('ja'));

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    vehicleId = await VehicleRepository(db).create(
      VehiclesCompanion.insert(name: 'テスト車', kind: VehicleKind.car),
      now: DateTime(2026, 8, 1),
    );
  });

  tearDown(() => db.close());

  Future<void> pump(WidgetTester tester, {ObdState? state}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(const AppSettingsState()),
          if (state != null)
            obdControllerProvider.overrideWith(() => _FakeObdController(state)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('ja'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ja')],
          home: ObdScreen(vehicleId: vehicleId),
        ),
      ),
    );
    await tester.pump();
  }

  /// ツリーを片付けてから終える。
  ///
  /// Drift はクエリストリームの購読解除時に `Timer(Duration.zero)` を積むため、
  /// ProviderScope を張ったままテストを抜けると
  /// 「タイマーが残っている」と判定されて失敗する。
  Future<void> disposeScreen(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('未接続のときは接続の案内と開始ボタンが出る', (tester) async {
    await pump(tester, state: const ObdDisconnected());

    expect(find.text('アダプタを探す'), findsOneWidget);
    expect(find.textContaining('OBD2ポート'), findsWidgets);
    await disposeScreen(tester);
  });

  testWidgets('直前の失敗理由があれば画面に出る', (tester) async {
    await pump(tester, state: const ObdDisconnected('Bluetooth をオンにしてください'));

    expect(find.text('Bluetooth をオンにしてください'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('検索中でまだ見つからないときは待つよう促す', (tester) async {
    await pump(tester, state: const ObdScanning([]));

    expect(find.text('まだ見つかりません'), findsOneWidget);
    expect(find.text('中止'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('接続中はアダプタ名を出して待たせる', (tester) async {
    await pump(tester, state: const ObdConnecting('OBDII'));

    expect(find.textContaining('OBDII'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('接続後に計測値が数値と単位で並ぶ', (tester) async {
    await pump(
      tester,
      state: const ObdConnected(
        deviceName: 'OBDII',
        values: {ObdPid.rpm: 1500, ObdPid.speed: 60},
      ),
    );

    expect(find.text('1500'), findsOneWidget);
    expect(find.text('rpm'), findsOneWidget);
    expect(find.text('60'), findsOneWidget);
    expect(find.text('km/h'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('値がまだ来ていないときはエンジン始動を促す', (tester) async {
    await pump(tester, state: const ObdConnected(deviceName: 'OBDII'));

    expect(find.textContaining('エンジンをかける'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('保存済みの故障コードが説明つきで出る', (tester) async {
    await db
        .into(db.obdTroubleCodes)
        .insert(
          ObdTroubleCodesCompanion.insert(
            vehicleId: vehicleId,
            code: 'P0301',
            description: const Value('1番気筒の失火'),
            detectedAt: DateTime(2026, 8, 20, 14, 30),
          ),
        );

    await pump(tester, state: const ObdConnected(deviceName: 'OBDII'));
    await tester.pump();

    expect(find.text('P0301'), findsOneWidget);
    expect(find.text('1番気筒の失火'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('説明の無いコードは調べるよう促す', (tester) async {
    // 適当な推測を出すと整備の判断を誤らせるため、正直に伝える。
    await db
        .into(db.obdTroubleCodes)
        .insert(
          ObdTroubleCodesCompanion.insert(
            vehicleId: vehicleId,
            code: 'P1234',
            detectedAt: DateTime(2026, 8, 20),
          ),
        );

    await pump(tester, state: const ObdConnected(deviceName: 'OBDII'));
    await tester.pump();

    expect(find.text('P1234'), findsOneWidget);
    expect(find.textContaining('整備工場や検索でご確認'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('消去済みのコードは未消去の一覧に出ない', (tester) async {
    await db
        .into(db.obdTroubleCodes)
        .insert(
          ObdTroubleCodesCompanion.insert(
            vehicleId: vehicleId,
            code: 'P0420',
            detectedAt: DateTime(2026, 8, 1),
            clearedAt: Value(DateTime(2026, 8, 2)),
          ),
        );

    await pump(tester, state: const ObdConnected(deviceName: 'OBDII'));
    await tester.pump();

    expect(find.text('P0420'), findsNothing);
    expect(find.textContaining('未消去の故障コードはありません'), findsOneWidget);
    await disposeScreen(tester);
  });

  testWidgets('故障コードの消去には注意書きを添える', (tester) async {
    await pump(tester, state: const ObdConnected(deviceName: 'OBDII'));

    expect(find.textContaining('不具合そのものは直りません'), findsOneWidget);
    await disposeScreen(tester);
  });
}

/// テスト用に状態を固定した controller。
///
/// 実際の Bluetooth 通信を伴わせずに画面だけを検証する。
class _FakeObdController extends ObdController {
  _FakeObdController(this._initial);

  final ObdState _initial;

  @override
  ObdState build() => _initial;
}
