import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/enums.dart';
import 'package:garage_note/domain/models/maintenance_catalog.dart';
import 'package:garage_note/services/affiliate/parts_link_resolver.dart';

void main() {
  group('buildSearchQuery', () {
    test('プレースホルダを置き換える', () {
      expect(
        buildSearchQuery(
          template: 'エアコンフィルター {maker} {model}',
          values: {'maker': 'マツダ', 'model': 'デミオ'},
        ),
        'エアコンフィルター マツダ デミオ',
      );
    });

    test('埋まらないプレースホルダはトークンごと落とす', () {
      expect(
        buildSearchQuery(
          template: 'エアコンフィルター {maker} {model} {model_code}',
          values: {'maker': 'マツダ', 'model': 'デミオ', 'model_code': null},
        ),
        'エアコンフィルター マツダ デミオ',
      );
    });

    test('空文字も未入力として扱う', () {
      expect(
        buildSearchQuery(
          template: 'タイヤ {tire_size}',
          values: {'tire_size': '   '},
        ),
        'タイヤ',
      );
    });
  });

  group('buildSearchQueryFromTemplates', () {
    const templates = [
      'ワイパー 替えゴム {wiper_driver_mm} {wiper_passenger_mm}',
      'ワイパー 替えゴム {maker} {model} {model_code}',
      'ワイパー 替えゴム {maker} {model} {phase}',
      'ワイパー 替えゴム {maker} {model}',
    ];

    test('すべて埋まる最初の候補を使う', () {
      expect(
        buildSearchQueryFromTemplates(
          templates: templates,
          values: {
            'wiper_driver_mm': '550mm',
            'wiper_passenger_mm': '450mm',
            'maker': 'マツダ',
            'model': 'デミオ',
          },
        ),
        'ワイパー 替えゴム 550mm 450mm',
      );
    });

    test('スペック未登録なら車種と型式で探す', () {
      expect(
        buildSearchQueryFromTemplates(
          templates: templates,
          values: {
            'maker': 'マツダ',
            'model': 'デミオ',
            'model_code': 'DE3FS',
            'phase': '前期',
          },
        ),
        'ワイパー 替えゴム マツダ デミオ DE3FS',
      );
    });

    test('型式もなければ前期・後期で絞る', () {
      expect(
        buildSearchQueryFromTemplates(
          templates: templates,
          values: {'maker': 'マツダ', 'model': 'デミオ', 'phase': '前期'},
        ),
        'ワイパー 替えゴム マツダ デミオ 前期',
      );
    });

    test('何も無くても最後の候補で成立させる', () {
      expect(
        buildSearchQueryFromTemplates(
          templates: templates,
          values: const {},
        ),
        'ワイパー 替えゴム',
      );
    });
  });

  group('カテゴリごとのテンプレート', () {
    test('全カテゴリに候補が1つ以上ある', () {
      for (final category in MaintenanceCategory.values) {
        expect(
          MaintenanceCatalog.searchTemplates(category),
          isNotEmpty,
          reason: '$category',
        );
      }
    });

    test('最後の候補は車両情報だけで成立する', () {
      // 最後の候補が spec 依存だと、スペック未登録のときに
      // 意味のない検索語になってしまう。
      const specOnly = {
        'oil_viscosity',
        'oil_spec',
        'battery_model',
        'tire_size',
        'spark_plug_model',
        'wiper_driver_mm',
        'wiper_passenger_mm',
        'wiper_rear_mm',
      };

      for (final category in MaintenanceCategory.values) {
        final last = MaintenanceCatalog.searchTemplates(category).last;
        final placeholders = RegExp(
          r'\{(\w+)\}',
        ).allMatches(last).map((m) => m.group(1));

        for (final placeholder in placeholders) {
          expect(
            specOnly.contains(placeholder),
            isFalse,
            reason: '$category の最終候補が $placeholder に依存している',
          );
        }
      }
    });

    test('前期・後期が部品選定に効くカテゴリは phase を使う', () {
      for (final category in [
        MaintenanceCategory.wiperRubber,
        MaintenanceCategory.wiperBlade,
        MaintenanceCategory.brakePad,
        MaintenanceCategory.cabinAirFilter,
        MaintenanceCategory.engineAirFilter,
        MaintenanceCategory.oilFilter,
      ]) {
        expect(
          MaintenanceCatalog.searchTemplates(category).join(' '),
          contains('{phase}'),
          reason: '$category',
        );
      }
    });
  });
}
