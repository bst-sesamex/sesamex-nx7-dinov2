#!/usr/bin/env bash
set -euo pipefail
ROOT=/wh-barn2/alex.xin/RSD/models/24_dinov2_a2000l/a2000l_2.2.0_compile_20261217
MODEL="$ROOT/source_onnx/dinov2_vits14_518.onnx"
python3 -I - "$MODEL" <<'PY'
import collections
import sys
import onnx

path = sys.argv[1]
model = onnx.load(path)
onnx.checker.check_model(model, full_check=True)
print(f"model={path}")
print(f"ir_version={model.ir_version}")
print("opsets=" + ",".join(f"{x.domain or 'ai.onnx'}:{x.version}" for x in model.opset_import))
for value in model.graph.input:
    t = value.type.tensor_type
    shape = [d.dim_value if d.dim_value else d.dim_param for d in t.shape.dim]
    print(f"input {value.name}: elem_type={t.elem_type} shape={shape}")
for value in model.graph.output:
    t = value.type.tensor_type
    shape = [d.dim_value if d.dim_value else d.dim_param for d in t.shape.dim]
    print(f"output {value.name}: elem_type={t.elem_type} shape={shape}")
print("operators=" + repr(sorted(collections.Counter(n.op_type for n in model.graph.node).items())))
print("onnx checker: PASS")
PY
