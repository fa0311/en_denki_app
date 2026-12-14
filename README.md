<div align="center">
  <img src="assets/branding/app_icon.png" alt="enでんき明細" width="120" />

# enでんき明細

enひかり電気のご利用明細 (電気料金・使用量) を、スマートフォンから見やすく確認するための Android アプリです。

</div>

> [!NOTE]
> 株式会社縁人とは関係のない非公式アプリです。

| ホーム | 明細 | 月の詳細 |
| --- | --- | --- |
| <img src="docs/screenshots/home.png" width="240" alt="ホーム"> | <img src="docs/screenshots/history.png" width="240" alt="明細"> | <img src="docs/screenshots/detail.png" width="240" alt="月の詳細"> |

<sub>スクリーンショットはモックモードの架空のデータです。</sub>

## Features

- **最新月の料金をひと目で** — 合計金額・使用量・実質単価 (円/kWh)・前月比
- **推移グラフ** — 月ごとの料金 / 使用量 (サイトに残っている過去 24 か月分)
- **内訳** — 基本料・ご利用料金・再エネ賦課金・値引きなどを割合つきで表示
- **月ごとの明細** — 左右スワイプで前後の月へ、前月・前年同月との比較
- **お知らせ** — enひかり電気からのお知らせ一覧
- **新着通知** — 新しい月の明細が出たら通知 (約 6 時間おきに端末が確認)
- **オフライン表示** — 最後に取得した内容を保存して即表示
- **ログ** — 通信やエラーの記録をアプリ内で確認・コピー (ID・パスワード・明細の中身は記録しません)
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
flutter run --dart-define=USE_MOCK=true   # ログインせず、サイトにも接続せずに架空のデータで起動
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

サイトの HTML 構造が変わると取得できなくなります。そのときは、見つからなかった要素 (CSS セレクター) が
エラー画面と「設定 → ログ」に表示されます。`test/fixtures/` を新しい HTML に差し替え、
`lib/data/en_denki_parser.dart` を直してください。

## リリース

push するたびに GitHub Actions がテスト → 署名付き APK のビルドを行い、APK を成果物 (Artifacts) に残します。
`pubspec.yaml` の `version` を上げて `main` に push すると、その APK を GitHub Release に公開します
(同じバージョンの Release が既にあれば公開はしません)。

### 署名鍵

毎回同じ鍵で署名しないと、インストール済みのアプリへ上書き更新できません。
鍵は [sops](https://github.com/getsops/sops) で暗号化してリポジトリに入れてあります。

| ファイル | 内容 |
| --- | --- |
| `secrets.enc.yaml` | `keystore_base64` (キーストアを base64 にしたもの) / `keystore_password` / `key_alias` / `key_password` |
| `keys-ci-age.txt.gpg` | CI 用 age 秘密鍵をメンテナの PGP 鍵で暗号化したもの |
| `.sops.yaml` | 復号できる鍵: CI 用 age 鍵 + メンテナの PGP 鍵 `EAB5AF5AA7ED7A16C4027B5283A8A5E74872A8AA` |

GitHub Actions は Repository secret `SOPS_AGE_KEY` (CI 用 age 秘密鍵) で復号します。

手元でリリースビルドする場合は、鍵を取り出して `android/` に置きます (どちらも `.gitignore` 済み)。無ければ debug 鍵で署名されます。

```sh
sops decrypt --extract '["keystore_base64"]' secrets.enc.yaml | base64 --decode > android/release.jks
cat > android/key.properties <<EOF
storeFile=release.jks
storePassword=$(sops decrypt --extract '["keystore_password"]' secrets.enc.yaml)
keyAlias=$(sops decrypt --extract '["key_alias"]' secrets.enc.yaml)
keyPassword=$(sops decrypt --extract '["key_password"]' secrets.enc.yaml)
EOF
flutter build apk --release
```

CI 用の鍵を作り直すとき:

```sh
age-keygen -o ci-age.txt
sed -i "s/age1[0-9a-z]*/$(grep -o 'age1[0-9a-z]*' ci-age.txt)/" .sops.yaml
sops updatekeys secrets.enc.yaml
gpg -e -r EAB5AF5AA7ED7A16C4027B5283A8A5E74872A8AA -o keys-ci-age.txt.gpg ci-age.txt
gh secret set SOPS_AGE_KEY < ci-age.txt
```
