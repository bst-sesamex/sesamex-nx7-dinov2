简体中文 | [English](./use_en.md)

# use — 目录说明

1. `model/`
   - NX-7100-D032-M BSTNNX FP16 编译产物，当前包含 `dinov2_vits14_518`。
2. `runtime/`
   - 板端部署工程：`cpp/` 为 OpenCV + BSNN C/C++ App，`python/` 为 ctypes 直调 `libbsnnrt` 的 Python App。
3. `conversion/`
   - ONNX 检查、DINOv2 导出说明和 NX-7100-D032-M 编译入口。
4. `evaluator/`
   - PyTorch CPU、ONNX CPU、板端输出的 cosine/MAE/MSE/RMSE/max_abs 比较，以及 C/Python App 结果。
5. `benchmarks/`
   - DINOv2 ViT-S/14 板端 FPS、NPU run 和 bit-exact 结果。
6. `test_data/`
   - JPG 输入、裁剪图、Patch/CLS 特征图和 C/Python 结果拼图。
7. `tools/`
   - ONNX 检查、模型编译、板端运行 wrapper、部署包和实验归档资料。
