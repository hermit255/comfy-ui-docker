# 0001. 公式手順に沿って ComfyUI のイメージを自作する

- 日付：2026-12-13
- 状態：採用

## 背景

公式ドキュメントによると ComfyUI に公式の Docker イメージはなく、コミュニティ製だけがある。

## 決定

`python:3.13-slim-trixie` を土台に、公式の手動インストール手順（cu130 の PyTorch と `requirements.txt`）を Dockerfile にする。ComfyUI は `COMFYUI_VERSION` でリリースタグに固定する。

## 検討した他の案

- **コミュニティ製イメージ**：更新の頻度や中身が作者次第になり、公式手順との差を追いにくい。
- **`nvidia/cuda` を土台にする**：PyTorch の wheel が CUDA のランタイムを含むため、重複して大きくなるだけ。
- **Python 3.14**：公式の説明で、一部のカスタムノードに問題が出る可能性があるとされている。

## 影響

- NVIDIA GPU 専用になる。AMD などに対応するには PyTorch の取得元を変える。
- ComfyUI を更新するときは、`COMFYUI_VERSION` を変えて再ビルドする。
