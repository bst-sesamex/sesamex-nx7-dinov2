English | [简体中文](./README.md)

# tools — Helper scripts

| script/artifact | purpose |
|---|---|
| `check_onnx.sh` | check ONNX structure, inputs/outputs, and operators |
| `compile_dinov2_vits14.sh` | NX-7100-D032-L FP16 compile workflow; configure `ROOT` before execution |
| `package_board_runtime.sh` | build the runtime-style board package |
| `run_c.sh` | run the C/C++ single-JPEG application |
| `run_python.sh` | run the Python single-JPEG application |
| `board_package_20261217_runtime.tar.gz` | generated NX-7100-D032-L deployment package |

Typical flow:

```bash
# ONNX inspection
bash tools/check_onnx.sh

# model compilation; configure ROOT in tools/compile_dinov2_vits14.sh first
bash tools/compile_dinov2_vits14.sh

# board package
bash tools/package_board_runtime.sh

# board applications
bash tools/run_c.sh <metadata.bin> <input.jpg> <new_output_dir>
bash tools/run_python.sh <metadata.bin> <input.jpg> <new_output_dir>
```

Deploy the complete model `.tgz`, extract it on the board, and pass the extracted `metadata.bin` to the applications.
