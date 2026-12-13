FROM python:3.13-slim-trixie

# git: ComfyUI 本体とカスタムノードの取得 / libgl1, libglib2.0-0t64: OpenCV 系カスタムノード用
RUN apt-get update \
    && apt-get install -y --no-install-recommends git libgl1 libglib2.0-0t64 \
    && rm -rf /var/lib/apt/lists/*

ENV PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    HOME=/tmp

# PyTorch は巨大なので、ComfyUI の更新で再取得しないように別レイヤーにする
RUN pip install --no-cache-dir \
    torch==2.14.1 torchvision==0.29.1 torchaudio \
    --extra-index-url https://download.pytorch.org/whl/cu130

ARG COMFYUI_VERSION=v0.48.0
RUN git clone --depth 1 --branch "${COMFYUI_VERSION}" \
        https://github.com/Comfy-Org/ComfyUI.git /opt/ComfyUI \
    && pip install --no-cache-dir \
        -r /opt/ComfyUI/requirements.txt \
        -r /opt/ComfyUI/manager_requirements.txt

# comfy-cli は --base-directory を認識せず、本体の直下にデータがある前提で動く。
# データのディレクトリを /workspace へのリンクにして、参照先を揃える
RUN mv /opt/ComfyUI/models /opt/models-skeleton \
    && cd /opt/ComfyUI && rm -rf input output custom_nodes user \
    && for d in models input output custom_nodes user; do ln -s "/workspace/$d" "$d"; done \
    && mkdir -m 0777 .comfy-downloads

# comfy-mcp の依存が ComfyUI 側と競合しないように、専用の venv に入れる
ARG COMFY_MCP_VERSION=0.12.0
ARG COMFY_CLI_VERSION=1.31.0
RUN python -m venv /opt/comfy-mcp \
    && /opt/comfy-mcp/bin/pip install --no-cache-dir \
        "comfy-mcp==${COMFY_MCP_VERSION}" "comfy-cli==${COMFY_CLI_VERSION}"

# 任意の UID で書き込めるようにする（named volume にもこの権限が引き継がれる）
RUN mkdir -p /workspace/.venv && chmod 0777 /workspace /workspace/.venv
# comfy-mcp が保存先の指定なしで書き出す outputs/ も、ホストから見えるようにする
RUN ln -s output /workspace/outputs

COPY --chmod=0644 manager-config.ini /opt/manager-config.ini
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chmod=0755 comfy-mcp.sh /usr/local/bin/comfy-mcp

WORKDIR /workspace
EXPOSE 8188
ENTRYPOINT ["entrypoint.sh"]
