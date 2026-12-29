# GarageNote — 現在の状況とここまでの作業ログ

**最終更新: 2026-12-29（v1.1.0 ビルド110［本番広告］＋マーケティングURL設定済みで App Store Review 提出完了・`WAITING_FOR_REVIEW`）**

コンテキストがリセットされた後にこのプロジェクトを再開するときは、まずこのファイルを読むこと。
恒久的な技術知見（Flutter/Windows/App Store Connectの落とし穴など）は
[`AGENTS.md`](AGENTS.md)（このプロジェクト固有）と [`C:\dev\AGENTS.md`](../AGENTS.md)
（全プロジェクト共通）にまとめてある。**このファイルは「今どこまで進んだか」の記録、
あちらは「同じ罠に何度も落ちないための一般知識」という役割分担。**

> **いま何をすべきか**は末尾の「[次のセッションで最初にやること](#次のセッションで最初にやること)」を見ること。
> 一行でいうと: **v1.1.0（ビルド110 / `VALID` / 本番 AdMob バナーユニットID反映済み / マーケティングURL `https://hikuzawa.github.io/garagenote-support.html` 設定済み）を App Store Review へ提出完了（`WAITING_FOR_REVIEW`・`AFTER_APPROVAL` 自動公開）。
> 審査通過・公開後に AdMob 側の `app-ads.txt` 確認が自動で通る（または「アップデートを確認」で完了する）。**

## 開発の基本コマンド

```bash
flutter analyze                                   # 解析（CIでも同じものが走る）
flutter test                                      # テスト（現在209件）
dart run build_runner build                       # Drift のコード生成（テーブルを変えたら必須）
python tool/check_testflight.py                   # TestFlightに届いたビルド一覧
python tool/check_review_status.py                # App Storeの審査ステータス
python ~/.claude/skills/app-store-analytics/scripts/fetch_metrics.py --app 6801451120  # 公開後の数字
gh workflow run "iOS TestFlight" --repo hikuzawa/garage-note --ref main   # ビルド＆TestFlight配信
```

リリース後の改善サイクル（何を見て何を判断するか）は [`ANALYTICS.md`](ANALYTICS.md) にある。

**push すると CI（`.github/workflows/ci.yml`）が `flutter analyze` と `flutter test` を回す。**
手元の機械が使えないクラウドからの作業では、これが唯一の確認手段になる。

**クラウド（Claude Code on the web / iOSアプリ）から作業するときは、上のコマンドのうち
`gh` が使えない**（GitHubの操作はMCPのツール経由）。鍵の渡し方を含め、
[`AGENTS.md`](AGENTS.md) の「クラウドでの開発」を先に読むこと。

**`flutter test` を強制終了すると `sqlite3.dll` がロックされて次のビルドが必ず失敗する。**
「Flutter failed to delete file」が出たら `taskkill //F //IM flutter_tester.exe` で解消する
（詳細は `C:\dev\AGENTS.md`）。

## 次のリリース（v1.1）で作っているもの

**2026-12-29時点: 本番広告ビルド **110**（`use_production_ads=true` / `ADMOB_BANNER_UNIT_ID` 注入済み / `VALID`）を `v1.1.0` に紐付け、マーケティングURL（`https://hikuzawa.github.io/garagenote-support.html`）設定のうえ App Store Review へ提出済み（`WAITING_FOR_REVIEW` / `AFTER_APPROVAL`）。**

実機での確認状況:

| 項目 | 状態 |
|:---|:---|
| v1→v2のDB移行（既存データが残るか） | ✅ 実機で確認済み。記録は消えていない |
| CSVエクスポート（文字化けしないか） | ✅ 実機で確認済み。日本語も正常 |
| OBD2のデータ取得（実車） | ✅ 2026-08-29に確認。値は問題なく取れた |
| 総走行距離（オドメータ） | ⚠️ 取れない。**不具合ではない**（標準PIDに無く独自通信が要る） |
| **自動接続・自動記録・バックグラウンド記録** | ⏳ **未確認。ビルド109で要確認** |
| **課金（Sandbox）** | ⏳ **未確認。Sandboxテスターが0人のため試せていない** |
| **UI全面刷新（5タブ・デュアル進捗バー・コスト分析・設定刷新）** | ⏳ **未確認。ビルド109で要確認** |
| **愛車アイコンスタジオ＆iOS 17+ Vision自動背景切り抜き** | ⏳ **未確認。iOS 17+ 実機（ビルド109）で要確認** |
| **クルマ点検カルテ連携＆`garagenote://` ディープリンク** | ⏳ **未確認。実機（ビルド109）で要確認**（Web側 `https://kuruma-karte.pages.dev` は本番反映済み） |

### 審査の状況（重要）

**一度 v1.1.0 を審査に提出したが、取り下げた。**

ビルド105で実機確認したところ「OBD2は接続しているのにアプリでアダプタが
見つからない」という不具合が判明した。原因は今回入れた自動接続の予約で、
**接続中のBLE機器は広告を止めるため手動スキャンに出てこなくなる**というもの
（詳細は `AGENTS.md`）。承認され次第そのまま自動公開される設定だったので、
公開前に提出をキャンセルした。

2026-12-29 に `asc-submit.yml`（run `52417838541`）経由で以下を完了し、`v1.1.0` を **App Store Review へ提出済み（`WAITING_FOR_REVIEW` / `AFTER_APPROVAL`）**:

- マーケティングURLを `None` → `https://hikuzawa.github.io/garagenote-support.html` に設定（AdMob `app-ads.txt` 確認用）
- `v1.1.0` の紐付けビルドを `105` → **`110`**（`VALID` / 本番 AdMob バナーユニットID反映済み）に差し替え
- 新規 submission `a1974b1e-8862-44e4-ab76-123a7e6d0349` を作成して提出（`WAITING_FOR_REVIEW`）

※ `v1.1.0` の公開方式は `AFTER_APPROVAL`（承認後に自動公開）。本番広告の誤タップ防止のため、自分の端末での広告クリックはしないこと。
※ AdMob の `app-ads.txt` 確認は `v1.1.0` 公開後に App Store 側のマーケティングURLが反映されてから通過する。

審査通過後／実機で確認する項目:

1. OBD2画面を開くと前回のアダプタに自動接続されるか
2. されない場合、「探す」の一覧の**先頭に前回のアダプタが出る**か（出れば必ず繋がる）
3. 接続後にリアルタイム表示・対応項目の一覧・自動記録が動くか
4. 刷新された5タブUI・愛車アイコンスタジオ（iOS 17+ Vision自動背景切り抜き）・`garagenote://import?slug=levorg-vn5` ディープリンクが正常に動作するか

**ビルドは GitHub Actions で行う（Codemagicから移行済み）。**
`gh workflow run "iOS TestFlight" --repo hikuzawa/garage-note --ref main` で起動できる。
Secretsは登録済み（ASC_PRIVATE_KEY / IOS_DIST_CERT_P12 / IOS_DIST_CERT_PASSWORD）。

### OBD2アダプタ対応

Bluetooth（BLE）のELM327アダプタに接続して、車から直接データを読む。
設定 →「OBD2アダプタ」から開く（`lib/features/obd/`）。

- リアルタイム計器（回転数・車速・水温・スロットル開度・エンジン負荷・吸気温）
- 総走行距離の取り込み → `OdometerSource.obd` として記録に反映
- 故障コード（DTC）の読み取り・保存・消去
- 「今の値を記録する」で計測値のスナップショットを保存

**⚠️ 実車とアダプタが無いため、通信部分は一度も動作確認していない。**
実機で試すときは以下の順で切り分けること:

1. アダプタが見つからない → Bluetoothがオンか、アダプタの電源（車のキーON）
2. 接続はできるが値が来ない → エンジンをかける。それでもダメなら
   `ObdConnection._start()` の初期化コマンドを疑う
3. 値は来るがおかしい → `obd_protocol.dart` の解釈ロジック。
   ただし**ここは18件のテストで固めてある**ので、まず通信側を疑う方が早い
4. 総走行距離が取れない → **これは正常なことが多い。** 標準PID（01A6）に
   対応していない車種が多く、メーカー独自コマンドが必要。手入力に誘導している

構成:
- `services/obd/obd_protocol.dart` — 通信手段を知らない純粋な解釈ロジック（テスト済み）
- `services/obd/obd_connection.dart` — BLE通信。**ここは未検証**
- `features/obd/obd_controller.dart` — 状態管理（Riverpod Notifier）
- `features/obd/obd_screen.dart` — 画面

**BLEライブラリの選定に注意**: `universal_ble`（BSD 3-Clause）を使っている。
より有名な `flutter_blue_plus` はv2から**商用利用に有料ライセンスが必要**で、
広告と課金のある本アプリでは条件を満たさない。安易に差し替えないこと。

### CSVエクスポート

設定 →「バックアップと復元」→「書き出し（CSV）」。
給油・整備・その他費用・走行距離・OBD2記録を種類ごとにCSVにして、
`share_plus` でメールやファイルアプリに渡す（`services/csv_export_service.dart`）。

既存のJSONバックアップとは目的が違う（あちらは復元用、こちらは表計算で読む用）。
ExcelのためBOM付きUTF-8で出す。**実機で文字化けしないことを確認済み（2026-08-28）。**

### DBスキーマ v2

`obd_readings` と `obd_trouble_codes` を追加した。**v1はApp Store公開済みなので、
`onUpgrade` でテーブル追加だけを行い、既存データを触らない。**
`test/data/migration_v1_to_v2_test.dart` で、v1のDBを開いても記録が消えないことを確認済み。
**実機でも1.0.0からの上書きインストールで記録が残ることを確認済み（2026-08-28）。**

### v1.1をリリースする前にやること

1. **実車でOBD2の動作確認**（上記の切り分け手順を参照）← いまここ
2. App Store Connectでバージョン1.1を作成し、説明文（新機能の紹介）を更新
   - スクリーンショットは既存のままでも出せるが、OBD2画面を足すなら
     `store_assets/` の作り方を参照
3. **Bluetooth権限の審査説明**: iOS版は `NSBluetoothAlwaysUsageDescription` を
   追加済み。審査で用途を聞かれる可能性があるので、OBD2アダプタとの通信である旨を
   App Reviewのメモに書いておくとよい。**アダプタが無いと審査担当が機能を試せない**ため、
   「OBD2アダプタが必要な機能である」と明記しておく方が安全
4. Android版を出すなら、AdMobのAndroidアプリ作成とテストIDの差し替えが別途必要

### 将来の宿題: iOS 15.0 への引き上げ

TestFlightへのアップロード時にAppleから警告が出ている:

> MinimumOSVersion too low. This app has a MinimumOSVersion of 13.1.
> Starting in Spring 2027, all iOS apps must have a MinimumOSVersion of 15.0 or later.

**2027年春以降はiOS 15.0未満のアプリをアップロードできなくなる。** それまでに
`ios/Flutter/AppFrameworkInfo.plist` と `ios/Runner.xcodeproj/project.pbxproj` の
`IPHONEOS_DEPLOYMENT_TARGET` を 15.0 に上げる（今回13.0→13.1に上げたのと同じ箇所）。

- **iOS 27 SDK / Xcode 27 対応（2027年4月以降）**: ビルド109のアップロード時に `altool` 警告 `90725`（「iOS 26.5 SDK / Xcode 26.6 でビルド済み。2027年4月以降は iOS 27 SDK / Xcode 27 以降が必要」）が出ている。現時点では提出・配信に支障なし。

## 今の状態（要約）

- **App Store審査: 通過済み（`READY_FOR_DISTRIBUTION` / `READY_FOR_SALE`）**
  - 確認方法: `python tool/check_review_status.py`（APIキーが要る。下記「確認用スクリプト」参照）
  - 2回却下された後、3回目の提出でIAPとアプリバージョンを正しく束ねて再提出し、承認された
    （詳細は下の「審査却下の経緯」）
- 公開中のビルド: **8**（バージョン1.0）+ アプリ内購入 `Pro（買い切り）`
  - このビルドだけ Codemagic で作った。以降は GitHub Actions（ビルド番号は101〜）
- **配信国設定を2026-08-24に修正した**（下記「配信国が未設定でApp Storeに並ばなかった件」）。
  175か国すべてで配信可能に設定済み。Apple側の反映に最大24時間かかるので、
  **App Storeで実際に検索して表示されるか確認すること。**
- v1.0は公開済み（App Storeで配信中）。
- 次にやること: v1.1（OBD2・CSVエクスポート）の実車確認とストア提出。
  Android版は未着手（下記「未着手・保留中の項目」）。

## 配信国が未設定でApp Storeに並ばなかった件（2026-08-24に発覚・修正）

審査には通っていたのに、バージョンページに
**「このアプリはApp Storeの配信から削除されました。価格および配信状況に移動して、App Storeに
再度追加してください。」** と表示され、App Storeに並んでいなかった。

原因は「価格および配信状況」ページの**「アプリの配信状況」（配信する国・地域）が空だったこと**。
価格（$0.00）は設定していたが、配信国は別項目で、未設定のままだった。
「配信状況の設定」ボタンだけが表示されている状態＝未設定、という分かりにくいUIになっている。

対応: 「配信状況の設定」→「すべての国または地域」（175か国）→「確認」で設定完了。
警告メッセージが消え、各国が「配信可能を処理中」に変わった。**反映まで最大24時間。**

**教訓（`C:\dev\AGENTS.md` にも追記済み）: 審査通過＝公開ではない。**
価格設定とは別に配信国の設定が要る。次のアプリでも、提出前に
「価格および配信状況」で「配信状況（NNN個の国または地域）」と国数が表示されているか目視確認すること。

## アプリの基本情報（頻繁に使う値）

| 項目 | 値 |
|---|---|
| 正式名 | GarageNote 車・バイクの整備手帳 |
| Bundle ID | `com.hikuzawa.garagenote` |
| App Store Connect Apple ID | `6801451120` |
| リポジトリ | `C:\dev\garage-note`（GitHub: `hikuzawa/garage-note`, ブランチ `main`） |
| ビルド | GitHub Actions `.github/workflows/ios-testflight.yml`（手動実行） |
| IAP 商品ID | `com.hikuzawa.garagenote.pro`（非消耗型、¥600） |

他の詳細（AdMob ID、公開ページURLなど）は [`AGENTS.md`](AGENTS.md) を参照。

## 確認用スクリプト（ブラウザ不要）

App Store Connectにブラウザでログインし直さなくても、以下でAPI経由で直接状況を確認できる:

```bash
# 審査ステータス（却下/審査待ち/承認済みなど）
python tool/check_review_status.py

# TestFlightに届いているビルド一覧
python tool/check_testflight.py
```

**クラウド（Claude Code on the web）からはこの2つを直接叩けない。**
`api.appstoreconnect.apple.com` がネットワークポリシーで塞がれているため。
代わりに GitHub Actions の「App Store 状況の確認」ワークフロー
（`.github/workflows/asc-status.yml`）を手動実行すると、同じ出力が実行ログで読める。

どちらも `RQCLN4L44P` の鍵を使う。**保管は1Passwordに移行済み**
（`op://release-secrets/app-store-connect-api-key`。`tool/asc_key.py` が読む）。
以前はGoogleドライブの絶対パスを直接持っていたが、フォルダが再編成されるたびに
壊れて実際に詰まったため、そうしなくなった。

**売上・インストール数を取るときは鍵が違う**（Finance権限の `B45992L675`）。
取り違えても `/v1/apps` などは200を返すので気づきにくい。[`ANALYTICS.md`](ANALYTICS.md) を参照。

クラウド（Claude Code on the web）では1Passwordに到達できないので、環境変数で渡す。
[`AGENTS.md`](AGENTS.md) の「クラウドでの開発」を参照。

Windows/Git BashのコンソールがUTF-8でないと、スクリプトの日本語出力が文字化けすることがある
（実害はない。文字化けしていても中身のステータス文字列 `WAITING_FOR_REVIEW` 等は英語なので読める）。

## 審査却下の経緯（3往復あった）

### 1回目の却下（Guideline 2.1(b) + 2.1）

初回提出（ビルド7）が2つの理由で却下された:

1. **IAPが審査に含まれていない**: `Pro（買い切り）` を保存はしたが「審査用に追加」ボタンを
   押し忘れていた。
2. **ATT許可ダイアログが実機で表示されない**: `Info.plist` に `NSUserTrackingUsageDescription`
   を入れていたが、実際にATT許可を要求するコード（`app_tracking_transparency` 等）を実装して
   いなかった。GarageNoteはトラッキングを行わないアプリなので、ダイアログを実装する方向ではなく
   **このキーごと削除する**のが正しい対応と判断した。

対応:
- `ios/Runner/Info.plist` から `NSUserTrackingUsageDescription` を削除（コミット `c2e0393`）
- 新ビルド（**8**）を作成・TestFlightにアップロード（当時はCodemagic）
- アプリのバージョンで使用ビルドを 7→8 に切り替え
- App Store Connectの「アプリのプライバシー」で、デバイスID・広告データの
  「トラッキング目的に使用」を「いいえ」に修正して公開
  - ここでハマった: ビルド7（トラッキング文言あり）が選択されたままだと、プライバシー申告を
    「トラッキングしない」に変更しても**警告バナーが出て保存できない**（クリックしても無反応、
    というわかりにくい壊れ方をした）。**先にビルドを8に差し替えてから**この修正をやり直したら
    通った。
- IAP「Pro（買い切り）」を審査に提出（「審査用に追加」ボタンを押した）
- 「App Reviewに再提出」で再送 → **これが2回目の却下の原因になった（下記）**

### 2回目の却下（Guideline 2.1(b) 再発）

却下理由は1回目と同じ「IAPが審査に含まれていない」。IAP自体は「審査準備完了」状態だったのに、
なぜ再発したか:

**却下されたバージョンを「審査内容を更新」→「App Reviewに再提出」の一発ボタンで再送すると、
そのバージョン単体だけの提出スレッドが作られ、別の「下書き」に入っていたIAPが一緒に含まれない。**
これがApp Store Connectの分かりにくい仕様（バグに近い挙動）だった。

対応（3回目の提出、成功した手順）:
1. 却下された提出（App Review > 提出内容の行）を開き、**「提出をキャンセル」**でいったん取り下げる
2. バージョンページに戻ると「審査用に追加」ボタンが復活する。押すと
   「既存の下書き（IAPが入っている方）」か「新しい提出物を作成」かを選ぶドロップダウンが出る。
   **既存の下書きを選ぶ**
3. 「提出準備完了の項目」にバージョンとIAPの**両方（2件）**が並んだことを確認してから
   「審査へ提出」を押す → 「2項目が提出されました」と表示され成功

以降このスクリプトで確認: `python tool/check_review_status.py` → `WAITING_FOR_REVIEW`

**次に同じ却下（IAPが含まれない）が起きたら、いきなり「App Reviewに再提出」を押さず、
必ずこの3回目の手順（提出をキャンセル→既存の下書きを選んで審査用に追加）を使うこと。**
詳細は [`AGENTS.md`](AGENTS.md) と [`C:\dev\AGENTS.md`](../AGENTS.md) にも一般化して書いてある。

## 作業ログ（新しい順）

### 2026-12-28〜29: UI全面刷新・愛車アイコンスタジオ・クルマ点検カルテ相互連携とTestFlightビルド109配信

1. **Stitch MCP で10画面を設計・レビュー後、UI全面刷新を実装**:
   - `#2C5F8D` / `#F5F7FA` / 等幅数字の計器盤テーマ（`lib/app/theme.dart`、`lib/app/shell.dart`、`lib/features/shared/widgets.dart`）
   - ホーム・給油・整備（デュアル進捗バー）・コスト分析・車両詳細・設定の各画面を刷新（`NSUserTrackingUsageDescription` 未追加、`universal_ble` 維持、Drift スキーマ変更なし）
2. **愛車アイコンスタジオ＋iOS 17+ Vision 自動背景切り抜きを実装**:
   - `lib/features/vehicles/vehicle_icon_studio_screen.dart`、`lib/services/vehicle_icon_service.dart`
   - `ios/Runner/AppDelegate.swift`（`com.hikuzawa.garagenote/vehicle_icon` MethodChannel で `VNGenerateForegroundInstanceMaskRequest` を実行し、iOS 17未満・非対応環境ではフォールバック）
3. **「クルマ点検カルテ（kuruma-karte.pages.dev）」との相互連携を実装**:
   - 同梱50型式カタログ `assets/catalog/kuruma_karte_50.json` と `lib/domain/models/kuruma_karte_catalog.dart`、`lib/features/synergy/kuruma_karte_screen.dart`
   - `ios/Runner/Info.plist` に `garagenote://` URLスキーム（`garagenote://import?slug=...`）を登録し、車両登録フォームのプリフィルに対応
   - Web 側（`/home/hikuzawa/projects/kuruma-karte`、ローカルコミット `44dbdd7`）に GarageNote 相互送客カード・1タップ仕様コピーを追加し、`https://kuruma-karte.pages.dev` へ本番デプロイ済み
4. **検証・配信**:
   - `main` マージ（`42787bb`）、CI（run `52397457736`）成功（`flutter analyze` 0件、`flutter test` 209件通過）
   - `iOS TestFlight`（run `52397456087`、`use_production_ads=false`）成功、**ビルド109** をアップロード
   - `asc-status.yml`（run `52409594543`）で、バージョン `1.0` = `READY_FOR_DISTRIBUTION`、`1.1.0` = `DEVELOPER_REJECTED`、ビルド **109** = `VALID`（有効期限 `2027-03-28`）を確認
5. **本番広告ビルド（110）を作成・アップロード**:
   - ビルド109がテスト広告（`use_production_ads=false`）のままだったため提出を取り下げ、`ADMOB_BANNER_UNIT_ID` を GitHub Actions Secrets に登録
   - `iOS TestFlight`（run `52415479213`、`use_production_ads=true`）成功（ログ確認: `広告: 本番のユニットIDを使います` / **ビルド110** / `UPLOAD SUCCEEDED`）
   - `asc-status.yml`（run `52416289749`）で `1.1.0` = `DEVELOPER_REJECTED`（取り下げ確認済み）を確認。アップロード直後（約1分）のためビルド110は Apple 側反映待ち
6. **App Store Connect API でメタデータ更新・ビルド差し替え・提出を完了**:
   - `tool/asc_submit.py` と `.github/workflows/asc-submit.yml` を追加し、`asc-submit.yml`（run `52417838541`）を実行
   - `[ja]` `marketingUrl` を `None` → `https://hikuzawa.github.io/garagenote-support.html` に設定（AdMob `app-ads.txt` 確認用）
   - `v1.1.0` の紐付けビルドを `105` → **`110`**（`VALID`）に差し替え
   - `reviewSubmissions`（`a1974b1e-8862-44e4-ab76-123a7e6d0349`）を作成・提出し、**`appVersionState = WAITING_FOR_REVIEW`**（`releaseType = AFTER_APPROVAL`）を確認
   - ※ AdMob 側の `app-ads.txt`（`https://hikuzawa.github.io/app-ads.txt`）自体は `HTTP 200`・内容一致で正常。`v1.1.0` 公開後にマーケティングURLが App Store に反映されると確認が通る

### 2026-08-28: v1.1（OBD2・CSVエクスポート）の実装とTestFlight配信

1. **CSVエクスポートを実装**（`services/csv_export_service.dart`）。
   テストで2件のバグを検出して修正した:
   - 日時がUnix秒（`1785547800`）のまま出ていた。`customSelect` は生の行を返すため
     Driftの型変換が効かない。SQL側で `strftime` を使って直した
   - bool列が 0/1 で出ていたので、SQL側で `CASE WHEN ... THEN '〇'` に変えた
2. **OBD2を実装**（`services/obd/`, `features/obd/`）。
   通信手段を知らない解釈ロジック（`obd_protocol.dart`）を切り出し、18件のテストで固めた。
   ここでもテストがバグを検出した:
   - Mode 03（故障コード読み取り）の応答で、先頭の「コード数」バイトを読み飛ばしておらず、
     件数とコードの前半をくっつけた値を1つのコードとして誤読していた
3. **BLEライブラリの選定でライセンス問題を回避**。最初に入れた `flutter_blue_plus` が
   v2から商用利用に有料ライセンスが必要と判明（条文に "commercial use by individuals"）。
   広告と課金のある本アプリは該当するため、`universal_ble`（BSD 3-Clause）に差し替えた
4. **DBスキーマをv2に上げた**。v1が公開済みのため `onUpgrade` で追加だけ行い、
   実際にv1のDBファイルを作って開き直すテストを書いた
5. **ビルドをCodemagicからGitHub Actionsへ移行**（姉妹アプリ yuimaru と同じ構成に揃えた）。
   `codemagic.yaml` は削除。CIで3回失敗してから通った:
   - 1回目: `flutter analyze` が `build/ios/SourcePackages` に展開された依存パッケージの
     テストコードまで解析していた → `analysis_options.yaml` で `build/**` を除外
   - 2回目: `universal_ble` がiOS 13.1以上を要求 → 最低バージョンを13.0→13.1に引き上げ
   - 3回目: 成功。ビルド103をTestFlightへ配信
   - **どちらの失敗も、手元がWindowsでiOSビルドをしないため事前に検出できない種類のもの**
6. **実機で確認**: DB移行（既存データが残る）とCSVエクスポート（文字化けなし）はOK。
   OBD2は2026-08-29に実車で確認予定

### 2026-08-14〜24: v1.0のApp Store申請と公開

1. App Store Connectの必須項目のうち埋まっていなかったもの（価格$0.00、iPad 13インチの
   スクリーンショット、コンテンツ配信権、カテゴリ、アプリのプライバシー全体）を発見して埋めた
2. iPad用スクリーンショットは、Flutter Webアプリがサンドボックス環境で起動しない不具合が
   あったため、既存のiPhoneスクリーンショット（実写）をiPad寸法のダークキャンバスに合成する形で
   代替した（`store_assets/ipad-13inch/`）
3. アプリ内購入の審査用スクリーンショットは、Canvas 2D APIでPro購入画面のモックアップを
   直接描画して用意した（`store_assets/` 内、実機キャプチャではない点に注意 —
   実際のUIとは細部が異なる可能性がある）
4. 初回の審査提出に成功（この時点では却下前）
5. 姉妹アプリTimeHackのAdMob `app-ads.txt` 検証エラー対応を試みたが、公開済みバージョンの
   マーケティングURLが編集不可（新バージョンが要る）と判明し、実際のトラフィックが週2リクエストと
   低いため**対応を保留**（ユーザー了承済み）
6. 1回目の却下 → 上記の対応 → 2回目の却下 → 上記の対応 → 3回目の提出で成功、審査待ち
7. `C:\dev\AGENTS.md`（全プロジェクト共通の教訓）と `garage-note/AGENTS.md`
   （このプロジェクト固有の情報）を新規作成・整備。Claude Code (`CLAUDE.md` が `@AGENTS.md` を
   import) とCodex（`AGENTS.md` を直接読む）の両方が同じ内容を読めるようにした

## 未着手・保留中の項目

- **OBD2の実車確認**（最優先。2026-08-29予定）
- **分析**（[`ANALYTICS.md`](ANALYTICS.md) 参照）: 数字は Claude のスキル
  `app-store-analytics` で取得できる。**GarageNote の新規インストールは累計0件**
  （2026-08-29時点、公開5日）。参考: 姉妹アプリ TimeHack は累計114件。
  - 数字が0なのは出来の問題ではなく**見つけられていない**問題。ASO見直しが先
  - **9月がまるひと月ぶんの最初の判断材料**になる（TimeHackは初月13件だった）
  - 数字の読み違いを2回やっている（全アプリ合計・直近を累計と誤認）。
    詳細と再発防止は `ANALYTICS.md` 冒頭の注意書きを読むこと
  - アプリ内の行動分析は「入れる方向で検討」中。**プライバシーポリシーの書き換えと
    ストア申告の修正が前提**なので、着手前に `ANALYTICS.md` の該当節を読むこと
- **Android版**: AdMobのAndroidアプリが未作成（`AndroidManifest.xml` はまだGoogleのテスト用ID）。
  Google Play Console用のIAP商品も未作成。Android版を配信する予定になったら着手。
- **TimeHackのマーケティングURL**: 保留中（低優先度、ユーザー了承済み）。対応する場合は
  新しいアプリバージョンを作る必要がある（`C:\dev\AGENTS.md` 参照）。
- **iOS 15.0への引き上げ**: 2027年春まで（上記「将来の宿題」参照）。

## 次のセッションで最初にやること

**いまの状況: v1.1.0（ビルド **110** / 本番広告 / `VALID` / マーケティングURL設定済み）を App Store Review へ提出済み（`WAITING_FOR_REVIEW` / `AFTER_APPROVAL`）。
次の確認ポイント: (1) 審査ステータス（`asc-status.yml` で確認）、(2) 公開後の AdMob `app-ads.txt` 確認完了（公開後に自動クロール、または「アップデートを確認」を押す）。**

ユーザーには次の点を確認してもらう:

1. OBD2画面を開くと前回のアダプタに自動でつながるか
2. つながらない場合、「探す」の一覧の先頭に前回のアダプタが出るか
3. 接続後にリアルタイム表示・対応項目の一覧・自動記録が動くか
4. iOS 17+ 実機で愛車アイコンスタジオの自動背景切り抜き（Vision）と保存・反映が正常に動くか
5. `https://kuruma-karte.pages.dev/car/levorg-vn5/` から `garagenote://import?slug=levorg-vn5` を開いて登録フォームへプリフィルされるか
6. 刷新された5タブ・デュアル進捗バー・コスト分析・点検カルテ連携画面に表示崩れがないか

報告に応じて動く:

| ユーザーの報告 | やること |
|:---|:---|
| 「動いた」 | v1.1のストア提出へ進む（下記の再提出手順） |
| 「アダプタが見つからない」 | **まず一覧の先頭を見てもらう。** 覚えているアダプタは広告が無くても先頭に出るので、そこから繋がるはず。出ていないなら `obdLastDeviceId` が保存されていない。**接続中は広告が止まる件は対処済み**（`AGENTS.md` 参照）なので、同じ原因を疑い直さないこと |
| 「接続はできるが値が来ない」 | エンジンをかけてもらう。それでも駄目なら `ObdConnection._start()` の初期化コマンド（`elmInitCommands`）と、応答の終端判定（`>` を待っている）を疑う |
| 「値がおかしい」 | `obd_protocol.dart` の解釈。ただし18件のテストで固めてあるので、まず通信側（応答の切れ方、複数行の連結）を疑う方が早い |
| 「総走行距離が取れない」 | **正常な可能性が高い。** 標準PID（01A6）非対応の車種が多い。手入力に誘導する作りになっているので、そのままでよい |

修正したら:
```bash
git push origin main
gh workflow run "iOS TestFlight" --repo hikuzawa/garage-note --ref main
```
でTestFlightに再配信できる（ビルド番号は自動で増える）。

**ストア提出まで進む場合は、審査で2回却下された経緯（下記）を必ず読んでから。**
特にIAPの提出手順を間違えると同じ却下を繰り返す。

### v1.1.0 の再提出手順

**バージョン1.1.0はApp Store Connect上に作成済み**で、説明文・新機能テキスト・
審査メモ・連絡先・暗号化申告まで設定してある。IAPは承認済みなので今回は含めない。

**本番広告ビルド `110` は作成・アップロード済み**（`ADMOB_BANNER_UNIT_ID` 登録済み・`use_production_ads=true`）。
再ビルドは不要。App Store Connect でビルド `110` が選択可能になってから、やることは**ビルドの差し替え（109 → 110）と提出のみ**:

1. `/v1/builds?filter[app]=6801451120&filter[version]=<番号>` で新しいビルドのIDを引く
2. `PATCH /v1/appStoreVersions/<バージョンID>/relationships/build` で紐付け直す
3. `POST /v1/reviewSubmissions`（アプリを指定）→ `POST /v1/reviewSubmissionItems`
   （バージョンを指定）→ `PATCH /v1/reviewSubmissions/<ID>` に `{"submitted": true}`

取り下げるときは同じ `PATCH` で `{"canceled": true}`。
**公開方法は「承認後に自動公開」**なので、不具合があるまま通ると即公開される。
不安があるなら取り下げてから直すこと（実際にそうした）。
