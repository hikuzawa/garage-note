/// ユーザーが保存した商品リンクに、自分のアソシエイトタグを付ける処理。
///
/// ## 実装上の前提（規約リスクを避けるための決めごと）
///
/// 1. **既にタグが付いているリンクは絶対に書き換えない。**
///    他人のアソシエイトタグを自分のものに差し替えるのは成果の横取りにあたる。
/// 2. **短縮 URL（amzn.to など）は触らない。** 展開先が分からないため。
/// 3. **Amazon.co.jp のドメインだけを対象にする。**
/// 4. 変換したリンクには必ず「PR」を表示する（UI 側の責務）。
/// 5. 既定は無効。有効化はユーザーが設定画面で明示的に行う。
///
/// 詳細と規約上の判断は `docs/06-アフィリエイト設計.md` §8。
class AffiliateLinkRewriter {
  const AffiliateLinkRewriter({
    required this.associateTag,
    required this.enabled,
  });

  /// アソシエイトタグ。ビルド時に `--dart-define` で注入する。
  final String associateTag;

  /// ユーザーが変換を許可しているか。
  final bool enabled;

  /// 対象にするホスト。
  static const _amazonHosts = {'www.amazon.co.jp', 'amazon.co.jp'};

  /// 展開先が分からないため触らない短縮ドメイン。
  static const _shortenerHosts = {'amzn.to', 'amzn.asia', 'a.co'};

  bool get _isConfigured => enabled && associateTag.isNotEmpty;

  /// リンクを変換する。変換しなかった場合は元の URL をそのまま返す。
  AffiliateLinkResult rewrite(String? rawUrl) {
    if (rawUrl == null || rawUrl.trim().isEmpty) {
      return const AffiliateLinkResult(url: null, reason: AffiliateLinkReason.noUrl);
    }

    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return AffiliateLinkResult(url: rawUrl, reason: AffiliateLinkReason.notParsable);
    }

    if (!_isConfigured) {
      return AffiliateLinkResult(url: rawUrl, reason: AffiliateLinkReason.disabled);
    }

    final host = uri.host.toLowerCase();

    if (_shortenerHosts.contains(host)) {
      // 展開先が Amazon とは限らず、既にタグが付いている可能性もある。
      return AffiliateLinkResult(url: rawUrl, reason: AffiliateLinkReason.shortener);
    }

    if (!_amazonHosts.contains(host)) {
      return AffiliateLinkResult(url: rawUrl, reason: AffiliateLinkReason.notAmazon);
    }

    final existingTag = uri.queryParameters['tag'];
    if (existingTag != null && existingTag.trim().isNotEmpty) {
      // 他人のタグを奪わない。自分のタグでも、そのままにしておけば済む。
      return AffiliateLinkResult(url: rawUrl, reason: AffiliateLinkReason.alreadyTagged);
    }

    final rewritten = uri.replace(
      queryParameters: {...uri.queryParameters, 'tag': associateTag},
    );

    return AffiliateLinkResult(
      url: rewritten.toString(),
      reason: AffiliateLinkReason.rewritten,
    );
  }

  /// この URL が変換の対象になりうるか。UI の説明表示に使う。
  bool looksLikeAmazon(String? rawUrl) {
    if (rawUrl == null) return false;
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    return _amazonHosts.contains(host) || _shortenerHosts.contains(host);
  }
}

/// リンクを変換した／しなかった理由。
enum AffiliateLinkReason {
  /// URL が空。
  noUrl,

  /// URL として解釈できない。
  notParsable,

  /// 変換が無効、またはタグが未設定。
  disabled,

  /// Amazon 以外のサイト。
  notAmazon,

  /// 短縮 URL のため触らない。
  shortener,

  /// 既にタグが付いている。
  alreadyTagged,

  /// タグを付けた。
  rewritten,
}

class AffiliateLinkResult {
  const AffiliateLinkResult({required this.url, required AffiliateLinkReason reason})
    : _reason = reason;

  /// 開くべき URL。変換しなかった場合は元のまま。
  final String? url;

  final AffiliateLinkReason _reason;

  /// タグを付けたか。true のときは UI に「PR」を表示する義務がある。
  bool get isAffiliate => _reason == AffiliateLinkReason.rewritten;

  /// 既に他のタグが付いていたか。設定画面での説明に使う。
  bool get keptExistingTag => _reason == AffiliateLinkReason.alreadyTagged;

  /// なぜ変換しなかったかの説明。設定画面やデバッグ用。
  String? get skippedReason => switch (_reason) {
    AffiliateLinkReason.rewritten => null,
    AffiliateLinkReason.noUrl => 'URLが未入力です',
    AffiliateLinkReason.notParsable => 'URLとして読み取れませんでした',
    AffiliateLinkReason.disabled => 'リンクの変換は無効になっています',
    AffiliateLinkReason.notAmazon => 'Amazon以外のリンクは変換しません',
    AffiliateLinkReason.shortener => '短縮URLは変換しません（リンク先が分からないため）',
    AffiliateLinkReason.alreadyTagged => '既にタグが付いているため、そのまま開きます',
  };
}
