English | [简体中文](./README.md)

# runtime — On-board demos

> Target chip **NX-7100-D032-M**. C/C++ and Python share the same DINOv2 ViT-S/14 model package.

| directory | description |
|---|---|
| `cpp/` | C/C++ app with OpenCV image processing and BSNN runtime |
| `python/` | Python app with OpenCV + NumPy and ctypes direct `libbsnnrt` binding |

> Prerequisites: board `libbsnnrt v1.5.7`, OpenCV 4.x, Python 3, and NumPy for the Python app.

## C/C++ demo

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_c.sh "$MODEL" "$IMAGE" output_c
```

Equivalent direct command:

```bash
./cpp/dinov2_app "$MODEL" "$IMAGE" output_c
```

## Python demo

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_python.sh "$MODEL" "$IMAGE" output_python
```

Equivalent direct command:

```bash
python3 python/dinov2_app.py \
  -m "$MODEL" \
  -i "$IMAGE" \
  -o output_python
```

Each run uses a new output directory and saves the original/cropped images, Patch/CLS visualizations, result panel, FP16 tensors, and `timing.json`.
