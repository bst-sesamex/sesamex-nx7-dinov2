English | [简体中文](./README.md)

# evaluator — Numerical validation

> Compares PyTorch CPU, ONNX Runtime CPU, and NX-7100-D032-L board outputs tensor by tensor using MAE, MSE, RMSE, max_abs, and cosine similarity.

## Standard

The same compiler linear input is used for all backends. CPU backends cast the FP16 input to FP32; board outputs remain FP16.

`MAE = (1/N) Σ |xᵢ − yᵢ|`

`MSE = (1/N) Σ (xᵢ − yᵢ)²`

`RMSE = √MSE`

`cosine = x·y / (‖x‖₂ · ‖y‖₂)`

Compared outputs:

```text
cls_token    [1,384]
patch_tokens [1,1369,384]
```

## Results

| output | PyTorch vs ONNX cosine | PyTorch vs board cosine | PyTorch vs board MAE | result |
|---|---:|---:|---:|---|
| `cls_token` | 0.999999999997 | 0.999618620 | 0.0567372 | PASS |
| `patch_tokens` | 0.999999999997 | 0.999595097 | 0.0620035 | PASS |

Board output versus compiler golden:

| output | bitwise |
|---|---|
| `cls_token` | PASS |
| `patch_tokens` | PASS |

## Result locations

Same-input experiment results:

```text
cpu_board_comparison/same_input_20261218/results.json
cpu_board_comparison/same_input_20261218/manifest.json
```

C/Python application results:

```text
app_results/result_c/
app_results/result_python/
```

The application results contain the input, both FP16 outputs, Patch/CLS visualizations, and `timing.json`.
