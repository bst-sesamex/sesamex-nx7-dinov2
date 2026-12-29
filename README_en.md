English | [简体中文](./README_cn.md)

# sesamex-nx7-dinov2

DINOv2 ViT-S/14 image feature extraction deployment project for BST **NX-7100-D032-M** — one BSTNNX FP16 package with C/C++ and Python single-JPEG board applications, Patch feature visualization, board benchmark records, and CPU/board numerical validation.

- **Purpose**: produce image-level `cls_token` and patch-level `patch_tokens` features for retrieval, classification, segmentation, and downstream tasks.
- **Upstream**: Meta DINOv2, ViT-S/14 pretrained model.
- **Toolchain**: `bst_ai_tools:2.2.0-a2000l` (`bst_run`, FP16 compile-only, `-salm=auto -tp -ss`).
- **Cross-compilation environment**: `hanhai-sdk-manager-25-a2000l`, NX-7100-D032-M SDK, ARM AArch64.
- **Board runtime**: `libbsnnrt v1.5.7` (BSNN 0.13 API), OpenCV 4.6.x, AArch64 Ubuntu board environment.

## 1. Model and parameters

| item | value |
|---|---|
| input | `[1,3,518,518]`, RGB, NCHW, FP16 runtime |
| preprocessing | ImageNet mean=`[0.485,0.456,0.406]`, std=`[0.229,0.224,0.225]` |
| outputs | `cls_token [1,384]`; `patch_tokens [1,1369,384]` |
| feature grid | 37×37 patches, patch size 14 |
| precision | ONNX FP32 export; NX-7100-D032-M FP16 compile/runtime |
| batch | 1 |

> `patch_tokens` are dense patch features, not detection boxes or classification logits. The Patch visualization uses cosine similarity between each patch and the center patch; the CLS visualization is a 16×24 grid of 384 channels and has no image-space meaning.

## 2. Supported models & on-board FPS

> Conditions: NX-7100-D032-M, pure inference, batch 1.

| model | FPS |
|---|---:|
| `dinov2_vits14_518` | **205.36** |

> Measured on the board hardware pipeline. See [runtime_envs_en.md](./runtime_envs_en.md) for the environment.

## 3. Layout

```text
├── README.md / README_cn.md / README_en.md   project overview
├── use.md                                    directory guide
├── runtime_envs.md                           board/toolchain environment
├── manifest.yaml                             model, ONNX, checkpoint, package hashes
├── conversion/                               ONNX inspection, export notes, NX-7100-D032-M compile
├── model/a2000l/                             complete NX-7100-D032-M compiled package
├── runtime/                                  C/C++ and Python single-JPEG applications
├── evaluator/                                CPU/ONNX/board validation and app results
├── benchmarks/                               board FPS and benchmark records
└── tools/                                    deployment package and board result references
```

The project contains one model variant: `dinov2_vits14_518`. Deploy by extracting [model/a2000l/dinov2_vits14_518/dinov2_vits14_518.tgz](./model/a2000l/dinov2_vits14_518/dinov2_vits14_518.tgz) and using the extracted `metadata.bin`; do not copy only `metadata.bin`.

## 4. Conversion

> Pipeline: export a fixed-shape ONNX from the DINOv2 checkpoint and source package. The source package instantiates the DINOv2 ViT-S/14 architecture; the checkpoint provides pretrained weights.

```bash
cd conversion
python3 export_dinov2_vits14_onnx.py \
  --checkpoint assets/pt/dinov2_vits14_pretrain.pth \
  --output assets/onnx/dinov2_vits14_518.onnx
```

The export script runs ONNX simplification and ONNX Runtime CPU validation. The observed maximum errors are approximately `1.42e-5` for `cls_token` and `1.18e-4` for `patch_tokens`.

## 5. Compile

> Pipeline: compile ONNX to BSTNNX FP16 inside the NX-7100-D032-M docker toolchain.

```bash
cd conversion
bash compile.sh
```

Compile flags:

```text
bst_run -it=f16 -salm=auto -tp -ss --no-color
```

- `-it=f16`: FP16 compilation;
- `-salm=auto`: automatic SAL search;
- `-tp`: graph partitioning with CPU fallback where needed;
- `-ss`: skip simulation;
- `--no-color`: save plain-text logs.

## 6. On-board test

> Environment: NX-7100-D032-M, AArch64, `libbsnnrt v1.5.7`, OpenCV 4.6.x.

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

The C App uses OpenCV for JPG decoding, center-square crop, 518×518 resize, RGB conversion/normalization, BSNN inference, Patch/CLS visualization, and timing output.

### 6.2 Python App

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_python.sh "$MODEL" "$IMAGE" output_python
```

### 6.3 Pure inference FPS

```text
/userdata/bsnn/app/bsnn_sambench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

Archived result: SYSTEM `205.36 FPS`, SUM `207.58 FPS`, NPU run `4.817 ms/frame`.

## 7. Visualization & App output

Each C/Python App run uses a new output directory and saves:

| file | content |
|---|---|
| `input_original.jpg` | re-saved original JPG |
| `input_crop.jpg` | center-square crop |
| `patch_feature.jpg` | 37×37 Patch cosine map, enlarged to 518×518 |
| `cls_feature.jpg` | 384 CLS channels arranged as a 16×24 grid |
| `result_panel.jpg` | original image, both feature maps, and timing |
| `input_fp16.bin` | `[1,3,518,518]` input tensor |
| `cls_fp16.bin` | `[1,384]` CLS tensor |
| `patch_fp16.bin` | `[1,1369,384]` Patch tensor |
| `timing.json` | stage timings and tensor contract |

## 8. Validation standard

The same compiler linear input is used for PyTorch CPU, ONNX Runtime CPU, and board tensor comparison:

`MAE = (1/N) Σ |xᵢ − yᵢ|`

`MSE = (1/N) Σ (xᵢ − yᵢ)²`

`RMSE = √MSE`

`cosine = x·y / (‖x‖₂ · ‖y‖₂)`

Board output versus compiler golden:

| output | result |
|---|---|
| `cls_token` | PASS |
| `patch_tokens` | PASS |

CPU/board same-input results:

| output | PyTorch vs ONNX cosine | PyTorch vs board cosine | PyTorch vs board MAE |
|---|---:|---:|---:|
| `cls_token` | 0.999999999997 | 0.999618620 | 0.0567372 |
| `patch_tokens` | 0.999999999997 | 0.999595097 | 0.0620035 |

## 9. License

The source license text is provided in [LICENSE](./LICENSE).
