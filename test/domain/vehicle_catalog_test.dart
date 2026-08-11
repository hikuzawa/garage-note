import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/models/vehicle_catalog.dart';

void main() {
  late VehicleCatalog catalog;

  setUpAll(() {
    // 同梱アセットそのものを読む。JSON が壊れたらここで落ちる。
    catalog = VehicleCatalog.parse(
      File('assets/catalog/vehicle_catalog.json').readAsStringSync(),
    );
  });

  group('カタログの読み込み', () {
    test('JSON をパースできる', () {
      expect(catalog.version, greaterThan(0));
      expect(catalog.makers, isNotEmpty);
    });

    test('主要な国産メーカーが揃っている', () {
      final names = catalog.makers.map((m) => m.name);
      for (final expected in [
        'トヨタ',
        'ホンダ',
        '日産',
        'マツダ',
        'スバル',
        'スズキ',
        'ダイハツ',
        '三菱',
      ]) {
        expect(names, contains(expected), reason: '$expected がない');
      }
    });

    test('メーカー id が重複していない', () {
      final ids = catalog.makers.map((m) => m.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('全メーカーに車種が登録されている', () {
      for (final maker in catalog.makers) {
        expect(maker.models, isNotEmpty, reason: '${maker.name} に車種がない');
      }
    });

    test('世代の年式範囲が逆転していない', () {
      for (final maker in catalog.makers) {
        for (final model in maker.models) {
          for (final generation in model.generations) {
            if (generation.to != null) {
              expect(
                generation.to,
                greaterThanOrEqualTo(generation.from),
                reason: '${maker.name} ${model.name} ${generation.code}',
              );
            }
            for (final phase in generation.phases) {
              if (phase.to != null) {
                expect(
                  phase.to,
                  greaterThanOrEqualTo(phase.from),
                  reason: '${maker.name} ${model.name} ${phase.label}',
                );
              }
            }
          }
        }
      }
    });
  });

  group('種別による絞り込み', () {
    test('四輪を選んだときに二輪専業メーカーは出さない', () {
      final names = catalog.makersFor(VehicleKind.car).map((m) => m.name);
      expect(names, isNot(contains('ヤマハ')));
      expect(names, isNot(contains('カワサキ')));
      expect(names, contains('トヨタ'));
    });

    test('二輪を選んだときに四輪専業メーカーは出さない', () {
      final names = catalog
          .makersFor(VehicleKind.motorcycle)
          .map((m) => m.name);
      expect(names, isNot(contains('トヨタ')));
      expect(names, contains('ヤマハ'));
      // ホンダ・スズキは両方扱う。
      expect(names, contains('ホンダ'));
      expect(names, contains('スズキ'));
    });

    test('ホンダで二輪を選ぶとバイクだけが出る', () {
      final honda = catalog.makerById('honda')!;
      final models = honda
          .modelsFor(VehicleKind.motorcycle)
          .map((m) => m.name);

      expect(models, contains('CB400SF'));
      expect(models, contains('レブル250'));
      expect(models, isNot(contains('N-BOX')));
      expect(models, isNot(contains('フィット')));
    });

    test('ホンダで四輪を選ぶとバイクは出ない', () {
      final honda = catalog.makerById('honda')!;
      final models = honda.modelsFor(VehicleKind.car).map((m) => m.name);

      expect(models, contains('フィット'));
      expect(models, contains('N-BOX'));
      expect(models, isNot(contains('CB400SF')));
    });

    test('軽自動車を選ぶと軽の車種が先頭に並ぶ', () {
      final honda = catalog.makerById('honda')!;
      final models = honda.modelsFor(VehicleKind.kei);

      expect(models.first.kind, VehicleKind.kei);
      // 普通車も選べる（種別を間違えて登録していてもたどり着けるように）。
      expect(models.map((m) => m.name), contains('フィット'));
    });
  });

  group('世代と型式', () {
    test('デミオ DE系 前期の型式に DE3FS がある', () {
      final mazda = catalog.makerById('mazda')!;
      final demio = mazda.models.firstWhere(
        (m) => m.name.contains('デミオ'),
      );
      final de = demio.generations.firstWhere((g) => g.code.startsWith('DE系'));
      final zenki = de.phases.firstWhere((p) => p.label == '前期');

      expect(zenki.modelCodes, contains('DE3FS'));
      expect(zenki.from, 2007);
      expect(zenki.to, 2011);
      expect(de.yearRange, '2007〜2014年');
    });

    test('現行モデルの年式表記は「〜」で終わる', () {
      final mazda = catalog.makerById('mazda')!;
      final demio = mazda.models.firstWhere((m) => m.name.contains('デミオ'));
      final dj = demio.generations.firstWhere((g) => g.code.startsWith('DJ系'));

      expect(dj.to, isNull);
      expect(dj.yearRange, '2014年〜');
    });

    test('年式から世代を引ける', () {
      final mazda = catalog.makerById('mazda')!;
      final demio = mazda.models.firstWhere((m) => m.name.contains('デミオ'));

      expect(demio.generationForYear(2009)?.code, startsWith('DE系'));
      expect(demio.generationForYear(2016)?.code, startsWith('DJ系'));
      expect(demio.generationForYear(1980), isNull);
    });

    test('世代の型式一覧は重複しない', () {
      final mazda = catalog.makerById('mazda')!;
      final demio = mazda.models.firstWhere((m) => m.name.contains('デミオ'));
      final de = demio.generations.firstWhere((g) => g.code.startsWith('DE系'));

      // 前期・後期の両方に DE3FS があるが、まとめると1つになる。
      expect(de.allModelCodes.where((c) => c == 'DE3FS'), hasLength(1));
    });
  });

  group('横断検索', () {
    test('車種名からメーカーを跨いで探せる', () {
      final hits = catalog.searchModels('デミオ', VehicleKind.car);

      expect(hits, isNotEmpty);
      expect(hits.first.maker.name, 'マツダ');
    });

    test('二輪を選んでいるときに四輪はヒットしない', () {
      final hits = catalog.searchModels('フィット', VehicleKind.motorcycle);
      expect(hits, isEmpty);
    });

    test('空の検索語では何も返さない', () {
      expect(catalog.searchModels('', VehicleKind.car), isEmpty);
      expect(catalog.searchModels('   ', VehicleKind.car), isEmpty);
    });
  });

  group('選択結果', () {
    test('要約が読める形になる', () {
      const selection = VehicleCatalogSelection(
        makerName: 'マツダ',
        modelName: 'デミオ / MAZDA2',
        generationCode: 'DE系(3代目)',
        generationPhase: '前期',
        modelCode: 'DE3FS',
      );

      expect(selection.summary, 'マツダ / デミオ / MAZDA2 / DE系(3代目) 前期 / DE3FS');
    });

    test('何も選ばれていなければ未選択', () {
      expect(const VehicleCatalogSelection().summary, '未選択');
    });
  });
}
