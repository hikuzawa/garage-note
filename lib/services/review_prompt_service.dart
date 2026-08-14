import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../data/repositories/settings_repository.dart';

/// App Store Connect 上のこのアプリの数値ID。
///
/// ストアのレビュー画面へ直接飛ばすリンク（`openStoreListing`）に使う。
/// `https://apps.apple.com/app/id6801451120` の `id` の後ろの数字。
const _appStoreId = '6801451120';

/// 何回か使ったタイミングで、ストアのレビューを依頼する。
///
/// アプリを開いた直後だけでなく、給油記録・整備記録の保存など
/// 「実際に使えている」実感がある操作の直後にも依頼できるようにしている
/// （[maybePromptAfterAction]）。ただし呼ぶたびに出ると鬱陶しいので、
/// 生涯の依頼回数と前回からの間隔で絞る。
///
/// 一度依頼した後、実際に評価したかどうかは OS からは分からない
/// （ネイティブのレビューダイアログは結果を返さない）。そのため
/// 「評価済みの人には出さない」の代わりに、上記の頻度制限で
/// しつこくなりすぎないようにしている。
class ReviewPromptService {
  ReviewPromptService(this._repo, {InAppReview? inAppReview})
    : _inAppReview = inAppReview ?? InAppReview.instance;

  /// このアプリ起動回数に達するまでは、操作中の依頼も含めて一切出さない。
  /// 使い始めたばかりの人に聞いても仕方がないため。
  static const _minOpenCountBeforeAsking = 5;

  /// 依頼してから次に依頼できるまでの最短間隔。「頻度は少なめに」という
  /// 方針のため長めに取っている。
  static const _cooldown = Duration(days: 45);

  /// 生涯で依頼する最大回数。
  static const _maxPrompts = 3;

  final SettingsRepository _repo;
  final InAppReview _inAppReview;

  /// 起動のたびに呼ぶ。
  Future<void> onAppOpened() async {
    final count = await _repo.incrementAppOpenCount();
    if (count < _minOpenCountBeforeAsking) return;
    await _maybePrompt();
  }

  /// 給油記録・整備記録の保存など、操作の区切りで呼ぶ。
  /// 起動直後より、何かをやり遂げた直後の方が快く応じてもらいやすい。
  Future<void> maybePromptAfterAction() async {
    if (await _repo.appOpenCount() < _minOpenCountBeforeAsking) return;
    await _maybePrompt();
  }

  Future<void> _maybePrompt() async {
    // Web にはストアのレビュー機能がない。
    if (kIsWeb) return;
    if (await _repo.reviewPromptCount() >= _maxPrompts) return;

    final lastPromptAt = await _repo.lastReviewPromptAt();
    if (lastPromptAt != null &&
        DateTime.now().difference(lastPromptAt) < _cooldown) {
      return;
    }

    if (!await _inAppReview.isAvailable()) return;

    await _repo.recordReviewPrompted();
    await _inAppReview.requestReview();
  }

  /// 設定画面の「レビューを書く」から呼ぶ。本人が能動的に選んだ操作なので、
  /// 依頼の回数制限や間隔とは関係なく毎回ストアのレビュー画面を開く。
  Future<void> openStoreListing() =>
      _inAppReview.openStoreListing(appStoreId: _appStoreId);
}
