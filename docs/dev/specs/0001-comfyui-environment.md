# 0001. ComfyUI の Docker 環境

- 日付：2026-12-13
- 関連：[ADR 0001](../decisions/0001-build-own-image.md)、[ADR 0002](../decisions/0002-custom-node-venv.md)、[ADR 0003](../decisions/0003-manager-network-mode.md)

## 目的

公式ドキュメント（https://docs.comfy.org/ ）を参考に、ComfyUI を Docker で動かせるようにする。

## 指示

- Docker で ComfyUI の環境を作る。
- `models/` は、ホストの同名のディレクトリをマウントする構造にする。

## 指示になく Claude が判断したこと

- NVIDIA GPU を使う構成にする。
- `input/` `output/` `custom_nodes/` `user/` も、ホストの同名のディレクトリをマウントする。
- `models/` の標準のサブディレクトリを、起動時に自動で用意する。
- ComfyUI-Manager を有効にし、そこからカスタムノードを入れられる設定にする。
- 認証がないため、ホスト自身からのアクセスだけを許可する。
