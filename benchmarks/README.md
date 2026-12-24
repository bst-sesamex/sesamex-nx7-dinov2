简体中文 | [English](./README_en.md)

# benchmarks — 板端 FPS 实测

> DINOv2 ViT-S/14 在 NX-7100-D032-L 上的板端 FPS 实测。

## 实测 FPS

| 模型 | FPS |
|---|---:|
| `dinov2_vits14_518` | **205.36** |

详细测试条件和复现说明见 [a2000l/dinov2_vits14_518.md](./a2000l/dinov2_vits14_518.md)。

## 复现

板端 benchmark 命令：

```bash
/userdata/bsnn/app/bsnn_sambench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

环境见 [runtime_envs.md](../runtime_envs.md)。
