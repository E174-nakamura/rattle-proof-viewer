# rattle-proof-viewer

English | [日本語](README.ja.md)

> The Japanese version (README.ja.md) is the source of truth. If the two disagree, follow the Japanese version.

A web viewer that color-codes the verification status of Rattle code, function by function.

> Rattle: a Rust-like verified language released by Anthropic as a research preview
> https://github.com/anthropics/rattle

## What this project builds

A Rattle build prints, as text, the goals (proof obligations) it could not prove and any proofs left unfinished with `?`.
This project parses that output into structured data (JSON) and lists and visualizes it in the browser.

Each function is shown in one of four states:

| State | Meaning | Color |
|---|---|---|
| `proved` | Has a contract, and every goal is proved | Green |
| `open` | Goals remain, or the proof contains `?` | Red |
| `no-contract` | No `requires` / `ensures` (only memory safety is proved) | Gray |
| `unproved-build` | Built with `--unproved`; nothing is guaranteed | Yellow |

### What the demo should show

- For one crate, red functions turning green over time (comparing snapshots across time)
- Clicking a function shows its remaining goals and the facts known at that point (the matching part of the build output)

### Future extensions (out of scope for this repository)

- A replay demo of an AI × verification loop: a timeline of Claude writing an implementation, failing verification, fixing it and passing.
  It is designed to reuse this viewer's parser and snapshot format as they are.

## Non-goals

- **No feature that accepts arbitrary code from the browser and builds it.**
  Rattle's README states clearly that it must not be used on untrusted code. Only static files of builds run locally are published.
- No changes to Rattle itself (the compiler or AnTT). Upstream does not accept contributions.
- No LSP or editor extensions.

## Layout (planned)

```
.
├── README.md                 # English version
├── README.ja.md              # Japanese version (source of truth)
├── CLAUDE.md                 # Working rules for Claude Code (Japanese)
├── docs/
│   ├── KICKOFF_PROMPT.md     # The first prompt given to Claude Code
│   ├── ec2-runbook.md        # EC2 checklist up to the compiler bootstrap
│   └── output-format.md      # Notes on Rattle's build output (written in Phase 0)
├── collector/                # Scripts that run builds and collect logs
├── parser/                   # Build log → JSON
├── fixtures/                 # Log samples captured from real builds (for tests)
├── viewer/                   # Static web viewer (only reads JSON)
└── snapshots/                # JSON for each point in time
```

The documents under `docs/` and `CLAUDE.md` are working notes and are written in Japanese only.

## Environment

Rattle runs **only on x86-64 Linux (AVX2 required)**. Work is done on EC2.

Requirements from the upstream README:

| Task | Requirements |
|---|---|
| Bootstrapping the compiler | 4–6 hours on 12 cores, 32 GiB memory, rustup, Bash 4.4+, coreutils 8.31+ |
| Normal use | 16 GiB memory, about 10 GB disk, gcc, Bazelisk (as `bazel`) |
| Full test suite | 45–90 minutes on 12 cores, 32 GiB memory, 100 GB disk, sandbox recommended |

Operating policy:

- Bootstrap only once, on a larger instance. Afterwards, stop the instance or downsize it.
- Save the built `rattle/build/rattle` as an EBS snapshot or AMI to avoid bootstrapping again.
- The published viewer is static files, so host it separately from the build instance (S3 + CloudFront, for example).

## Status

Design stage. See `docs/KICKOFF_PROMPT.md` for how work proceeds.

## License

Rattle itself is licensed under the Apache License 2.0. If Rattle source or output is included, include the upstream LICENSE and NOTICE as well.
