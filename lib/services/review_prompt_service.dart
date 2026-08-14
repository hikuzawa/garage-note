import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

import '../data/repositories/settings_repository.dart';

/// 何回かアプリを使ったタイミングで、ストアのレビューを依頼する。
///
/// 一度依頼した後、実際に評価したかどうかは OS からは分からない
/// （ネイティブのレビューダイアログは結果を返さない）。そのため
/// 「評価済みの人には出さない」の代わりに「一度出したら二度と出さない」
/// にしている。しつこく聞くよりは、一度きりに絞るほうが害が少ない。
class ReviewPromptService {
  ReviewPromptService(this._repo, {InAppReview? inAppReview})
    : _inAppReview = inAppReview ?? InAppReview.instance;

  /// このアプリ起動回数に達したタイミングで依頼する。
  static const _triggerAtOpenCount = 5;

  final SettingsRepository _repo;
  final InAppReview _inAppReview;

  /// 起動のたびに呼ぶ。条件が揃っていなければ何もしない。
  Future<void> onAppOpened() async {
    // Web にはストアのレビュー機能がない。
    if (kIsWeb) return;

    final count = await _repo.incrementAppOpenCount();
    if (count != _triggerAtOpenCount) return;
    if (await _repo.hasRequestedReview()) return;
    if (!await _inAppReview.isAvailable()) return;

    await _repo.markReviewRequested();
    await _inAppReview.requestReview();
  }
}
