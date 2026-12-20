# parser/

Rattle のビルドログを `schema.json` に沿った JSON に変換する（Phase 1 で実装予定）。

- Python 3、標準ライブラリ中心。テストは pytest。
- **`fixtures/` に実ログを置き、テストを先に書いてから実装する。** 推測でパーサーを書かない。
- 上流に機械可読な出力（verdict ファイルなど）があれば、テキストのパースよりそちらを優先する。

CLI（予定）:

```
python -m parser <build-log> --commit <sha> > snapshots/<name>.json
```

`schema.json` は草案（v0）。Phase 0 の調査結果で見直す。
