import '../../data/database/database.dart';
import '../../domain/models/maintenance_catalog.dart';
import 'parts_link_resolver.dart';

/// Amazon.co.jp の検索結果を開く。
///
/// v1 では **商品情報も価格もアプリ内に表示しない**。
/// 商品情報を自前で表示するには PA-API の利用が必要で、
/// 表示中の価格を定期更新する義務も生じるため。
/// 検索結果ページを外部ブラウザで開くだけなら、その制約を負わずに済む。
///
/// 詳細は `docs/06-アフィリエイト設計.md` §2。
class AmazonSearchLinkResolver implements PartsLinkResolver {
  const AmazonSearchLinkResolver({this.associateTag = _tagFromEnvironment});

  /// アソシエイトタグ。ビルド時に `--dart-define` で注入する。
  ///
  /// ソースコードには含めない。未設定なら素の検索 URL を開く
  /// （機能は変わらず使えるが、収益は発生しない）。
  static const _tagFromEnvironment = String.fromEnvironment(
    'AMAZON_ASSOCIATE_TAG',
  );

  final String associateTag;

  @override
  String get providerLabel => 'Amazonで探す';

  @override
  bool get isAffiliate => associateTag.isNotEmpty;

  @override
  Uri? buildSearchUrl({
    required Vehicle vehicle,
    required VehiclePartSpec? spec,
    required MaintenanceCategory category,
    String? customName,
  }) {
    final query = buildSearchQueryFromTemplates(
      templates: MaintenanceCatalog.searchTemplates(category),
      values: partSearchValues(
        vehicle: vehicle,
        spec: spec,
        customName: customName,
      ),
    );

    // 車種もスペックも空だと、カテゴリ名すら残らないことがある。
    // 意味のない検索結果を開かないよう、その場合はカタログの表示名で代替する。
    final effective = query.trim().isEmpty
        ? MaintenanceCatalog.label(category)
        : query;

    return Uri.https('www.amazon.co.jp', '/s', {
      'k': effective,
      if (isAffiliate) 'tag': associateTag,
    });
  }
}
