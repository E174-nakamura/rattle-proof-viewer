# Rattle ビルド出力の調査メモ

Phase 0 で EC2 上の実ビルドから埋める。**現時点ではすべて未確認。**
分かったことは、根拠（実行したコマンド・上流コミット・出力の抜粋・fixtures のファイル名）と一緒に書く。

## 調査環境

| 項目 | 値 |
|---|---|
| インスタンス | 未確認 |
| `nproc` / `free -h` / `df -h` | 未確認 |
| AVX2 | 未確認 |
| 上流コミット（`~/src/rattle`） | 未確認 |
| `rattle/build/rattle` の有無 | 未確認 |

## 3ケースの出力の違い

| ケース | 対象 | 出力 | fixtures |
|---|---|---|---|
| 証明済み | `rattle/tests/programs/separate/a`（`max`） | 未確認 | - |
| ゴールが残っている | 未確認 | 未確認 | - |
| `?` がある | 上記を作業用ディレクトリにコピーして改変 | 未確認 | - |
| 契約なし | `rattle/tests/first_programs/word_frequency` | 未確認 | - |

## 取り出せる情報

| 項目 | 取れるか | 根拠 |
|---|---|---|
| 関数名 | 未確認 | |
| ファイル | 未確認 | |
| 行番号 | 未確認 | |
| ゴール名 | 未確認 | |
| 既知の事実 | 未確認 | |

## 機械可読な出力

- `bazel test //compiler:verdicts`: 未確認
- Bazel の出力グループ: 未確認
- `rattle build` のオプション: 未確認

## 4状態の判定可否

| 状態 | 判定方法 | 可否 |
|---|---|---|
| `proved` | 未確認 | 未確認 |
| `open` | 未確認 | 未確認 |
| `no-contract` | 出力で区別できなければソースの `requires` / `ensures` を見る | 未確認 |
| `unproved-build` | ビルドコマンドに `--unproved` が含まれるか（snapshot の `command`） | 未確認 |
