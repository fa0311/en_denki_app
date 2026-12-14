<div align="center">
  <img src="assets/branding/app_icon.png" alt="enでんき明細" width="120" />

# enでんき明細

enひかり電気のご利用明細 (電気料金・使用量) を、スマートフォンから見やすく確認するための Android アプリです。

</div>

> [!NOTE]
> 株式会社縁人とは関係のない非公式アプリです。

## Features

- **最新月の料金をひと目で** — 合計金額・使用量・実質単価 (円/kWh)・前月比
- **推移グラフ** — 月ごとの料金 / 使用量 (サイトに残っている過去 24 か月分)
- **内訳** — 基本料・ご利用料金・再エネ賦課金・値引きなどを割合つきで表示
- **月ごとの明細** — 左右スワイプで前後の月へ、前月・前年同月との比較
- **お知らせ** — enひかり電気からのお知らせ一覧
- **新着通知** — 新しい月の明細が出たら通知 (約 6 時間おきに端末が確認)
- **オフライン表示** — 最後に取得した内容を保存して即表示
- Material You (壁紙に合わせた配色) / ダークテーマ対応

## しくみ

サーバーはありません。端末が [enひかり電気のマイページ](https://enhikari.jp/denki/index.php/login) へ直接ログインし、
ブラウザと同じ HTML を取得して解析します。

- お客様ID とパスワードは Android Keystore で暗号化して端末内にだけ保存します
- 通信先は `enhikari.jp` と、更新確認用の `api.github.com` (ログイン情報は送りません) だけです

## インストール

[Releases](../../releases/latest) から APK をダウンロードしてインストールします。
新しいバージョンが出るとアプリ内に案内が表示されます。

## 開発

ツールのバージョンは [mise](https://mise.jdx.dev/) で管理しています。

```sh
mise install
flutter pub get
dart run build_runner build   # freezed / riverpod / json_serializable のコード生成
flutter run
```

```sh
flutter analyze
flutter test

# 実際のサイトから取得して内容を表示する
EN_DENKI_ID=... EN_DENKI_PASSWORD=... dart run tool/fetch.dart
```

| パス | 内容 |
| --- | --- |
| `lib/data/` | モデル、HTML パーサー、サイトへアクセスするクライアント、端末内ストレージ |
| `lib/providers.dart` | Riverpod のプロバイダ (ログイン状態・明細・設定) |
| `lib/background/` | WorkManager による新着チェックと通知 |
| `lib/ui/` | 画面 |
| `test/fixtures/` | 実際のページを保存し、個人情報を置き換えた HTML |

サイトの HTML 構造が変わると取得できなくなります。その場合は `test/fixtures/` を新しい HTML に差し替え、
`lib/data/en_denki_parser.dart` を直してください。

## リリース

`pubspec.yaml` の `version` を上げて `main` に push すると、GitHub Actions がテスト → ビルド → 署名して
GitHub Release に APK を公開します (同じバージョンの Release が既にあれば何もしません)。

署名には次の Repository secrets を使います。鍵を変えるとインストール済みのアプリへ上書き更新できなくなります。

| Secret | 内容 |
| --- | --- |
| `KEYSTORE_BASE64` | キーストア (`.jks`) を base64 にしたもの |
| `KEYSTORE_PASSWORD` | キーストアのパスワード |
| `KEY_ALIAS` | 鍵のエイリアス |
| `KEY_PASSWORD` | 鍵のパスワード |

手元でリリースビルドする場合は `android/key.properties` (`storeFile` / `storePassword` / `keyAlias` / `keyPassword`) を置きます。
無ければ debug 鍵で署名されます。
