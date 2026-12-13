#!/bin/sh
# MCP クライアントから `docker compose exec -T comfyui comfy-mcp` で起動する（stdio）。
# stdout は MCP の通信に使うため、ほかの出力を混ぜない。
set -e

export PATH="/opt/comfy-mcp/bin:$PATH"
export COMFY_NO_TELEMETRY=1
# カスタムノードの依存の入れ先を、ComfyUI 本体の起動時と揃える
export VIRTUAL_ENV=/workspace/.venv

comfy --skip-prompt set-default /opt/ComfyUI >&2

exec /opt/comfy-mcp/bin/comfy-mcp "$@"
