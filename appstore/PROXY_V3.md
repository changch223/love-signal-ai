# 3.1 のプロキシを本番に反映する

恋の法廷（`/v1/trial`）と友だちの陪審（`/v1/jury`、`/j/<ID>`）を使えるようにする手順です。公開中の 2.0 が使う `/` の応答の形は変わりません。

## 1. Firestore を作る

投票ページの要約と票数を置く場所です。先に作っておくと、反映後すぐに使えます。

1. Google Cloud コンソールで、プロジェクト「Gemini API」（`gen-lang-client-0191915462`）を選ぶ
2. Firestore → データベースを作成
   - エディション: Standard
   - モード: **ネイティブ**
   - データベースID: **`(default)`**（変えると動きません）
   - ロケーション: `us-central1`（プロキシと同じ）
   - セキュリティルール: 制限付き（本番環境用）
3. 「有効期間（TTL）」でポリシーを追加する（**必須**。プライバシーポリシーの「7日後に削除」を守るため）
   - コレクション グループ: `jury_cases`
   - タイムスタンプ フィールド: `expires_at`

期限が来たページはすぐ見えなくなります。データそのものは TTL が消します（期限から24時間ほどかかることがあります）。

4. Cloud Run の `gemini-api-key-proxy` が使うサービス アカウント（「セキュリティ」タブに表示）に、Firestore を読み書きできる役割「Cloud Datastore ユーザー」があることを確認する。「編集者」が付いていれば追加は不要

## 2. プロキシを push する

変更を `main` に取り込んでから、通常のターミナルで実行します。1〜2分で Cloud Run に反映されます。

```
cd ~/Desktop/"Chang MacBook Pro"/"Gemini API key proxy"
git push origin main
```

公開中の 2.0 も同じサーバーを使います。反映後に 2.0 の判定が失敗するようなら、Cloud Run の「リビジョン」→「トラフィックを管理」で、1つ前のリビジョンを 100% に戻してください。

## 3. 環境変数（変更は任意）

| 名前 | 既定値 | 意味 |
|---|---|---|
| `TRIAL_MODELS` | `gemini-3.8-flash,gemini-3.5-flash-lite` | 審理に使うモデル。先頭から順に試す |
| `TRIAL_THINKING_LEVEL` | `low` | 思考の深さ |

`GEMINI_API_KEY` を変えると、発行済みで未公開の投票ページは作れなくなります（公開済みのページはそのまま見られます）。

## 4. ログ

- `EVENT service=myakuari kind=trial_ok outcome=... lang=... retrial=...`: 審理の回数。会話も点数も含みません
- `PROXY_ALERT ... kind=jury_store`: Firestore に接続できない
- `PROXY_ALERT ... kind=trial_bad_output`: AIの答えが約束した形にならず、やり直した
