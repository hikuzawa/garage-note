import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/app/providers.dart';
import 'package:garage_note/core/app_l10n.dart';
import 'package:garage_note/data/database/database.dart';
import 'package:garage_note/data/repositories/settings_repository.dart';
import 'package:garage_note/domain/models/vehicle_catalog.dart';
import 'package:garage_note/features/vehicles/vehicle_catalog_picker.dart';

/// 車種選択のカスケードUIを、同梱アセットに対して実際に操作して確かめる。
void main() {
  late AppDatabase db;
  late VehicleCatalog catalog;

  setUpAll(() {
    // rootBundle からの読み込みは疑似時計では完了しないため、
    // 同じアセットをファイルから直接読んでプロバイダに差し込む。
    // 検証対象は「同梱の JSON で UI が正しく動くこと」なので中身は本物を使う。
    catalog = VehicleCatalog.parse(
      File('assets/catalog/vehicle_catalog.json').readAsStringSync(),
    );
  });

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> openPicker(WidgetTester tester, VehicleKind kind) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            await SettingsRepository(db).load(),
          ),
          vehicleCatalogProvider.overrideWith((ref) => catalog),
        ],
        child: MaterialApp(
          locale: const Locale('ja'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: _PickerHost(kind: kind),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('開く'));
    await tester.pumpAndSettle();
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('四輪ではバイク専業メーカーが出ない', (tester) async {
    await openPicker(tester, VehicleKind.car);

    expect(find.text('メーカーを選ぶ'), findsOneWidget);
    expect(find.text('トヨタ'), findsOneWidget);
    expect(find.text('ヤマハ'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('二輪ではバイクメーカーが出る', (tester) async {
    await openPicker(tester, VehicleKind.motorcycle);

    expect(find.text('ヤマハ'), findsOneWidget);
    expect(find.text('カワサキ'), findsOneWidget);
    expect(find.text('トヨタ'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('メーカー→車種→世代→前期後期→型式まで選べる', (tester) async {
    await openPicker(tester, VehicleKind.car);

    await tester.tap(find.text('マツダ'));
    await tester.pumpAndSettle();
    expect(find.text('車種を選ぶ'), findsOneWidget);

    await tester.tap(find.text('デミオ / MAZDA2'));
    await tester.pumpAndSettle();
    expect(find.text('年式・世代を選ぶ'), findsOneWidget);

    await tester.tap(find.text('DE系(3代目)'));
    await tester.pumpAndSettle();
    expect(find.text('前期・後期を選ぶ'), findsOneWidget);

    await tester.tap(find.text('前期'));
    await tester.pumpAndSettle();
    expect(find.text('型式を選ぶ'), findsOneWidget);

    await tester.tap(find.text('DE3FS'));
    await tester.pumpAndSettle();

    // ホスト画面に選択結果が返っている。
    expect(
      find.text('マツダ / デミオ / MAZDA2 / DE系(3代目) 前期 / DE3FS'),
      findsOneWidget,
    );

    await disposeTree(tester);
  });

  testWidgets('車種名で横断検索できる', (tester) async {
    await openPicker(tester, VehicleKind.car);

    await tester.enterText(find.byType(TextField), 'デミオ');
    await tester.pumpAndSettle();

    expect(find.text('車種名で一致'), findsOneWidget);
    // 検索結果からいきなり車種を選べる。
    await tester.tap(find.text('デミオ / MAZDA2').first);
    await tester.pumpAndSettle();

    expect(find.text('年式・世代を選ぶ'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('途中で「わからない」を選んでもそこまでの選択は残る', (tester) async {
    await openPicker(tester, VehicleKind.car);

    await tester.tap(find.text('マツダ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('デミオ / MAZDA2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('わからない / 該当しない'));
    await tester.pumpAndSettle();

    expect(find.text('マツダ / デミオ / MAZDA2'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('どの段階からでも手入力に抜けられる', (tester) async {
    await openPicker(tester, VehicleKind.car);

    // メーカー一覧をスクロールしなくても抜けられること。
    await tester.tap(find.text('手入力する'));
    await tester.pumpAndSettle();

    expect(find.text('未選択'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('メーカーだけ選んで手入力に抜けるとメーカーは残る', (tester) async {
    await openPicker(tester, VehicleKind.car);

    await tester.tap(find.text('マツダ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('手入力する'));
    await tester.pumpAndSettle();

    expect(find.text('マツダ'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('世代の登録がない車種は選んだ時点で確定する', (tester) async {
    await openPicker(tester, VehicleKind.car);

    await tester.tap(find.text('レクサス'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NX'));
    await tester.pumpAndSettle();

    expect(find.text('レクサス / NX'), findsOneWidget);

    await disposeTree(tester);
  });
}

/// ピッカーを開いて結果を表示するだけのテスト用ホスト。
class _PickerHost extends StatefulWidget {
  const _PickerHost({required this.kind});

  final VehicleKind kind;

  @override
  State<_PickerHost> createState() => _PickerHostState();
}

class _PickerHostState extends State<_PickerHost> {
  VehicleCatalogSelection? _selection;
  bool _done = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // キャンセル(null)と「リストにない」(空の選択)を区別できるようにする。
          if (_done) Text(_selection == null ? 'キャンセル' : _selection!.summary),
          TextButton(
            onPressed: () async {
              final result = await showVehicleCatalogPicker(
                context,
                kind: widget.kind,
              );
              setState(() {
                _selection = result;
                _done = true;
              });
            },
            child: const Text('開く'),
          ),
        ],
      ),
    ),
  );
}
