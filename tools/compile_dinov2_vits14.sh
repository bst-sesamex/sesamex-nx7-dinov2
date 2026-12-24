#!/usr/bin/env bash
# Reproducible NX-7100-D032-L 2.2.0 FP16 compile-only workflow for DINOv2 ViT-S/14.
# -tp enables CPU fallback for unsupported operators; -ss skips simulation.
set -euo pipefail

ROOT=/<user_define_path>
CONTAINER=bst_ai_tools_2.2.0-a2000l
MODEL=dinov2_vits14_518
INPUT="$ROOT/source_onnx/${MODEL}.onnx"
WORK="$ROOT/${MODEL}"
RESULT=Result_dir
LOG="log_${MODEL}_a2000l_2.2.0.txt"

[[ -f "$INPUT" ]]
[[ ! -e "$WORK/$RESULT" ]]
[[ ! -e "$WORK/$LOG" ]]
mkdir -p "$WORK"

docker exec -w "$WORK" "$CONTAINER" bash -lc \
  "set -o pipefail; bst_run -m=$INPUT -r=$RESULT -it=f16 -salm=auto -tp -ss --no-color 2>&1 | tee $LOG; exit \${PIPESTATUS[0]}"
