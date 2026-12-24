简体中文 | [English](./README_en.md)

# runtime — 板端部署 demo

> 目标芯片 **NX-7100-D032-L**，C/C++ 与 Python 两种实现共用同一套 DINOv2 ViT-S/14 模型包。

| 目录 | 说明 |
|---|---|
| `cpp/` | C/C++ App，OpenCV 图像处理，链接 BSNN runtime |
| `python/` | Python App，OpenCV + NumPy，ctypes 直调 `libbsnnrt` |

> 前置条件：板端已安装 `libbsnnrt v1.5.7`、OpenCV 4.x、Python 3、NumPy（Python App 使用）。

## C/C++ demo

```bash
cd runtime
MODEL=../model/a2000l/dinov2_vits14_518/unpacked/dinov2_vits14_518/metadata.bin
IMAGE=../test_data/puppy_grass_518x518.jpg
./run_c.sh "$MODEL" "$IMAGE" output_c
```

等价直接命令：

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

等价直接命令：

```bash
python3 python/dinov2_app.py \
  -m "$MODEL" \
  -i "$IMAGE" \
  -o output_python
```

每次运行使用不存在的新输出目录，保存原图、裁剪图、Patch/CLS 特征图、结果拼图、FP16 tensor 和 `timing.json`。
