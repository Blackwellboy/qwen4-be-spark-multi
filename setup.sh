#!/usr/bin/env bash
# One-time setup on a DGX Spark: Hibana at the tested commit + our NVFP4 weights + our BE-matched DFlash2 drafter.
# DRAFT=RadixArk/Qwen4-35B-A3B-Dflash2 ./setup.sh uses RadixArk's stock drafter instead.
# usage: ./setup.sh [models dir, default ./models]   (needs ~50 GB free on a LOCAL disk, not NFS)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
MODELS="$(mkdir -p "${1:-$HERE/models}" && cd "${1:-$HERE/models}" && pwd)"
HIBANA_COMMIT=5cbdb0b
WEIGHTS=BlackwellBoy/Qwen4-35B-A3B-BE-NVFP4
DRAFT=${DRAFT:-BlackwellBoy/Qwen4-35B-A3B-BE-DFlash2}
DDIR="$MODELS/${DRAFT##*/}"
# Hibana looks for its pinned checkpoints in its own HF cache layout; we point those paths at our files.
PIN_W=models--RadixArk--Qwen4-35B-A3B-NVFP4/snapshots/7d83fac3c8f038eebf69d6373e332853fb5001a7
PIN_D=models--RadixArk--Qwen4-35B-A3B-Dflash2/snapshots/cb9d9b21871526620506c9a6fb4d3f5ffff1bdc7

case "$(df -PT "$MODELS" | awk 'NR==2{print $2}')" in nfs*|cifs|smb*|fuse.sshfs)
  echo "warning: $MODELS is a network disk. Hibana maps the weights into memory; from NFS it ran ~6x slower in our test." ;; esac

# uv (Hibana's installer); kept in a private venv, nothing installed system-wide
if ! command -v uv >/dev/null; then
  [ -x "$HERE/.uv/bin/uv" ] || { python3 -m venv "$HERE/.uv" && "$HERE/.uv/bin/pip" install -q uv; }
  export PATH="$HERE/.uv/bin:$PATH"
fi

# Hibana
[ -d "$HERE/hibana" ] || git clone -q https://github.com/sharar-project/hibana "$HERE/hibana"
git -C "$HERE/hibana" fetch -q origin && git -C "$HERE/hibana" checkout -q -f "$HIBANA_COMMIT"
(cd "$HERE/hibana" && uv sync)

# Weights (hf CLI from the Hibana venv)
HF="$HERE/hibana/.venv/bin/hf"; [ -x "$HF" ] || HF="$(command -v hf)"
have() { # all files the index names are present
  python3 - "$1" <<'PY'
import json, os, sys
d = sys.argv[1]; p = os.path.join(d, "model.safetensors.index.json")
ok = os.path.exists(p) and all(os.path.exists(os.path.join(d, f)) for f in set(json.load(open(p))["weight_map"].values()))
sys.exit(0 if ok else 1)
PY
}
have "$MODELS/Qwen4-35B-A3B-BE-NVFP4" || "$HF" download "$WEIGHTS" --local-dir "$MODELS/Qwen4-35B-A3B-BE-NVFP4"
[ -f "$DDIR/model.safetensors" ] || "$HF" download "$DRAFT" --local-dir "$DDIR"

# Point Hibana's pinned checkpoint paths at our files
C="$HERE/hfcache/hub"
rm -rf "$C"; mkdir -p "$C/$PIN_W" "$C/$PIN_D"
ln -s "$MODELS/Qwen4-35B-A3B-BE-NVFP4"/* "$C/$PIN_W/"
ln -s "$DDIR"/*  "$C/$PIN_D/"
echo "drafter: $DRAFT"; echo "ready: ./serve.sh   (OpenAI API on http://127.0.0.1:30008/v1)"
