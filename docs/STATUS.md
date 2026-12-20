# STATUS

## 2026-12-20

### 現在の状態

- リポジトリを作成し、README / CLAUDE.md / `docs/KICKOFF_PROMPT.md` を配置した。
- README の構成どおりにディレクトリを作成した（中身は各 README のみ）。
- `parser/schema.json` に草案（v0）を置いた。KICKOFF の最低限の項目だけで、実出力による検証はしていない。
- `docs/output-format.md` は項目だけ用意し、すべて「未確認」。
- Phase 0 / Phase 1 は未着手。パーサー本体・テスト・fixtures はまだない。

### 次の始め方

1. x86-64 Linux（AVX2）の EC2 にこのリポジトリを clone する。
2. `docs/KICKOFF_PROMPT.md` のプロンプト本文を Claude Code に渡し、Phase 0 から始める。
3. `~/src/rattle/rattle/build/rattle` の有無を最初に確認する（なければブートストラップ前に止まって確認）。

### ブロッカー

- Rattle は x86-64 Linux（AVX2 必須）でしか動かない。Windows の手元環境では Phase 0（実ビルド・ログ採取）ができない。
- ビルド済みコンパイラの有無は未確認。なければブートストラップ（12コアで4〜6時間）が必要。
