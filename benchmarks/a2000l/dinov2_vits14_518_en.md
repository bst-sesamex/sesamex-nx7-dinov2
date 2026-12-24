English | [简体中文](./dinov2_vits14_518.md)

# Benchmark — DINOv2 ViT-S/14 feature extraction

| item | value |
|---|---|
| task | DINOv2 ViT-S/14 image feature extraction |
| chip | NX-7100-D032-L |
| precision | FP16 (BSTNNX `f16`) |
| input | FP16/NCHW `[1,3,518,518]`, batch 1 |
| outputs | `cls_token [1,384]`; `patch_tokens [1,1369,384]` |
| metric | pure inference FPS, batch 1 |
| tool | `/userdata/bsnn/app/bsnn_sambench` |
| iterations | 100, 4 parallel |
| runtime | libbsnnrt v1.5.7 |

## Results

| model | FPS |
|---|---:|
| `dinov2_vits14_518` | **205.36** |

## Reproduce

Board benchmark:

```bash
/userdata/bsnn/app/bsnn_sambench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

Model preparation and application checks:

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

Environment details: [../../runtime_envs_en.md](../../runtime_envs_en.md).
