import '../../data/database/database.dart';
import '../../domain/models/maintenance_catalog.dart';
import 'affiliate_config.dart';
import 'parts_link_resolver.dart';

/// Amazon の検索結果を開く（日本語モード: `amazon.co.jp` / 英語モード: `amazon.com`）。
///
/// v1 では **商品情報も価格もアプリ内に表示しない**。
/// 商品情報を自前で表示するには PA-API の利用が必要で、
/// 表示中の価格を定期更新する義務も生じるため。
/// 検索結果ページを外部ブラウザで開くだけなら、その制約を負わずに済む。
///
/// 詳細は `docs/06-アフィリエイト設計.md` §2。
class AmazonSearchLinkResolver implements PartsLinkResolver {
  const AmazonSearchLinkResolver({
    this.associateTag = amazonAssociateTag,
    this.usAssociateTag = amazonUsAssociateTag,
  });

  final String associateTag;
  final String usAssociateTag;

  @override
  String get providerLabel => 'Amazonで探す';

  @override
  bool get isAffiliate => associateTag.isNotEmpty || usAssociateTag.isNotEmpty;

  String tagFor({required bool isEnglish}) =>
      isEnglish ? usAssociateTag : associateTag;

  String hostFor({required bool isEnglish}) =>
      isEnglish ? 'www.amazon.com' : 'www.amazon.co.jp';

  @override
  Uri? buildSearchUrl({
    required Vehicle vehicle,
    required VehiclePartSpec? spec,
    required MaintenanceCategory category,
    String? customName,
    bool isEnglish = false,
  }) {
    final templates = isEnglish
        ? MaintenanceCatalog.searchTemplatesEn(category)
        : MaintenanceCatalog.searchTemplates(category);

    final query = buildSearchQueryFromTemplates(
      templates: templates,
      values: partSearchValues(
        vehicle: vehicle,
        spec: spec,
        customName: customName,
      ),
    );

    // 車種もスペックも空だと、カテゴリ名すら残らないことがある。
    // 意味のない検索結果を開かないよう、その場合はカタログの表示名で代替する。
    final fallbackLabel = isEnglish
        ? MaintenanceCatalog.labelEn(category)
        : MaintenanceCatalog.label(category);
    final effective = query.trim().isEmpty ? fallbackLabel : query;

    final tag = tagFor(isEnglish: isEnglish);
    return Uri.https(hostFor(isEnglish: isEnglish), '/s', {
      'k': effective,
      if (tag.isNotEmpty) 'tag': tag,
    });
  }
}
