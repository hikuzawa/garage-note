# GarageNote（ガレージノート）

車・バイクなど「乗り物」の維持管理をまとめて記録・通知するアプリ（iOS / Android / Web）。

車検・点検・消耗品交換・保険更新といった期限のあるものを1つに集約し、
給油記録から燃費と維持費を自動集計する。

## 仕様書

設計ドキュメントは Google ドライブ側にある。

```
G:\マイドライブ\仕事\事業\dev\車管理\docs\
```

| # | 内容 |
|---|---|
| 01 | プロダクト概要 |
| 02 | 機能仕様（画面一覧・各機能の詳細） |
| 03 | データモデル |
| 04 | **計算ロジック**（燃費・交換時期予測・車検日・コスト集計） |
| 05 | 消耗品マスタ |
| 06 | アフィリエイト設計 |
| 07 | 技術スタック |
| 08 | ロードマップ |
| 09 | **車種カタログ**（データ構造と更新手順） |

実装を変えるときは、まず 04 を読むこと。このアプリの中身はほぼそこに集約されている。

## 開発

```bash
flutter run -d chrome
```

```bash
flutter analyze && flutter test
```

Drift のテーブル定義を変えたらコード生成を回す。

```bash
dart run build_runner build
```

## 構成

```
lib/
├── app/          テーマ・ルーティング・Riverpod のプロバイダ
├── core/         日付・書式のユーティリティ
├── data/         Drift のテーブル / DAO / リポジトリ
├── domain/       enum・消耗品カタログ・車種カタログ・★純粋関数の計算ロジック
├── features/     画面
└── services/     通知・バックアップ・アフィリエイトリンク

assets/
└── catalog/vehicle_catalog.json   車種カタログ（新型車が出たらここを更新）
```

`domain/services/` は Flutter にも Drift にも依存しない。だから速くテストできる。
ここに `import 'package:flutter/...'` を書かないこと。

## リリースビルド

アフィリエイトタグはソースに含めず、ビルド時に注入する。

```bash
flutter build appbundle --release --dart-define=AMAZON_ASSOCIATE_TAG=yourtag-22
```

タグを入れる前に、Amazon アソシエイト・プログラムでの**アプリ媒体の承認**が必要。
詳細は仕様書 06 を参照。

## 既知の制約

- **iOS の実機ビルド・App Store 申請には macOS が必要。** 現在は Windows 環境のため、
  iOS 対応コードは含むが実ビルドは未実施。
- アプリ名 / パッケージ ID `jp.garagenote.garage_note` は仮。ストア申請前に確定させる。
- テストを強制終了すると `flutter_tester.exe` が残り `sqlite3.dll` をロックする。
  次のビルドが失敗したらプロセスを落としてから再実行する。
