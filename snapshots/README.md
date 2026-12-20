# snapshots/

パーサーが出力した時点ごとの JSON を置く。形式は `parser/schema.json` に従う。

```
python -m parser <build-log> --commit <sha> > snapshots/<name>.json
```
