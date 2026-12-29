简体中文 | [English](./README_en.md)

# tools — 辅助脚本

| 脚本/资料 | 用途 |
|---|---|
| `check_onnx.sh` | 检查 ONNX 模型结构、输入输出和算子 |
| `compile_dinov2_vits14.sh` | NX-7100-D032-M FP16 编译工作流；执行前配置 `ROOT` |
| `package_board_runtime.sh` | 生成 runtime 风格板端部署包 |
| `run_c.sh` | 运行 C/C++ 单帧 JPG App |
| `run_python.sh` | 运行 Python 单帧 JPG App |
| `board_package_20261217_runtime.tar.gz` | 已生成的 NX-7100-D032-M 板端部署包 |

典型流程：

```bash
# ONNX 检查
bash tools/check_onnx.sh

# 模型编译；先配置 tools/compile_dinov2_vits14.sh 中的 ROOT
bash tools/compile_dinov2_vits14.sh

# 生成板端部署包
bash tools/package_board_runtime.sh

# 板端 App
bash tools/run_c.sh <metadata.bin> <input.jpg> <new_output_dir>
bash tools/run_python.sh <metadata.bin> <input.jpg> <new_output_dir>
```

板端模型包使用完整 `.tgz`，解压后再将 `metadata.bin` 传给 App。