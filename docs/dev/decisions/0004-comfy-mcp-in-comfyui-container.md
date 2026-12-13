# 0004. comfy-mcp を comfyui コンテナの中で動かす

- 日付：2026-12-13
- 状態：採用

## 背景

comfy-mcp は、MCP クライアントが子プロセスとして起動する stdio のサーバーで、`comfy-cli` と ComfyUI のワークスペースを必要とする。ホストには Python を入れられない。
また、`comfy-cli` は ComfyUI の `--base-directory` を認識せず、本体の直下に `models/` や `output/` がある前提で動く。

## 決定

- comfyui のイメージに専用の venv（`/opt/comfy-mcp`）を作って入れ、`.mcp.json` から `docker compose exec -T comfyui comfy-mcp` で起動する。
- 本体の直下の `models/` `input/` `output/` `custom_nodes/` `user/` を、`/workspace` の同名ディレクトリへのシンボリックリンクにする。
- comfy-cli の利用状況の送信は、`COMFY_NO_TELEMETRY` で止める。

## 検討した他の案

- **別のサービスに分け、`COMFYUI_URL` でつなぐ**：リモート扱いになり、モデルのダウンロードは拒否され、カスタムノードの追加や VRAM の確認は comfyui 側に届かない。
- **ComfyUI と同じ Python 環境に入れる**：依存が多く、ComfyUI やカスタムノードの依存と競合するおそれがある。
- **`/workspace` に ComfyUI 本体ごと置く**：本体とデータを分けている今の構成が崩れ、イメージの更新が本体に反映されなくなる。

## 影響

- comfyui が起動していないと、MCP サーバーに接続できない。
- 本体はイメージ側にあり書き込めないため、MCP の `update_comfyui`（本体の更新）と `switch_comfyui_version` は使えない。更新は `COMFYUI_VERSION` を変えて再ビルドする。
- ComfyUI の起動・停止・再起動は、MCP のツールではなく `docker compose` で行う。
- comfy-cli の設定、ログイン状態、ジョブの履歴は、コンテナを作り直すと消える。
