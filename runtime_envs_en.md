English | [简体中文](./runtime_envs.md)

# runtime_envs — Measured environments

## On-board runtime

```
libbsnnrt: v1.5.7 (2026-12-1) — BSNN runtime 0.13 API
chip: BST NX-7100-D032-M, aarch64
OS: Ubuntu 24.04 aarch64
OpenCV: 4.6.x
benchmark: /userdata/bsnn/app/bsnn_sambench
benchmark config: loop=100, parallel=4, compare=1, save-output=1
kernel: bstnpu-v1.1.4
firmware: master-v1.3.3
```

## Host compile toolchain

```
docker image: bst_ai_tools:2.2.0-a2000l
compiler: bst_run 2.2.0
precision: f16
flags: -it=f16 -salm=auto -tp -ss --no-color
simulation: skipped
```

## Export and application environment

```
NX-7100-D032-M application image: hanhai-sdk-manager:25-a2000l
Application container: hanhai-sdk-manager-25-a2000l
SDK: NX-7100-D032-M SDK with environment-setup-sdk
C/C++ target: ARM AArch64
CPU reference: hugsim-RoMaV2 / qwen3vl environment
PyTorch: 2.6.0
ONNX: 1.16.2
ONNX Runtime: 1.18.1
onnxsim: 0.4.36
provider: CPUExecutionProvider
```
