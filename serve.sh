#!/usr/bin/env bash
# usage: ./serve.sh [fast|throughput|exact] [port] [extra hibana serve args...]
#   fast        (default) fastest per user; we raise its batch from 4 to 8 (override with --max-batch N)
#   throughput  up to 128 users, most total tok/s from about 6 users up
#   exact       lossless reference profile (slower)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
PROFILE="${1:-fast}"; PORT="${2:-30008}"; shift $(( $# > 2 ? 2 : $# ))
[ -x "$HERE/.uv/bin/uv" ] && export PATH="$HERE/.uv/bin:$PATH"
[ -d "$HERE/hfcache/hub" ] || { echo "run ./setup.sh first"; exit 1; }
EXTRA=("$@")
[ "$PROFILE" = fast ] && [[ " $* " != *" --max-batch "* ]] && EXTRA+=(--max-batch 8)
cd "$HERE/hibana"
HIBANA_HF_CACHE="$HERE/hfcache" HF_HUB_OFFLINE=1 \
  exec uv run --frozen hibana serve qwen4 "--$PROFILE" --port "$PORT" --host "${HOST:-127.0.0.1}" "${EXTRA[@]}"
