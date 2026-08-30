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

## OBD2 で実際に取れるもの・取れないもの

**2026-08-29に実車で確認した。** データ取得そのものは問題なく動く。

### 取れる項目は車種ごとに違う

規格（SAE J1979）に定義されていても、その車が対応しているとは限らない。
そのため**固定の一覧を見せず、車に問い合わせて判定する**作りにした。

`0100` / `0120` / `0140` … を投げると、4バイトのビットマスクで
「どのPIDに対応しているか」が返る。最上位ビットが問い合わせた番号+1に対応する。
実装は `ObdResponseParser.parseSupportedPids`。

これは表示のためだけではない。**未対応のPIDを毎回読みに行くと応答待ちで
時間を捨てる**ので、対応項目だけに絞ると計器の更新が目に見えて速くなる。

### 総走行距離（オドメータ）はほぼ取れない

実車でも取れなかった。**これは不具合ではない。**
総走行距離は標準PIDにほぼ含まれておらず（`01A6` は定義があるが対応車は少数）、
実際にはメーカー独自のUDS通信（Mode 22 + 独自DID）が要る。
車種ごとにコマンドが違うので、汎用アプリで対応するのは現実的でない。

**手入力に誘導するのが正解。** 画面にもその旨を書いてある。

### 標準で取れることが多いもの

エンジン回転数、車速、冷却水温、吸気温、スロットル開度、エンジン負荷、
空気流量、燃料残量、燃料補正（短期・長期）、点火時期、吸気管圧力、
大気圧、制御モジュール電圧、外気温、油温、燃料消費率、
コード消去後の走行距離、故障コード（Mode 03）。

定義は `ObdPid` にある。増やすときは `decode` の式を SAE J1979 に合わせること。

## OBD2 のデータ保存

**表示するだけでは記録アプリの意味がない**ので、つないでいる間は
自動で端末内のDB（`obd_readings`）に保存する。

- 既定は30秒ごと。設定で 10秒/30秒/1分/5分 から選べる
- **計器の更新（数百ms）ごとには保存しない。** DBが一気に太り、
  後から見返すときも細かすぎて役に立たない
- 燃料残量・油温・電圧は変化が遅いので、計器には出さず保存時だけ読む
- 既定で180日ぶん保持し、それより古いものは接続時に自動削除する。
  生の計測値は無期限に貯める価値が薄く、必要ならCSVに書き出せる
- CSVエクスポートは `obd_readings` を既に含んでいる（`CsvExportKind.obd`）

## OBD2 の自動接続（できること・できないこと）

**一度誤った結論を書いたので、根拠つきで残す。**
最初「アプリ終了状態からの自動接続はiOSでは不可能」と判断したが、**これは誤り**。
バックグラウンドのスキャンにサービスUUIDが要るのは事実だが、
**そもそもスキャンが要らない**。一度つないだ機器は
`retrievePeripherals(withIdentifiers:)` で ID から直接引けるため、
「保存したIDへ接続予約を入れておく」方式が使える。
ライブラリの実装を読まずにプラットフォームの一般論で判断したのが原因。

### 仕組み

車のハンズフリー接続（Bluetooth Classic、OSが管理）とは別物だが、
**利用者から見た挙動は同じにできる**。使っているのは3つ:

| 仕掛け | 役割 |
|:---|:---|
| `retrievePeripherals(withIdentifiers:)` | 保存したIDから機器を引く。スキャン不要 |
| `CBConnectPeripheralOptionEnableAutoReconnect` | 接続要求を保留し、機器が現れたら成立させる |
| `CBConnectPeripheralOptionNotifyOnConnectionKey` | 成立時にアプリをバックグラウンドで起こす |

`universal_ble` はこれらに対応済み（状態復元 `willRestoreState` も実装済み。
`UIBackgroundModes` に `bluetooth-central` があるときだけ有効になる）。
Dart 側では `UniversalBle.connect(id, autoConnect: true, platformConfig: ...)`。

**予約なので待ってはいけない。** 成立は数時間後かもしれない。
`ObdConnection.armAutoConnect` は投げっぱなしにし、成立は
`connectionEvents`（`connectionStream`）で受ける。
アプリ起動時に `lib/app/app.dart` の `initState` から予約を入れ直している。
**OBD2画面を開かなくても効かせるため**、ここに置くのが要点。

予約が成立したときは iOS が接続を済ませているので、`ObdConnection.attach` で
ELM327 の初期化だけ行う。`connectById` を呼ぶと二重に接続要求を出すことになる。

### それでも残る制約

| 状況 | 動くか |
|:---|:---|
| 車の電源が入ったら自動接続・記録開始 | できる（iOS 17以降） |
| バックグラウンドのまま記録継続 | できる |
| アプリ再起動後も予約が生きる | できる（状態復元） |
| **iOS 16以前** | **予約が効かない**（`EnableAutoReconnect` が iOS 17+） |
| **ユーザーが上スワイプでアプリを終了した場合** | **起動されない**（Appleの仕様。回避不可） |

最後の2つは実装で解決できない。特に上スワイプ終了はAppleが意図的に
封じているので、「アプリを終了させないでください」と案内するしかない。

### 自動接続の予約が手動スキャンを壊す（実際に踏んだ）

**接続中のBLE機器は広告（アドバタイズ）を停止する。**
起動時に入れた接続予約が成立して iOS がアダプタを掴むと、その時点で
アダプタは広告を止めるため、**手動スキャンに一切出てこなくなる。**
「OBD2は繋がっているのにアプリでは見つかりません」という形で表面化した。
自動接続の機能そのものが手動接続を壊していた、という関係にある。

塞ぎ方は3つ重ねてある:

1. **手動で探す前に予約を解除する**（`cancelAutoConnect`）。掴んだままでは
   広告が再開しない
2. **覚えているアダプタは広告が無くても一覧の先頭に置く**。IDから直接
   つなげるので、見つからなくても選べば繋がる。**これがあれば同種の原因で
   「選択肢が無い」状態には二度とならない**ので、いちばん効く保険
3. 既に接続済みならスキャンせず初期化（`attach`）だけ行う

**教訓**: BLEで「常時つなぎっぱなし」の機能を足すときは、
**探す経路が死んでいないか**を必ず一緒に確認する。片方だけ実機確認しても
気づけない。

## Bluetooth 機器一覧の並び

電波強度の数値は出さない（一般ユーザーには意味が読み取れない）。
代わりに**強い順に並べる**が、並べ替えには「その時点の強度」ではなく
**それまでの最大値**を使う。電波強度は同じ場所でも常に上下するので、
都度並べ替えると**タップしようとした瞬間に行が入れ替わって誤タップを招く**。
最大値なら下がらないので順番がすぐ落ち着く。

## 課金（IAP）のテストでハマる点

**TestFlight で「ドル表記になる」「購入を押すと設定アプリに飛ばされる」のは
アプリの不具合ではない。** どちらも Sandbox 環境の設定の問題。

### 価格が現地通貨にならない

価格は `ProductDetails.price` をそのまま出している。これは **StoreKit が
サインイン中のApple IDの国に合わせて整形した文字列**なので、
アカウントの国が米国ならドルで出る。

**アプリ側で「¥」に固定してはいけない。** 米国のユーザーには実際ドルで
請求されるので、表示だけ円にすると嘘の金額を見せることになる。

ストア側の設定はAPIで確認できる（基準地域と価格）:

```bash
# /v1/apps/{id}/inAppPurchasesV2 → /v2/inAppPurchases/{id}/iapPriceSchedule
python tool/check_iap.py
```

GarageNote は基準地域 JPN・¥600 で登録済み。ここが正しければアプリ側は無実。

### 購入を押すと設定アプリに飛ばされる

iOS が「Sandboxアカウントにサインインしてほしい」と促している。
アプリには設定を開く処理は無い。

App Store Connect → ユーザーとアクセス → Sandbox → テスター で作成し、
iPhone の **設定 → App Store → 一番下の「Sandboxアカウント」**でサインインする。
**テスターの地域を日本にしないと、上のドル表記が再現する。**

Sandboxテスターの有無はAPIで確認できる（`/v2/sandboxTesters`）。
実際に0人のまま気づかず悩んだことがある。

### 失敗の理由は握りつぶさない

以前は「購入処理でエラーが発生しました」としか出しておらず、
上の状況でも原因が分からなかった。`PurchaseDetails.error?.message` を
拾って画面に出すようにしてある。英語のことがあるが、無いよりずっと良い。

## ビルド / TestFlight（GitHub Actions）

**2026-08-28にCodemagicからGitHub Actionsへ移行した。`codemagic.yaml` は削除済み。**

```bash
gh workflow run "iOS TestFlight" --repo hikuzawa/garage-note --ref main
gh run list --repo hikuzawa/garage-note --limit 3          # 実行状況
gh run watch <run-id> --repo hikuzawa/garage-note          # 完了まで見る
gh run view <run-id> --repo hikuzawa/garage-note --log-failed  # 失敗の原因
```

- ワークフロー: `.github/workflows/ios-testflight.yml`（手動実行のみ）
- Secretsは登録済み（ASC_PRIVATE_KEY / IOS_DIST_CERT_P12 / IOS_DIST_CERT_PASSWORD）
- 署名の設定は `ios/Flutter/Release.xcconfig`（プロファイル名 `garage-note app store`）
- ビルド番号は `github.run_number + 100`。Codemagicで8まで使ったので追い越している
- 広告は既定でGoogleのテスト広告。本番IDを使うときは実行時のチェックボックスをオンにし、
  `ADMOB_BANNER_UNIT_ID` をSecretsに登録する（未登録ならテスト広告のまま）
- 詳しい注意点（署名をxcconfigに書く理由、.p12のMAC問題など）は `C:\dev\AGENTS.md` を参照

確認用スクリプト（ブラウザ不要）:
- `tool/check_testflight.py` … TestFlightに届いたビルド一覧
- `tool/check_review_status.py` … 審査ステータス
- 鍵は `RQCLN4L44P`。**1Password の `release-secrets` Vault にある**
  （`op://release-secrets/app-store-connect-api-key`。`tool/asc_key.py` が読む）。
  以前はGoogleドライブの絶対パスを直接持っていたが、フォルダ構成が変わるたびに
  壊れて実際に詰まった
- **売上・インストール数を取るときは鍵が違う**（Finance権限の `B45992L675`）。
  取り違えても `/v1/apps` などは200を返すので気づきにくい。
  [`ANALYTICS.md`](ANALYTICS.md) の「APIキーの使い分け」を参照

## クラウド（Claude Code on the web）での開発

ブラウザやスマホから、この端末を使わずに開発できる。**ただし手元と同じではない。**
2026-08-30に実際に動かして確かめた結果を書く。

### 何もしないと Flutter が入っていない

クラウドのコンテナは Linux で、Flutter も Dart も入っていない。しかも**コンテナは
使い捨て**なので、セッションが終わると消える。毎回入れ直す必要がある。

そのため `.claude/hooks/session-start.sh`（SessionStart フック）を置いてある。
セッション開始時に自動で走り、SDKの取得と `flutter pub get` まで済ませる。
**バージョンは `.github/workflows/ios-testflight.yml` の `FLUTTER_VERSION` から読む。**
フック側に数字を書くとCIだけ上げたときに黙ってズレるので、そうしていない。

取得から `pub get` まで75秒ほどかかる（1.5GB、実測）。フックは同期実行なので、
その間セッションは始まらない。待ちが気になるなら `{"async": true}` に変えられるが、
**テストを打とうとした時点でまだ入っていない、という事故が起きうる**ので既定は同期。

**「導入済みなら取得しない」の判定は自前の目印ファイルで行っている**
（`$FLUTTER_ROOT/.installed-flutter-version`）。最初はSDK内の `version` ファイルを
見ていたが、**最近のFlutterにはこのファイルが無く**（`bin/cache/flutter.version.json`
に移った）、判定が毎回外れて1.5GBを取り直していた。**速く終わっているつもりで
実際には毎回ダウンロードしていた**、という壊れ方をする。時間を実測して初めて気づいた。

導入後は手元と同じに動く。`flutter analyze` は `No issues found!`、
`flutter test` は195件すべて通ることを確認済み（12秒）。

### できること（実測値つき）

| できること | 実測 |
|:---|:---|
| `flutter analyze` | 通る（16秒） |
| `flutter test` | 通る（195件・12秒） |
| `dart run build_runner build`（Driftのコード生成） | 動く |
| コードの実装・リファクタ | 手元と同じ |
| `flutter build web` | 通る（1分） |
| CI（GitHub Actions）の起動と実行ログの確認 | MCPのツール経由でできる |

**`flutter build web` が通ることと、アプリがWebで動くことは別。**
BLE・課金・広告のプラグインはiOS向けなので、Webでビルドできても
それらの画面は動かない。**コンパイルが通るかの確認以上の意味は無い。**

### できないこと

- **実機・シミュレータでの確認**。Linuxコンテナなので iOS シミュレータは動かない。
  **OBD2のBLE通信、課金（IAP）、画面の見え方は、ここでは確かめられない。**
  TestFlight経由で手元の実機を使うしかない
- **iOSのビルド**。Xcode が無い。ビルドはGitHub Actions の macOS ランナーに任せる
  （このワークフローはクラウドのセッションからも起動できる）
- **`gh` コマンド**。入っていない。GitHub の操作（Actions の起動、実行ログ、PR）は
  MCPのツール経由で行う。できることは同じ

### push すると CI が回る

`.github/workflows/ci.yml` が push のたびに `flutter analyze` と `flutter test` を
走らせる（ubuntuランナー）。**手元の機械が使えない状態で、push したものが
壊れていないかを確かめる唯一の手段**なので消さないこと。

- `.md` だけの変更では回らない（このリポジトリはSTATUS.mdの更新が多い）
- 同じブランチに続けて push すると古い実行は打ち切る
- Flutterのバージョンは `ios-testflight.yml` の `FLUTTER_VERSION` から読む。
  ここでも数字を二重に持たない
- **iOSビルド（`ios-testflight.yml`）は今までどおり手動実行のみ。** あちらは
  macOSランナーで10倍のぶんを消費するので、毎pushで回すものではない

### App Store Connect の鍵は 1Password から読めない

`tool/asc_key.py` は 1Password から読む作りだが、**クラウドのコンテナからは
1Passwordのドメインにそもそも到達できない**。ネットワークポリシーで許可された
宛先しか出られず、`cache.agilebits.com`（`op` の配布元）も `my.1password.com` も
ゲートウェイが403を返す。`op` を入れることすらできない。

**環境変数で渡すのが正解。** `asc_key.py` は環境変数を最優先で見るので、
クラウド環境の設定（claude.ai/code の環境設定）に次の3つを登録すれば、
`tool/check_review_status.py` などがそのまま動く:

| 変数 | 値 |
|:---|:---|
| `ASC_PRIVATE_KEY` | `.p8` の中身をそのまま（`-----BEGIN PRIVATE KEY-----` から） |
| `ASC_KEY_ID` | `RQCLN4L44P` |
| `ASC_ISSUER_ID` | `0d412083-c458-42d8-b76d-44cf17f8c9a0` |

1Passwordに入れておく意味は消えない。**値の置き場所は1Passwordのままで、
そこからコピーして環境変数に登録する**という運用になる（`release-secrets` Vault）。

**この3つはビルド・配信・審査状況用の鍵（`RQCLN4L44P`）である。**
売上・インストール数を取るには Finance 権限の別の鍵（`B45992L675`）が要り、
**2本は交換できない**。しかも `/v1/apps` などはどちらの鍵でも200を返すので、
取り違えても本番のエンドポイントを叩くまで気づけない。詳しくは
[`ANALYTICS.md`](ANALYTICS.md) の「APIキーの使い分け」を見ること。

**しかも、環境変数を登録しても審査ステータスはクラウドから引けない。**
`api.appstoreconnect.apple.com` 自体がネットワークポリシーで塞がれている
（1Passwordと同じく403）。**鍵の問題ではないので、鍵を直しても解決しない。**

代わりに `.github/workflows/asc-status.yml` を手動実行する。GitHub Actions の
ランナーからは到達でき、鍵も Secrets に登録済みなので、`check_review_status.py` と
`check_testflight.py` の出力をそのまま実行ログで読める。クラウドのセッションからも
携帯からも起動できる。

環境変数の登録が無駄になるわけではない。**将来 `api.appstoreconnect.apple.com` を
許可リストに足せば**、スクリプトをそのまま直接叩けるようになる。

`asc_key.py` の探す順番は **環境変数 → 1Password → `ASC_KEY_PATH`** の3つだけ。
**「よくある場所の .p8 を勝手に探す」処理は持たせていない。** 以前は
Googleドライブ上の絶対パスを決め打ちしていたが、フォルダを整理するたびに壊れた。
ファイルから読ませたいときは `ASC_KEY_PATH` で明示する。

見つからないときは**空のまま進まずにその場で止まり**、クラウド用・手元用それぞれの
設定方法を出す。空文字で通すと、ずっと後で「401が返る」という分かりにくい形で失敗する。

### PyJWT が panic する（クラウド固有）

コンテナに最初から入っている Debian 版の `cryptography` は壊れていて、
`import jwt` すると `pyo3_runtime.PanicException: Python API call failed` で落ちる。
`import cryptography` だけなら通るので、原因が分かりにくい。

PyPI から入れ直せば直る。フックでこれも行っている:

```bash
pip install --break-system-packages --ignore-installed "pyjwt>=2.8" "cryptography>=42"
```

`--ignore-installed` が要る。付けないと「Debianが入れたので消せない」と言って失敗する。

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
