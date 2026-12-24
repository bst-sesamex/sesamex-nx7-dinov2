简体中文 | [English](./README_en.md)

# conversion — 模型编译

> 流程：DINOv2 ViT-S/14 checkpoint 和 source package 导出固定 shape ONNX，再经 docker 工具链编译为 BSTNNX FP16，目标芯片 **NX-7100-D032-L**。

```text
checkpoint + official DINOv2 source package
  --export_dinov2_vits14_onnx.py--> conversion/assets/onnx/dinov2_vits14_518.onnx
  --configured compile workflow--> model/a2000l/dinov2_vits14_518/
```

`source package` 是 Meta 官方 DINOv2 源码树，用于实例化 DINOv2 ViT-S/14 模型结构；checkpoint 用于加载预训练权重。官方仓库下载：

```bash
git clone https://github.com/facebookresearch/dinov2.git source
```

| 文件 | 说明 |
|---|---|
| `export_dinov2_vits14_onnx.py` | DINOv2 ONNX 导出、simplify 和 ONNX Runtime CPU 校验 |
| `assets/pt/` | DINOv2 ViT-S/14 checkpoint |
| `assets/onnx/` | 已生成的静态 ONNX |
| `compile.sh` | NX-7100-D032-L FP16 编译工作流模板；执行前需要配置 `ROOT` |
| `../tools/check_onnx.sh` | 原始 checker 脚本；当前脚本含源工作区路径，不能直接作为可移植命令使用 |

## 使用方法

### 1. 准备 source package

如果项目根目录没有 `source/`，先从官方 DINOv2 仓库下载：

```bash
git clone https://github.com/facebookresearch/dinov2.git source
```

### 2. 导出 ONNX

从项目根目录进入 `conversion/`：

```bash
python3 export_dinov2_vits14_onnx.py \\
  --checkpoint assets/pt/dinov2_vits14_pretrain.pth \\
  --output assets/onnx/dinov2_vits14_518.onnx
```

### 3. 检查 ONNX

当前 `tools/check_onnx.sh` 含原始工作区路径。为使用当前 GitLab 相对目录，执行等价的可移植检查：

```bash
python3 -I -c '
import collections, onnx
m = onnx.load("assets/onnx/dinov2_vits14_518.onnx")
onnx.checker.check_model(m, full_check=True)
print("input/output checker: PASS")
print("operators:", sorted(collections.Counter(n.op_type for n in m.graph.node).items()))
'
```

### 4. 编译

`compile.sh` 是原始 NX-7100-D032-L 编译工作流模板，当前文件中的 `ROOT=/<user_define_path>` 需要在执行前替换为实际编译工作区；不能直接按未配置状态执行：

```bash
bash compile.sh
```

编译参数：

```bash
bst_run -m=<dinov2_vits14_518.onnx> -it=f16 -salm=auto -tp -ss --no-color
```

- `-it=f16`：FP16 编译，无需量化或校准；
- `-salm=auto`：自动搜索 SAL；
- `-tp`：图切分/CPU fallback；
- `-ss`：只验证编译和打包，不执行 simulation。

## 说明

- 输入固定为 518×518，与 ViT-S/14 patch size=14 兼容；
- ONNX CPU 校验和板端数值比较分别记录；
- 完整部署包保留 runtime 所需的 metadata、DAG、weight、RVV 和 golden 文件。
