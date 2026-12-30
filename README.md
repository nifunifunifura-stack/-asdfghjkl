# GitHub Actions Chrome リモートデスクトップ

GitHub Actions 上で Chrome をブラウザから利用するリポジトリです。

## 特徴

- **デスクトップモード対応** - Chrome 起動時にフルデスクトップ画面が表示され、任意の URL にアクセス可能
- **タッチパッドスクロール感度調整済み** - デフォルトの 2 倍速で快適に操作可能
- **高速起動** - キャッシュ活用・レイヤー最適化で初回約 2 分、2 回目以降 30 秒で起動
- **プロファイル永続化** - ログイン状態を暗号化して保存、次回に自動復元
- **自動終了** - 6 時間で自動停止、手動キャンセルも可能
- **定期自動実行** - 6 時間ごとに自動起動（UTC 0:00, 6:00, 12:00, 18:00）

## 利用方法

### 1. リポジトリをコピーする

[![Use this template](https://img.shields.io/badge/Use%20this%20template-2ea44f?style=for-the-badge&logo=github&logoColor=white)](https://github.com/nifunifunifura-stack/-asdfghjkl/generate)

1. 上記ボタンをクリック
2. **Owner** で自分のアカウントを選択
3. **Repository name** を入力
4. **Create repository** をクリック
5. 作成されたリポジトリを開く

### 2. Chrome を起動する

1. リポジトリの **Actions** タブを開く
2. **Chrome** ワークフローを選択
3. **Run workflow** → **Run workflow** で起動
4. 実行中のジョブを開き、ログから `https://<ランダム文字列>.trycloudflare.com` を探す
5. URL をブラウザで開くと Chrome が使える

### 3. 停止方法

- 6 時間で自動終了（プロファイルは自動保存）
- ジョブを手動で **Cancel workflow** でも停止可能

## Chrome プロファイル（ログイン状態の引き継ぎ）

リポジトリの **Settings → Secrets and variables → Actions → Repository secrets** で `CHROME_STATE_ENCRYPTION_KEY` を登録してください。

[![Generate Base64](https://img.shields.io/badge/Generate-Base64-blue?style=for-the-badge)](https://generate-random.org/base64-string)

出力された 32 バイトの Base64 文字列をそのままシークレット値に設定します。

**実行ごとにキーを変更しないでください。**

## 高速化の仕組み

| 対策 | 効果 |
|------|------|
| Docker レイヤーキャッシュ | 2 回目以降のビルドが高速化 |
| Selkies 2.3.1 固定 | 最新安定版を使用 |
| `--shm-size=1gb` | 共有メモリ確保でレンダリング安定 |
| cloudflared 事前インストール | トンネル確立が高速 |

## デスクトップモードの仕組み

`CHROME_CLI` 環境変数に `--start-maximized --no-first-run --no-default-browser-check` を指定することで、Chrome がアプリモードではなく通常のブラウザモードで起動し、selkies 経由でフルデスクトップ画面（新しいタブページ、アドレスバー、ブックマークバーなど）が表示されます。

任意の URL にアクセスしたり、複数タブを開いたり、拡張機能を使ったりできます。

## タッチパッド感度の調整

デフォルトのスクロール感度は速すぎるため、`FINGER_SCROLL_SENSITIVITY = 0.5` で半分に調整しています。好みに合わせて `.github/patches/selkies-trackpad-scroll.patch` の値を変更してください。

## ライセンス

MIT License