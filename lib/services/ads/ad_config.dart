import 'dart:io';

import 'package:flutter/foundation.dart';

/// バナー広告のユニットID。ビルド時に注入する:
/// ```
/// flutter build ipa --dart-define=ADMOB_BANNER_UNIT_ID=ca-app-pub-xxxx/yyyy
/// ```
///
/// 未設定（開発時）は Google 公式のテスト用ユニットIDを使う。
/// 実際の広告は出ないが、表示の動作確認はできる。
/// Web は google_mobile_ads が未対応のため広告を出さない。
String get admobBannerUnitId {
  if (kIsWeb) return '';

  const injected = String.fromEnvironment('ADMOB_BANNER_UNIT_ID');
  if (injected.isNotEmpty) return injected;

  return Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2934735716'
      : 'ca-app-pub-3940256099942544/6300978111';
}
