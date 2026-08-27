# GarageNote — プロジェクト固有情報

**このディレクトリ以外で新しいアプリを作るときの一般的な教訓は `C:\dev\AGENTS.md` にまとめてある。
先にそちらを読むこと。** ここには GarageNote 固有の値・実例だけを書く。

**「今どこまで進んだか」（審査提出状況など）は [`STATUS.md`](STATUS.md) を見ること。** こちらは
恒久的な知見、STATUS.md はその時点の進捗ログという役割分担。作業を再開するときはまず
STATUS.md から読む。

## アプリの基本情報

- 正式名: GarageNote 車・バイクの整備手帳
- Bundle ID: `com.hikuzawa.garagenote`
- SKU: `com.hikuzawa.garagenote.sku`
- App Store Connect Apple ID: `6801451120`
- 構成: Flutter 3.44.9 / Dart 3.12.2、Drift（SQLite、UUID PK・論理削除）、
  Riverpod 3.x（手書きNotifier/Provider、codegenなし）、go_router
- 仕様書はこのリポジトリではなく Google ドライブ側（`G:\マイドライブ\仕事\事業\dev\車管理\docs`）にある

## 依存パッケージで気をつけること

- **BLE（Bluetooth）は `universal_ble`（BSD 3-Clause）を使う。**
  デファクトの `flutter_blue_plus` は v2 から**商用利用に有料ライセンスが必要**
  （ライセンス条文に "commercial use by individuals" と明記）。このアプリは
  広告と買い切り課金で収益を得ているので該当する。**「みんな使っているから」で
  差し替えないこと。**

## 収益化

- Pro版（買い切りIAP）: プロダクトID `com.hikuzawa.garagenote.pro`、非消耗型、¥600
  - 無料版は車両登録2台まで・広告表示あり。Proで台数無制限・広告非表示。
  - 無料版と有料版で別アプリは作っていない。1本のアプリ内でIAPにより機能解放する構成
    （詳しい経緯は `C:\dev\AGENTS.md` のAdMobの節を参照）。
- AdMob:
  - iOSアプリID: `ca-app-pub-2605108020912009~1641604863`（登録済み）
  - Androidアプリ: **未作成**。Android版を配信する前にAdMobコンソールでアプリを作り、
    `android/app/src/main/AndroidManifest.xml` のテスト用ID
    (`ca-app-pub-3940256099942544~3347511713`) を差し替えること。
  - バナー広告ユニットIDは `--dart-define=ADMOB_BANNER_UNIT_ID` で注入（Codemagicの環境変数
    グループ `garage-note` に登録済み）。
  - publisher ID: `pub-2605108020912009`（`app-ads.txt` に記載済み、hikuzawa.github.io側）

## 公開ページ（GitHub Pages, `hikuzawa.github.io` リポジトリ）

- プライバシーポリシー: `https://hikuzawa.github.io/garagenote.html`
- サポートページ: `https://hikuzawa.github.io/garagenote-support.html`
- どちらも `style.css` を共有する既存テンプレート（`timehack.html` が元ネタ）に倣って作った。

## Codemagic / TestFlight

- ワークフロー: `ios-testflight`（TestFlightのみ、App Store提出はしない）、
  `android-apk`（動作確認用、ストア連携なし）
- App Store Connect API統合名: `garage-note-asc`
- ビルド確認用スクリプト: `tool/check_testflight.py`
  （鍵ファイルパス・Key ID・Issuer IDはスクリプト内にデフォルト値がある。
  `G:\マイドライブ\仕事\事業\dev\document\appledeveloper\AuthKey_RQCLN4L44P.p8`）
- 同じ鍵を使ってApp Store Connect APIで審査状況なども直接確認できる
  （`GET /v1/apps/{id}/appStoreVersions` の `appVersionState` を見る。
  ブラウザでログインし直す必要がなく、確認だけなら断然速い）。

## 審査提出時に実際に埋まっていなかった項目（1回目の提出で発覚）

`C:\dev\AGENTS.md` のチェックリストと重複するが、GarageNoteの実例として記録:

- 価格が未設定（$0.00を明示的に選ぶまで気づかなかった）
- iPad 13インチのスクリーンショットが無かった（iPhone分しか作っていなかった。universal appなのに
  iPad対応を見落としていた）
- コンテンツ配信権が未回答
- カテゴリ（プライマリ）が未選択
- アプリのプライバシー（データ収集の申告）が丸ごと未着手
  （AdMob導入時に一緒にやるべきだったが、AdMob実装のタイミングでは対応していなかった）

いずれも「審査用に追加」を押した瞬間、またはその後の個別ページ訪問で初めて発覚した。次のアプリでは
AdMob/IAPを実装したタイミングでプライバシー申告もセットで終わらせておくこと。

## 2回目の却下と対応（ATT文言の削除、IAPが一緒に提出されない問題）

1回目の却下（上記の項目）を直した後、2回目・3回目の却下が発生した。詳しい原因と直し方は
`C:\dev\AGENTS.md` の「公開済みアプリのメタデータは自由に編集できない」の下の節にも一般化して
書いたが、GarageNoteでの実際の経緯:

- **Guideline 2.1 (ATTのダイアログが出ない)**: `NSUserTrackingUsageDescription` をInfo.plistに
  入れていたが、実際にATT許可を要求するコード（`app_tracking_transparency`等）を実装していなかった
  ため、審査担当が実機で確認してもダイアログが出ず却下された。GarageNoteはトラッキングを行わない
  ので、そのキーごと削除するのが正しい対応（ATTを実装する方向ではなく）。あわせてApp Store Connect
  の「アプリのプライバシー」で該当データタイプ（デバイスID・広告データ）の「トラッキング目的に使用」
  を「いいえ」に変更する必要がある。**この変更は、却下されたバイナリ（NSUserTrackingUsageDescription
  入り）が選択されたままだと保存できない**（警告バナーが出て「公開」がクリックしても効かない、
  という分かりにくい壊れ方をする）。先にCodemagicで新ビルドを作り、バージョンのビルドを新しい方に
  差し替えてから、プライバシー申告を編集すること。
- **Guideline 2.1(b) (IAPが審査に含まれていない)**: 一度却下されたバージョンを「審査内容を更新」→
  「App Reviewに再提出」で再送すると、**そのバージョン単体だけの提出スレッドが作られ、IAP
  （別の「下書き」に入っていた）が一緒に含まれない。** IAP側は「審査準備完了」のまま何度再提出しても
  含まれない。直し方: 却下スレッドのページ（App Review > 提出内容の行）から「提出をキャンセル」を
  実行してバージョンをフリーな状態に戻し、バージョンページの「審査用に追加」ボタンを押すと
  「既存の下書き（IAPが入っている方）」か「新しい提出物を作成」かを選ぶドロップダウンが出るので、
  **既存の下書きを選ぶ**。これで「提出準備完了の項目」にバージョンとIAPの両方（2件）が並び、
  そこで初めて「審査へ提出」が有効になる。

## 姉妹アプリ TimeHack との関係

同じApple Developerアカウント・同じ `hikuzawa.github.io` を使う別アプリ（`com.hikuzawa.chronossync`,
App Store Connect Apple ID `6758551908`）。GarageNoteの申請作業と直接の依存関係は無いが、
AdMob・プライバシーポリシーの置き場所などの運用パターンは共通。**公開済みバージョンのメタデータ編集の
制約（マーケティングURLが編集不可など）は、このTimeHackで実際に踏んだ**（`C:\dev\AGENTS.md` 参照）。
