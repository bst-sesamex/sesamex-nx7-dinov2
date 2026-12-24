#!/usr/bin/env bash
set -euo pipefail
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ $# -ne 3 ]]; then
  echo "usage: $0 <metadata.bin> <input.jpg> <new_output_dir>" >&2
  exit 2
fi
MODEL=$1
IMAGE=$2
OUT=$3
[[ -f "$MODEL" ]] || { echo "missing model: $MODEL" >&2; exit 2; }
[[ -f "$IMAGE" ]] || { echo "missing JPG: $IMAGE" >&2; exit 2; }
[[ ! -e "$OUT" ]] || { echo "output already exists: $OUT" >&2; exit 2; }
export LD_LIBRARY_PATH="${LD_LIBRARY_PATH:-}"
exec python3 "$DIR/python/dinov2_app.py" -m "$MODEL" -i "$IMAGE" -o "$OUT"
