English | [简体中文](./README.md)

# benchmarks — On-board FPS results

> DINOv2 ViT-S/14 benchmark on NX-7100-D032-M.

## Results

| model | SYSTEM FPS | SUM FPS | NPU run |
|---|---:|---:|---:|
| `dinov2_vits14_518` | **205.36** | **207.58** | **4.817 ms** |

Per-model conditions and reproduce notes: [a2000l/dinov2_vits14_518_en.md](./a2000l/dinov2_vits14_518_en.md).

## Reproduce

The project materials do not contain a verifiable complete board shell command. The recorded configuration is:

```text
/userdata/bsnn/app/bsnn-sampbench -m <modelpath>/metadata.bin -l 100 -c --save-output --out ./results/
```

The benchmark result is retained as the evidence source; it is separate from single-frame application timing.
