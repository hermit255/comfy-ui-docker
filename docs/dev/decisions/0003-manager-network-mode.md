# 0003. ポートを 127.0.0.1 に限定し、Manager を personal_cloud で動かす

- 日付：2026-12-13
- 状態：採用

## 背景

コンテナの外からつなぐには、ComfyUI を `0.0.0.0` で待ち受ける必要がある。ComfyUI-Manager はこれを外部公開とみなし、既定の `network_mode = public` ではカスタムノードのインストールを拒否する。一方、ComfyUI には認証がない。

## 決定

ホスト側の公開を `127.0.0.1` に限定したうえで、`network_mode = personal_cloud` にする。`security_level` は既定の `normal` のままにする。

## 検討した他の案

- **`public` のまま使う**：Manager からカスタムノードを入れられない。
- **`security_level = weak` にする**：未登録のノードなど、危険度の高い操作まで許可される。
- **全インターフェースに公開する**：LAN 内の誰でも、認証なしでノードを入れられる状態になる。

## 影響

- LAN などに公開する場合は、先に `user/__manager/config.ini` の `network_mode` を `public` に戻すか、認証付きのプロキシを置く。
