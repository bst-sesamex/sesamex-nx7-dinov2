English | [简体中文](./use.md)

# use — Directory guide

1. `model/` — NX-7100-D032-L BSTNNX FP16 deployment package for `dinov2_vits14_518`.
2. `runtime/` — OpenCV + BSNN C/C++ app and Python ctypes app calling `libbsnnrt`.
3. `conversion/` — DINOv2 ONNX inspection, export notes, and NX-7100-D032-L compilation.
4. `evaluator/` — PyTorch/ONNX/board tensor metrics and C/Python app results.
5. `benchmarks/` — DINOv2 board FPS, NPU run, and bit-exact records.
6. `test_data/` — JPG input, crop, Patch/CLS feature images, and C/Python result panels.
7. `tools/` — ONNX checks, compile/runtime wrappers, deployment package, and experiment references.
