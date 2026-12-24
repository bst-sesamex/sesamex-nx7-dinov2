English | [简体中文](./README.md)

# conversion — Model compilation

> Pipeline: export a fixed-shape DINOv2 ViT-S/14 ONNX from the checkpoint and source package, then compile it to BSTNNX FP16 for **NX-7100-D032-L**.

```text
checkpoint + official DINOv2 source package
  --export_dinov2_vits14_onnx.py--> conversion/assets/onnx/dinov2_vits14_518.onnx
  --configured compile workflow--> model/a2000l/dinov2_vits14_518/
```

The `source package` is the official Meta DINOv2 source tree used to instantiate the DINOv2 ViT-S/14 architecture; the checkpoint provides pretrained weights. Download the official repository:

```bash
git clone https://github.com/facebookresearch/dinov2.git source
```

| file | purpose |
|---|---|
| `export_dinov2_vits14_onnx.py` | DINOv2 ONNX export, simplification, and ONNX Runtime CPU validation |
| `assets/pt/` | DINOv2 ViT-S/14 checkpoint |
| `assets/onnx/` | prepared static ONNX |
| `compile.sh` | NX-7100-D032-L FP16 compile workflow template; configure `ROOT` before execution |
| `../tools/check_onnx.sh` | original ONNX checker script; use the portable command below for this layout |

## Usage

### 1. Prepare the source package

```bash
git clone https://github.com/facebookresearch/dinov2.git source
```

### 2. Export ONNX

From `conversion/`:

```bash
python3 export_dinov2_vits14_onnx.py \
  --checkpoint assets/pt/dinov2_vits14_pretrain.pth \
  --output assets/onnx/dinov2_vits14_518.onnx
```

### 3. Check ONNX

```bash
python3 -I -c '
import collections, onnx
m = onnx.load("assets/onnx/dinov2_vits14_518.onnx")
onnx.checker.check_model(m, full_check=True)
print("input/output checker: PASS")
print("operators:", sorted(collections.Counter(n.op_type for n in m.graph.node).items()))
'
```

### 4. Compile

`compile.sh` is the NX-7100-D032-L compile workflow template. Set its `ROOT` value to the compile workspace before running it:

```bash
bash compile.sh
```

Compile flags:

```bash
bst_run -m=<dinov2_vits14_518.onnx> -it=f16 -salm=auto -tp -ss --no-color
```

- `-it=f16`: FP16 compilation, no quantization or calibration;
- `-salm=auto`: automatic SAL search;
- `-tp`: graph partitioning/CPU fallback;
- `-ss`: compile/package only; simulation is skipped.

## Notes

- The input is fixed at 518×518 for ViT-S/14 with patch size 14;
- ONNX CPU validation and board numerical comparison are recorded separately;
- The complete deployment package preserves metadata, DAG, weights, RVV, and golden files.
