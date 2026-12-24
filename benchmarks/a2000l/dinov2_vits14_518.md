简体中文 | [English](./dinov2_vits14_518_en.md)

# Benchmark — DINOv2 ViT-S/14 特征提取

| 项目 | 值 |
|---|---|
| 任务 | DINOv2 ViT-S/14 image feature extraction |
| 芯片 | NX-7100-D032-L |
| 精度 | FP16（BSTNNX `f16`） |
| 输入 | `[1,3,518,518]` FP16/NCHW，batch 1 |
| 输出 | `cls_token [1,384]`；`patch_tokens [1,1369,384]` |
| 指标 | FPS，纯推理，batch 1 |
| 工具 | `/userdata/bsnn/app/bsnn_sambench` |
| 迭代 | 100，4 并行 |
| runtime | libbsnnrt v1.5.7 |

## 实测结果

| 模型 | FPS |
|---|---:|
| `dinov2_vits14_518` | **205.36** |

## 复现

板端 benchmark：

```bash
/userdata/bsnn/app/bsnn_sambench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

模型准备和功能验证：

```bash
MODEL_DIR=model/a2000l/dinov2_vits14_518
mkdir -p "$MODEL_DIR/unpacked"
tar -xzf "$MODEL_DIR/dinov2_vits14_518.tgz" -C "$MODEL_DIR/unpacked"
MODEL="$MODEL_DIR/unpacked/dinov2_vits14_518/metadata.bin"

# C App
./runtime/run_c.sh "$MODEL" test_data/puppy_grass_518x518.jpg output_c

# Python App
./runtime/run_python.sh "$MODEL" test_data/puppy_grass_518x518.jpg output_python
```

环境说明见 [../../runtime_envs.md](../../runtime_envs.md)，逐 tensor 数值验证见 [../../evaluator/README.md](../../evaluator/README.md)。
