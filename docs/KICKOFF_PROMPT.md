# Claude Code へのキックオフプロンプト

（`docs/KICKOFF_PROMPT.md` として置き、以下の「プロンプト本文」を Claude Code に貼る）

---

## プロンプト本文

README.ja.md と CLAUDE.md を読んでから作業を始めてください。

このリポジトリでは、Rattle（https://github.com/anthropics/rattle）の検証状況を関数単位で色分けする Web ビューアを作ります。
今回のセッションでは **Phase 0 と Phase 1 だけ** を進めます。各 Phase の終わりで止まり、結果を報告してください。

### Phase 0: 環境確認と出力形式の調査

1. 環境を確認して報告する。
   - `nproc`、`free -h`、`df -h`、AVX2 の有無（`grep -o avx2 /proc/cpuinfo | head -1`）
   - CLAUDE.md と README.ja.md に書いた要件を満たしているか
2. `~/src/rattle` の状態を確認する。
   - なければ clone する（読み取り専用として扱う）
   - `rattle/build/rattle` があるか確認する。**なければブートストラップの開始前に止まって、私に確認すること。**
3. ビルド済みのコンパイラがある前提で、小さな対象のビルド出力を採取する。候補:
   - `rattle/tests/programs/separate/a`（`max` 関数。ゴールが1つの最小例）
   - `rattle/tests/first_programs/word_frequency`（契約なしで安全性だけ証明される例）
   - 証明に `?` を入れた改変版（上流は変更せず、作業用ディレクトリにコピーしてから改変する）
4. 次の点を調べて `docs/output-format.md` にまとめる。
   - 証明済み、ゴールが残っている、`?` がある、の3ケースで出力がどう違うか
   - 関数名・ファイル・行番号・ゴール名を出力から取り出せるか
   - 機械可読な出力がないか（`//compiler:verdicts` ターゲット、Bazel の出力グループ、`rattle build` のオプションなど）
   - 「契約なし」と「契約あり・証明済み」を区別できるか。出力で区別できない場合、ソースの `requires` / `ensures` を見る必要があるか
5. 採取したログを `fixtures/` に保存する。

**Phase 0 の報告内容:** 出力形式の要約と、README の4状態（proved / open / no-contract / unproved-build）を実際に判定できるかどうかの見立て。判定できない状態があれば、代わりの案を出す。

### Phase 1: パーサー（Phase 0 の報告に私が OK を出してから）

1. `parser/schema.json` に JSON スキーマを定義する。最低限の項目:
   - snapshot: `timestamp`, `commit`, `command`, `crates[]`
   - function: `crate`, `name`, `file`, `line`, `status`, `goals[]`
   - goal: `name`, `known`（既知の事実のテキスト）, `location`
2. `fixtures/` に対するテストを先に書いてから、パーサーを実装する。
3. CLI: `python -m parser <build-log> --commit <sha> > snapshots/<name>.json`

ビューア（Phase 2）と時系列比較（Phase 3）は、次のセッションで扱います。

### 守ること

- 長時間のビルド（目安として10分以上）を始める前には、所要時間の見積もりを添えて私に確認する。
- 分からないことは推測で埋めず、「未確認」と書いて報告する。
