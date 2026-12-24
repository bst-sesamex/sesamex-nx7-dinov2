#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
DEST="$ROOT/../board_package_20261217_runtime"
MODEL="$ROOT/../dinov2_vits14_518/Result_dir_static_b1_tp_ss/dinov2_vits14_518/dinov2_vits14_518.tgz"
[[ ! -e "$DEST" ]] || { echo "Refusing to overwrite $DEST" >&2; exit 1; }
[[ -f "$ROOT/c/dinov2_app" && -f "$ROOT/python/dinov2_app.py" &&
   -f "$ROOT/python/bsnn_runtime.py" && -f "$MODEL" ]] || {
    echo "build app and model first" >&2
    exit 1
}
mkdir -p "$DEST/app/c" "$DEST/app/python" "$DEST/model" "$DEST/results"
cp "$ROOT/c/dinov2_app" "$DEST/app/c/"
cp "$ROOT/python/dinov2_app.py" "$ROOT/python/bsnn_runtime.py" "$DEST/app/python/"
cp "$ROOT/run_c.sh" "$ROOT/run_python.sh" "$DEST/app/"
cp "$MODEL" "$DEST/model/"
cp "$ROOT/README.md" "$DEST/README.md"
cp "$ROOT/board_results/README.md" "$DEST/BOARD_RESULTS_README.md"
cp "$ROOT/board_results/run_manifest_template.json" "$DEST/run_manifest_template.json"
(
  cd "$DEST"
  sha256sum app/c/dinov2_app app/python/dinov2_app.py app/python/bsnn_runtime.py \
    model/dinov2_vits14_518.tgz > SHA256SUMS
)
printf 'created: %s\n' "$DEST"
