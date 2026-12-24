简体中文 | [English](./README_en.md)

# evaluator — 精度验证

> 对 PyTorch CPU、ONNX Runtime CPU 与 NX-7100-D032-L 板端输出做逐 tensor 对比，指标为 MAE、MSE、RMSE、max_abs 和余弦相似度。

## 验证标准

使用同一 compiler linear input；CPU 端将 FP16 输入转换为 FP32 后分别运行 PyTorch 和 ONNX Runtime，板端输出为 FP16。

`MAE = (1/N) Σ |xᵢ − yᵢ|`

`MSE = (1/N) Σ (xᵢ − yᵢ)²`

`RMSE = √MSE`

`cosine = x·y / (‖x‖₂ · ‖y‖₂)`

比较两路输出：

```text
cls_token    [1,384]
patch_tokens [1,1369,384]
```

## 实测结果

| 输出 | PyTorch vs ONNX cosine | PyTorch vs board cosine | PyTorch vs board MAE | 结果 |
|---|---:|---:|---:|---|
| `cls_token` | 0.999999999997 | 0.999618620 | 0.0567372 | PASS |
| `patch_tokens` | 0.999999999997 | 0.999595097 | 0.0620035 | PASS |

板端输出与 compiler golden 的逐位比较：

| 输出 | bitwise |
|---|---|
| `cls_token` | PASS |
| `patch_tokens` | PASS |

## 结果位置

同输入实验结果：

```text
cpu_board_comparison/same_input_20261218/results.json
cpu_board_comparison/same_input_20261218/manifest.json
```

C/Python App 结果：

```text
app_results/result_c/
app_results/result_python/
```

App 结果包含输入、两路 FP16 输出、Patch/CLS 可视化和 `timing.json`。
