#!/usr/bin/env bash
# EC2（Ubuntu 24.04, x86-64）の事前準備スクリプト。
#
# やること:
#   1. 環境チェック（アーキテクチャ・AVX2・CPU・メモリ・ディスク・Bash・coreutils）
#   2. gcc / git / tmux などを apt で入れる
#   3. rustup を入れる
#   4. Bazelisk を `bazel` という名前で入れる
#   5. 上流 ~/src/rattle を clone し、ビルド済みコンパイラの有無を確認する
#
# やらないこと:
#   - ブートストラップの開始（4〜6時間かかるので、人間の GO を待つ。docs/ec2-runbook.md 参照）
#   - 上流リポジトリへの変更
#
# 何度実行しても安全（入っているものは飛ばす）。
#
# 使い方:
#   bash collector/setup.sh 2>&1 | tee setup.log

set -euo pipefail

BAZELISK_VERSION="${BAZELISK_VERSION:-v1.25.0}"
RATTLE_REPO="${RATTLE_REPO:-https://github.com/anthropics/rattle.git}"
RATTLE_DIR="${RATTLE_DIR:-$HOME/src/rattle}"

log()  { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARN: %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# バージョン比較: ver_ge 実際 必要 → 実際 >= 必要 なら真
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

# ---------------------------------------------------------------------------
log "1. 環境チェック"

arch="$(uname -m)"
echo "arch: $arch"
[ "$arch" = "x86_64" ] || die "x86-64 ではありません（$arch）。Rattle は x86-64 Linux でしか動きません。"

if grep -qw avx2 /proc/cpuinfo; then
  echo "AVX2: あり"
else
  die "AVX2 がありません。インスタンスタイプを見直してください。"
fi

echo "nproc: $(nproc)"
free -h
df -h "$HOME"

bash_ver="${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}"
echo "bash: $bash_ver"
ver_ge "$bash_ver" "4.4" || die "Bash 4.4 以上が必要です（$bash_ver）。"

core_ver="$(ls --version | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1)"
echo "coreutils: $core_ver"
ver_ge "$core_ver" "8.31" || die "coreutils 8.31 以上が必要です（$core_ver）。"

mem_gib="$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)"
[ "$mem_gib" -ge 30 ] || warn "メモリ ${mem_gib}GiB。ブートストラップには 32GiB が必要です。"
[ "$(nproc)" -ge 12 ] || warn "コア数 $(nproc)。上流の目安（12コアで4〜6時間）より遅くなります。"

disk_gb="$(df -BG --output=avail "$HOME" | tail -1 | tr -dc '0-9')"
[ "$disk_gb" -ge 20 ] || warn "空きディスク ${disk_gb}GB。通常利用でも約10GB、テスト一式なら100GBが必要です。"

# ---------------------------------------------------------------------------
log "2. apt パッケージ"

sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
  build-essential git tmux curl ca-certificates python3 python3-pip python3-venv
gcc --version | head -1

# ---------------------------------------------------------------------------
log "3. rustup"

if command -v rustup >/dev/null 2>&1 || [ -x "$HOME/.cargo/bin/rustup" ]; then
  echo "rustup: 導入済み（スキップ）"
else
  # 公式インストーラ（https://rustup.rs）
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
# shellcheck disable=SC1091
. "$HOME/.cargo/env"
if ! grep -q '.cargo/env' "$HOME/.bashrc" 2>/dev/null; then
  echo '. "$HOME/.cargo/env"' >> "$HOME/.bashrc"
fi
rustup --version
cargo --version

# ---------------------------------------------------------------------------
log "4. Bazelisk（bazel として）"

if command -v bazel >/dev/null 2>&1; then
  echo "bazel: 導入済み（スキップ） -> $(command -v bazel)"
else
  url="https://github.com/bazelbuild/bazelisk/releases/download/${BAZELISK_VERSION}/bazelisk-linux-amd64"
  tmp="$(mktemp)"
  curl -fsSL -o "$tmp" "$url"
  sudo install -m 0755 "$tmp" /usr/local/bin/bazel
  rm -f "$tmp"
fi
# 初回は Bazel 本体のダウンロードが走る
bazel --version || warn "bazel --version が失敗しました。上流の .bazelversion を確認してください。"

# ---------------------------------------------------------------------------
log "5. 上流リポジトリ（読み取り専用）"

if [ -d "$RATTLE_DIR/.git" ]; then
  echo "clone 済み: $RATTLE_DIR（pull はしない。更新は人間の判断で）"
else
  mkdir -p "$(dirname "$RATTLE_DIR")"
  git clone "$RATTLE_REPO" "$RATTLE_DIR"
fi
echo "上流コミット: $(git -C "$RATTLE_DIR" rev-parse HEAD)"

compiler="$RATTLE_DIR/rattle/build/rattle"
if [ -e "$compiler" ]; then
  echo "ビルド済みコンパイラ: あり（$compiler）→ ブートストラップ不要"
else
  echo "ビルド済みコンパイラ: なし → ブートストラップが必要（4〜6時間）"
  echo "bootstrap.sh の候補:"
  find "$RATTLE_DIR" -maxdepth 3 -name 'bootstrap.sh' -not -path '*/.git/*' || true
  echo "開始前に人間の GO を取ること。手順は docs/ec2-runbook.md。"
fi

log "完了"
