# comfy-ui-docker

[ComfyUI](https://docs.comfy.org/) を Docker Compose で動かすための環境。NVIDIA GPU を使い、モデルはホストの `models/` をマウントして読み込む。

## 前提

- Docker / Docker Compose v2（v2.30 以上）
- NVIDIA GPU と、CUDA 13.0 以上に対応したドライバ
- コンテナから GPU を使えること（Linux では NVIDIA Container Toolkit が必要。Docker Desktop + WSL2 では不要）
- ホストに Python などのランタイムは不要

## セットアップ

```sh
git clone <url>
cd comfy-ui-docker
cp .env.example .env
docker compose up -d --build
```

初回は PyTorch などの取得に時間がかかる。`docker compose ps` の表示が `healthy` になったら、http://localhost:8188 を開く。

モデルは種類ごとに `models/` の下へ置く（例：チェックポイントは `models/checkpoints/`）。サブディレクトリは初回起動時に作られる。

### Claude Code から操作する（任意）

[comfy-mcp](https://github.com/Comfy-Org/comfy-mcp) を `.mcp.json` に登録済み。ComfyUI を起動した状態で、このディレクトリで Claude Code を開き、`comfy-mcp` の利用を許可する。接続の状態は `/mcp` で確認できる。

## サービス一覧

| サービス | イメージ | ホストのポート | 用途 |
|---|---|---|---|
| comfyui | (build: ./comfyui) | 8188（127.0.0.1 のみ） | ComfyUI 本体、ComfyUI-Manager、comfy-mcp |

## 環境変数

`.env.example` を `.env` にコピーして使う。

| キー | 既定値 | 説明 |
|---|---|---|
| UID | 1000 | コンテナの実行ユーザー（`id -u` の値に合わせる） |
| GID | 1000 | コンテナの実行グループ（`id -g` の値に合わせる） |
| COMFYUI_PORT | 8188 | ホストに公開するポート |
| COMFYUI_ARGS | （空） | ComfyUI に追加で渡す起動オプション（例：`--lowvram`） |

## よく使うコマンド

```sh
docker compose ps                 # 状態を見る
docker compose logs -f comfyui    # ログを見る
docker compose up -d --build      # Dockerfile の変更を反映する
docker compose restart comfyui    # 再起動（カスタムノードを追加した後など）
docker compose down               # 停止（モデルや生成画像は残る）
```

## トラブルシュート

- **GPU が見つからず起動しない**：`docker run --rm --gpus all debian:13-slim nvidia-smi` で GPU の情報が表示されるかを確認する。表示されない場合は、ドライバか NVIDIA Container Toolkit の問題。
- **`models/` などに書き込めない**：`.env` の `UID` / `GID` を、ホストの `id -u` / `id -g` に合わせる。
- **Claude Code が `comfy-mcp` に接続できない**：`docker compose ps` で comfyui が起動しているかを確認し、`/mcp` から再接続する。コンテナを再起動・再作成したときも再接続が必要。
