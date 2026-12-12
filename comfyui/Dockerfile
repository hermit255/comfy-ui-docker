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

# 任意の UID で書き込めるようにする（named volume にもこの権限が引き継がれる）
RUN mkdir -p /workspace/.venv && chmod 0777 /workspace /workspace/.venv

COPY --chmod=0644 manager-config.ini /opt/manager-config.ini
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

WORKDIR /workspace
EXPOSE 8188
ENTRYPOINT ["entrypoint.sh"]
