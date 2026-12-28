import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/domain/models/kuruma_karte_catalog.dart';

void main() {
  late KurumaKarteCatalog catalog;

  setUpAll(() {
    final json = File('assets/catalog/kuruma_karte_50.json').readAsStringSync();
    catalog = KurumaKarteCatalog.parse(json);
  });

  group('KurumaKarteCatalog', () {
    test('同梱50型式と8メーカーリコールURLが読み込める', () {
      expect(catalog.models.length, 50);
      expect(catalog.makerRecallUrls.length, 8);
      expect(catalog.bySlug('levorg-vn5'), isNotNull);
    });

    test('フル型式コード（4BA-VN5 / 6AA-ZVW50）から一致する型式を返す', () {
      final levorg = catalog.matchVehicle(modelCode: '4BA-VN5');
      expect(levorg?.slug, 'levorg-vn5');
      expect(levorg?.wltcKmL, 13.6);

      final prius = catalog.matchVehicle(modelCode: '6AA-ZVW50');
      expect(prius?.slug, 'prius-zvw50');
    });

    test('型式が空でもメーカー＋車種名でフォールバック一致する', () {
      final levorg = catalog.matchVehicle(
        maker: 'スバル',
        model: 'レヴォーグ 1.8 GT-H',
      );
      expect(levorg?.slug, 'levorg-vn5');

      final nbox = catalog.matchVehicle(maker: 'ホンダ', model: 'N-BOX');
      expect(nbox?.makerSlug, 'honda');
    });

    test('一致しない車両は null を返す', () {
      expect(
        catalog.matchVehicle(maker: 'Porsche', model: '911', modelCode: '992'),
        isNull,
      );
    });

    test('URL生成と年間モデル維持費試算が正しい', () {
      final levorg = catalog.bySlug('levorg-vn5')!;
      expect(
        catalog.carUrl(levorg.slug).toString(),
        'https://kuruma-karte.pages.dev/car/levorg-vn5/',
      );
      expect(
        catalog.compareUrl.toString(),
        'https://kuruma-karte.pages.dev/compare/',
      );
      expect(
        catalog.makerRecallFor('subaru')?.url,
        contains('recall.subaru.co.jp'),
      );

      // 10000 / 10.9 * 175 = 160550 + 36000 + (ceil(1550/500)*8200 / 2 = 16400) = 212950
      expect(
        KurumaKarteCatalog.estimateAnnualModelCost(levorg),
        212950,
      );
    });
  });
}
