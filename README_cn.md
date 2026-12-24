[English](./README_en.md) | 简体中文

# sesamex-nx7-dinov2

DINOv2 ViT-S/14 特征提取模型在 BST **NX-7100-D032-L** 上的部署工程 —— 1 个 BSTNNX FP16 编译包，包含 C++/C 与 Python 板端单帧 JPG App、Patch 特征图可视化、板端 benchmark 和 CPU/板端数值验证。

- **用途**：输出图像级 `cls_token` 和 patch 级 `patch_tokens` 特征，供检索、分类、分割或其他下游任务使用。
- **上游**：Meta DINOv2，ViT-S/14 预训练模型。
- **工具链**：`bst_ai_tools:2.2.0-a2000l`（`bst_run`，FP16 compile-only，`-salm=auto -tp -ss`）。
- **交叉编译环境**：`hanhai-sdk-manager-25-a2000l`，NX-7100-D032-L SDK，ARM AArch64。
- **板端 runtime**：`libbsnnrt v1.5.7`（BSNN 0.13 API），OpenCV 4.6.x，AArch64 Ubuntu 板端环境。

## 1. 模型与参数

| 参数 | 值 |
|---|---|
| 输入 | `[1,3,518,518]`，RGB，NCHW，FP16 runtime |
| 预处理 | ImageNet mean=`[0.485,0.456,0.406]`，std=`[0.229,0.224,0.225]` |
| 输出 | `cls_token [1,384]`；`patch_tokens [1,1369,384]` |
| 特征网格 | 37×37 patch，patch size=14 |
| 精度 | ONNX FP32 导出；NX-7100-D032-L 编译/板端 FP16 |
| batch | 1 |

> `patch_tokens` 是稠密 patch 特征，不是检测框或分类 logits。Patch 可视化使用每个 patch 与中心 patch 的 cosine similarity；CLS 可视化是 384 通道的 16×24 网格，不具有图像空间语义。

## 2. 支持的模型与板端 FPS

> 测试条件：NX-7100-D032-L，纯推理，batch 1。

| 模型 | FPS |
|---|---:|
| `dinov2_vits14_518` | **205.36** |

> 板端硬件管线纯推理实测；测试环境见 [runtime_envs.md](./runtime_envs.md)。
## 3. 目录结构

```text
├── README.md / README_cn.md / README_en.md   本文件（中文 / 中文 / English）
├── use.md                                    目录用途速览
├── runtime_envs.md                           板端/工具链版本记录
├── manifest.yaml                             模型、ONNX、checkpoint、部署包 SHA256 索引
├── conversion/                               ONNX 检查、导出说明、NX-7100-D032-L 编译说明
├── model/a2000l/                             NX-7100-D032-L 完整编译产物包
├── runtime/                                  C/C++ 与 Python 板端单帧 App 说明
├── evaluator/                                CPU/ONNX/板端数值验证与 App 结果
├── benchmarks/                               板端 FPS、perf 和 bitmatch 结果
└── tools/                                    部署包和板端结果资料说明
```

当前项目只有一个模型变体：`dinov2_vits14_518`。部署时解压 [model/a2000l/dinov2_vits14_518/dinov2_vits14_518.tgz](./model/a2000l/dinov2_vits14_518/dinov2_vits14_518.tgz)，并使用解压后的 `metadata.bin`；不要只复制 `metadata.bin`。

## 4. 模型转换

> 流程：DINOv2 checkpoint 和 source package 导出固定 shape ONNX；source package 用于实例化 DINOv2 ViT-S/14，checkpoint 用于加载预训练权重。

```bash
cd conversion
python3 export_dinov2_vits14_onnx.py \\
  --checkpoint assets/pt/dinov2_vits14_pretrain.pth \\
  --output assets/onnx/dinov2_vits14_518.onnx
```

导出脚本执行 ONNX simplify 和 ONNX Runtime CPU 校验。实际校验结果：`cls_token` 最大误差约 `1.42e-5`，`patch_tokens` 最大误差约 `1.18e-4`。

## 5. 模型编译

> 流程：ONNX 编译为 BSTNNX FP16；在 x86 主机上通过 NX-7100-D032-L docker 工具链执行。

```bash
cd conversion
bash compile.sh
```

实际编译参数：

```text
bst_run -it=f16 -salm=auto -tp -ss --no-color
```

- `-it=f16`：FP16 编译；
- `-salm=auto`：自动搜索 SAL；
- `-tp`：图切分，不支持算子可回退 CPU；
- `-ss`：跳过 simulation；
- `--no-color`：保存纯文本日志。

## 6. 板端测试

> 测试环境：NX-7100-D032-L，AArch64，`libbsnnrt v1.5.7`，OpenCV 4.6.x。

```bash
MODEL_DIR=model/a2000l/dinov2_vits14_518
mkdir -p "$MODEL_DIR/unpacked"
tar -xzf "$MODEL_DIR/dinov2_vits14_518.tgz" -C "$MODEL_DIR/unpacked"
MODEL="$MODEL_DIR/unpacked/dinov2_vits14_518/metadata.bin"

/userdata/bsnn/app/bsnn_sambench \
  -m "$MODEL" \
  -l 100 -c --save-output --out ./results/
```

### 6.1 C/C++ App

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_c.sh "$MODEL" "$IMAGE" output_c
```

C App 使用 OpenCV 读取 JPG，并执行中心方形裁剪、518×518 resize、RGB/归一化、BSNN 推理、Patch/CLS 可视化和计时保存。

### 6.2 Python App

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_python.sh "$MODEL" "$IMAGE" output_python
```

### 6.3 纯推理 FPS

```text
/userdata/bsnn/app/bsnn-sampbench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

已归档结果：SYSTEM `205.36 FPS`，SUM `207.58 FPS`，NPU run `4.817 ms/frame`。

## 7. 可视化与 App 输出

C/Python App 每次输出新目录，包含：

| 文件 | 内容 |
|---|---|
| `input_original.jpg` | 原始 JPG 重新保存结果 |
| `input_crop.jpg` | 中心最大正方形裁剪图 |
| `patch_feature.jpg` | 37×37 patch cosine map，放大为 518×518 |
| `cls_feature.jpg` | CLS 384 通道 16×24 网格图 |
| `result_panel.jpg` | 原图、两类特征图和计时结果 |
| `input_fp16.bin` | `[1,3,518,518]` 输入 tensor |
| `cls_fp16.bin` | `[1,384]` CLS tensor |
| `patch_fp16.bin` | `[1,1369,384]` patch tensor |
| `timing.json` | 分阶段计时和输入输出规格 |

## 8. 验证标准

使用同一编译器 linear input，对 PyTorch CPU、ONNX Runtime CPU 和板端输出逐 tensor 比较：

`MAE = (1/N) Σ |xᵢ − yᵢ|`

`MSE = (1/N) Σ (xᵢ − yᵢ)²`

`RMSE = √MSE`

`cosine = x·y / (‖x‖₂ · ‖y‖₂)`

板端输出与 compiler golden 的 bit-exact 结果：

| 输出 | 结果 |
|---|---|
| `cls_token` | PASS |
| `patch_tokens` | PASS |

CPU/板端同输入结果：

| 输出 | PyTorch vs ONNX cosine | PyTorch vs board cosine | PyTorch vs board MAE |
|---|---:|---:|---:|
| `cls_token` | 0.999999999997 | 0.999618620 | 0.0567372 |
| `patch_tokens` | 0.999999999997 | 0.999595097 | 0.0620035 |

## 9. 许可

项目源代码许可文本见 [LICENSE](./LICENSE)。
