# 0002. comfy-mcp による ComfyUI の操作

- 日付：2026-12-13
- 関連：[ADR 0004](../decisions/0004-comfy-mcp-in-comfyui-container.md)、[利用ガイド](../../user-guide.md#claude-からの操作)

## 目的

[comfy-mcp の README](https://github.com/Comfy-Org/comfy-mcp/blob/37d7b4facf45200e89dfd65db431df15631bf5db/README.md) を参考に、comfy-mcp をこのプロジェクトで使えるようにする。

## 指示

- comfy-mcp をプロジェクトで使えるようにする。

## 指示になく Claude が判断したこと

- Claude Code 用のプロジェクト設定として登録し、リポジトリで共有する。
- ホストに何も入れず、ComfyUI と同じコンテナで動かす。
- comfy-mcp と comfy-cli のバージョンを固定する。
- モデルのダウンロード、カスタムノードの追加、生成結果の保存先を、ホストから見えるディレクトリに揃える。
- 利用状況の送信を止める。
- 有料のパートナーモデル用の API キーは設定しない。
