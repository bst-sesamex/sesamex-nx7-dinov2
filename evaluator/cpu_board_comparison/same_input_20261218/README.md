# DINOv2 same-input CPU/board comparison

## Input provenance

- input: `model/a2000l/dinov2_vits14_518/linear_input/linear_in_tid0.bin`
- input SHA-256: `036d1089a548d5577ec4783fe04a6c094a86534a388b5517abf05cf05909d6a4`
- board_result does not contain a separate input dump; bitmatch.log identifies the benchmark input as the compiled linear_input and confirms bit-exact match against linear_output.
- CPU input is the same little-endian FP16 tensor, cast to FP32 before PyTorch/ONNX CPU inference.

## Board golden check

- cls_token bitwise board vs golden: `True`
- patch_tokens bitwise board vs golden: `True`

## Comparisons

| Output | Comparison | Cosine | MAE | MSE | RMSE | max_abs |
|---|---|---:|---:|---:|---:|---:|
| `cls_token` | `torch_vs_onnx` | 1 | 4.54457707e-06 | 3.3972762e-11 | 5.82861579e-06 | 2.00271606e-05 |
| `cls_token` | `torch_vs_board` | 0.99961862 | 0.0567372383 | 0.00504558721 | 0.071032297 | 0.212696433 |
| `cls_token` | `onnx_vs_board` | 0.999618597 | 0.0567391074 | 0.0050458891 | 0.0710344219 | 0.212703943 |
| `patch_tokens` | `torch_vs_onnx` | 1 | 4.94174671e-06 | 4.30291662e-11 | 6.55966205e-06 | 0.00016784668 |
| `patch_tokens` | `torch_vs_board` | 0.999595097 | 0.0620034823 | 0.0062115258 | 0.0788132337 | 0.648826599 |
| `patch_tokens` | `onnx_vs_board` | 0.999595094 | 0.0620037365 | 0.00621156585 | 0.0788134877 | 0.648815155 |

## Interpretation boundary

- Board FP16 values are cast to FP64 only for metric calculation; this does not imply board computation was FP64.
- The board output is compared under the compiled model's linear input provenance, not a newly decoded JPG.
- `board vs golden bitwise=True` is the compiler/runtime bitmatch evidence; CPU comparisons quantify FP32 CPU vs board FP16 differences.
- See `results.json` for complete statistics, hashes, and all metrics.
