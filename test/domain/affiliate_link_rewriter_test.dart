import 'package:flutter_test/flutter_test.dart';
import 'package:garage_note/services/affiliate/affiliate_link_rewriter.dart';

void main() {
  const enabled = AffiliateLinkRewriter(
    associateTag: 'mytag-22',
    enabled: true,
  );
  const disabled = AffiliateLinkRewriter(
    associateTag: 'mytag-22',
    enabled: false,
  );
  const noTag = AffiliateLinkRewriter(associateTag: '', enabled: true);

  group('タグを付ける', () {
    test('Amazon の商品URLにタグを付ける', () {
      final result = enabled.rewrite('https://www.amazon.co.jp/dp/B01ABCDEFG');

      expect(result.isAffiliate, isTrue);
      expect(result.url, contains('tag=mytag-22'));
      expect(result.url, contains('/dp/B01ABCDEFG'));
    });

    test('既存のクエリパラメータは残す', () {
      final result = enabled.rewrite(
        'https://www.amazon.co.jp/dp/B01ABCDEFG?th=1',
      );

      expect(result.url, contains('th=1'));
      expect(result.url, contains('tag=mytag-22'));
    });

    test('サブドメインなしのホストも対象', () {
      final result = enabled.rewrite('https://amazon.co.jp/dp/B01ABCDEFG');
      expect(result.isAffiliate, isTrue);
    });
  });

  group('絶対に書き換えないもの', () {
    test('既に他人のタグが付いているリンクは触らない', () {
      const url = 'https://www.amazon.co.jp/dp/B01ABCDEFG?tag=someoneelse-22';
      final result = enabled.rewrite(url);

      // 成果の横取りになるため、ここは何があっても書き換えない。
      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
      expect(result.keptExistingTag, isTrue);
    });

    test('自分のタグが既に付いていても触らない', () {
      const url = 'https://www.amazon.co.jp/dp/B01ABCDEFG?tag=mytag-22';
      final result = enabled.rewrite(url);

      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
    });

    test('短縮URLは展開先が分からないので触らない', () {
      const url = 'https://amzn.to/3xxxxxx';
      final result = enabled.rewrite(url);

      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
    });

    test('Amazon以外のサイトは触らない', () {
      const url = 'https://www.monotaro.com/g/00000000/';
      final result = enabled.rewrite(url);

      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
    });

    test('Amazon を装ったホストは対象外', () {
      for (final url in [
        'https://amazon.co.jp.evil.example/dp/B01ABCDEFG',
        'https://notamazon.co.jp/dp/B01ABCDEFG',
        'https://www.amazon.com/dp/B01ABCDEFG',
      ]) {
        expect(enabled.rewrite(url).isAffiliate, isFalse, reason: url);
      }
    });
  });

  group('無効なとき', () {
    test('設定がオフなら何もしない', () {
      const url = 'https://www.amazon.co.jp/dp/B01ABCDEFG';
      final result = disabled.rewrite(url);

      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
    });

    test('タグが未設定なら何もしない', () {
      const url = 'https://www.amazon.co.jp/dp/B01ABCDEFG';
      final result = noTag.rewrite(url);

      expect(result.url, url);
      expect(result.isAffiliate, isFalse);
    });
  });

  group('壊れた入力', () {
    test('null や空文字を渡しても落ちない', () {
      expect(enabled.rewrite(null).url, isNull);
      expect(enabled.rewrite('   ').url, isNull);
    });

    test('URLとして読めない文字列はそのまま返す', () {
      final result = enabled.rewrite('これはURLではない');

      expect(result.url, 'これはURLではない');
      expect(result.isAffiliate, isFalse);
      expect(result.skippedReason, isNotNull);
    });
  });

  group('looksLikeAmazon', () {
    test('Amazon と短縮URLを見分ける', () {
      expect(enabled.looksLikeAmazon('https://www.amazon.co.jp/dp/X'), isTrue);
      expect(enabled.looksLikeAmazon('https://amzn.to/x'), isTrue);
      expect(enabled.looksLikeAmazon('https://example.com'), isFalse);
      expect(enabled.looksLikeAmazon(null), isFalse);
    });
  });
}
