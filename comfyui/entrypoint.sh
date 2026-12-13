#!/bin/sh
set -e

# カスタムノードの依存だけを入れる venv。本体の依存はイメージ側のものを参照する。
if [ ! -x /workspace/.venv/bin/python ]; then
    python -m venv --system-site-packages /workspace/.venv
fi
export VIRTUAL_ENV=/workspace/.venv
export PATH="/workspace/.venv/bin:$PATH"

# マウントした models/ に、ComfyUI 標準のサブディレクトリを用意する（既存のファイルは上書きしない）
cp -r --update=none /opt/models-skeleton/. /workspace/models/

# ComfyUI-Manager の初期設定（既存の設定は上書きしない）
mkdir -p /workspace/user/__manager
cp --update=none /opt/manager-config.ini /workspace/user/__manager/config.ini

exec python /opt/ComfyUI/main.py \
    --base-directory /workspace \
    --listen 0.0.0.0 \
    --port 8188 \
    --enable-manager \
    "$@"
