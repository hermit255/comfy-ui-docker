# アーキテクチャ概要

ComfyUI を単一のコンテナで動かす環境。本体と依存はイメージに入れ、利用者のデータはホストに置く。

## 構成要素

| 要素 | 役割 | 場所 |
|---|---|---|
| comfyui | ComfyUI 本体と ComfyUI-Manager（ポート 8188） | `comfyui/` |
| comfy-mcp | MCP クライアントから ComfyUI を操作する stdio サーバー。comfyui コンテナの中で、接続ごとに起動する | `.mcp.json`、`comfyui/comfy-mcp.sh` |
| comfyui_venv | カスタムノードの依存だけを入れる venv（named volume） | コンテナ内の `/workspace/.venv` |

## データの流れ

- 本体は `/opt/ComfyUI`（実行ユーザーは書き込めない）、データは `/workspace`（`--base-directory`）に分かれている。
- 起動時に `entrypoint.sh` が、venv の作成、`models/` のサブディレクトリの用意、Manager の初期設定の配置を行う。いずれも既存のファイルは上書きしない。
- Python のパッケージは、venv を先に探し、なければイメージ側（PyTorch など）を使う。
- Manager の設定の実体は `user/__manager/config.ini`。`comfyui/manager-config.ini` は初回に置かれるひな形なので、変更しても既存の環境には反映されない。
- MCP の操作は、Claude Code → `docker compose exec` → comfy-mcp → comfy-cli → ComfyUI（コンテナ内の 127.0.0.1:8188）の順に通る。
- comfy-cli は `/opt/ComfyUI` の直下にデータがある前提で動くため、`models/` などを `/workspace` へのリンクにしている。MCP が返す `/opt/ComfyUI/output/...` は、ホストの `output/...` と同じファイル。
- MCP に渡すパスはコンテナ内のもの。作業ディレクトリが `/workspace` なので、マウントしたディレクトリの中は、リポジトリのルートからの相対パス（例：`user/default/workflows/foo.json`）がそのまま通る。それ以外の場所にあるファイルは見えない。
- ComfyUI の起動・停止・再起動・更新には、MCP のツールではなく `docker compose` を使う。

## ディレクトリ構成

```
comfyui/        # イメージの定義（Dockerfile、起動スクリプト、Manager の初期設定）
models/         # モデル      → /workspace/models
input/          # 入力画像    → /workspace/input
output/         # 生成結果    → /workspace/output
custom_nodes/   # カスタムノード → /workspace/custom_nodes
user/           # ワークフロー、設定、DB、ログ → /workspace/user
```

## 外部との連携

| 連携先 | 用途 | 接続方法 |
|---|---|---|
| GitHub / PyPI / download.pytorch.org | 本体と依存の取得 | イメージのビルド時 |
| Comfy のテンプレート・ノードの配布元、モデルの配布元 | テンプレートの検索、カスタムノードやモデルの取得 | MCP のツールの実行時 |
| ComfyUI-Manager の配布元 | カスタムノードの一覧と取得 | 起動時と、Manager の操作時 |

## 関連する決定

- [0001. 公式手順に沿って ComfyUI のイメージを自作する](decisions/0001-build-own-image.md)
- [0002. カスタムノードの依存だけを named volume の venv に入れる](decisions/0002-custom-node-venv.md)
- [0003. ポートを 127.0.0.1 に限定し、Manager を personal_cloud で動かす](decisions/0003-manager-network-mode.md)
- [0004. comfy-mcp を comfyui コンテナの中で動かす](decisions/0004-comfy-mcp-in-comfyui-container.md)
