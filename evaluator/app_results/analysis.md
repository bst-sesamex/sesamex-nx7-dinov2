# DINOv2 ViT-S/14 NX-7100-D032-L 应用结果分析（最新）

## 1. 分析范围

本报告只分析当前目录下最新的两个应用结果：

```text
app/results/result_c/
app/results/result_python/
```

本次结果包含 C 和 Python 两个入口的单帧 JPG 运行结果。当前目录没有新的 `bsnn-sambench` 日志，因此本报告不新增官方 benchmark FPS 或 bitmatch 结论；此前官方 sambench 结果仍是独立的历史证据。

输入图像规格：

- source width/height：`518×518`
- crop：`518×518`，因此本次没有实际裁剪边界变化
- input：FP16、NCHW、`[1,3,518,518]`
- output 0：`cls_token`，FP16、`[1,384]`
- output 1：`patch_tokens`，FP16、`[1,1369,384]`

## 2. 最新结果摘要

| 项目 | C | Python |
|---|---:|---:|
| `read_ms` | 8.358 ms | 7.810 ms |
| `preprocess_ms` | 6.956 ms | 20.596 ms |
| `inference_ms` | 11.663 ms | 12.360 ms |
| `bsnn_run_wait_ms` | 4.934 ms | 4.949 ms |
| `visualization_ms` | 1.865 ms | 5.819 ms |
| `save_ms` | 11.326 ms | 22.754 ms |
| `model_init_ms` | 73.260 ms | 84.126 ms |
| `frame_total_ms` | **120.045 ms** | **164.009 ms** |

### 推荐引用

C 单帧完整应用：

```text
frame_total_ms = 120.045 ms
inference_ms   = 11.663 ms
bsnn_run_wait  = 4.934 ms
```

Python 单帧完整应用：

```text
frame_total_ms = 164.009 ms
inference_ms   = 12.360 ms
bsnn_run_wait  = 4.949 ms
```

## 3. C/Python 输出一致性

以下文件在 C 和 Python 之间逐字节一致：

| 文件 | 结果 |
|---|---|
| `input_fp16.bin` | identical |
| `cls_fp16.bin` | identical |
| `patch_fp16.bin` | identical |
| `patch_feature.jpg` | identical |
| `cls_feature.jpg` | identical |
| `input_original.jpg` | identical |
| `input_crop.jpg` | identical |

SHA-256 摘要：

```text
input_fp16.bin   8a5343b611e2183ee7830927f40db1328018e3ddae4f5b35e2ac56a5c0a67f48
cls_fp16.bin     52cc3003316c69f5621d124b3036f84582e4674323e8273458f4384639baaaa8
patch_fp16.bin   fe45571bbfc971591e39d70059debb2b748959b65844230cc8ab1f1cf46eeefd
patch_feature.jpg 7bd71ee9779db7a433396fe80304316f1993ac397a0b669ebe13ca0eedf3baf0
cls_feature.jpg   aefba5327abf2ff4cdc524e2c42a15442811497b70e06ba1f30692074c8aa546
```

`result_panel.jpg` 不一致是正常的，因为其中包含各入口独立测量的耗时文字；它不是 tensor 一致性判断依据。

结论：

1. C 和 Python 使用了相同的 JPG 和预处理结果；
2. 两个入口的 CLS、Patch 原始 FP16 输出完全一致；
3. Patch cosine map 和 CLS channel map 完全一致；
4. 当前 Python 直接 runtime binding 和 C 入口在功能输出上对齐；
5. 两个入口共用同一模型和同一板端 BSNN runtime，因此这是应用入口一致性证据，不是两套独立 NPU runtime 的独立交叉验证。

## 4. 最新耗时分析

### 4.1 读图

```text
C      8.358 ms
Python 7.810 ms
```

两者接近，差异为 `0.547 ms`，属于单次 JPG 解码和调度波动范围，不构成显著差异。

### 4.2 预处理

```text
C      6.956 ms
Python 20.596 ms
```

本次 C 比 Python 快 `13.640 ms`，约快 `2.96×`。这与此前旧版本结果相反，说明单帧测量受板端 CPU 调度、Python interpreter/NumPy 初始化、runtime 内存绑定和系统状态影响较大，不能仅凭一次运行宣称某种语言的稳定优势。

当前结果中，Python 的预处理明显偏高，是 Python 总耗时增加的主要来源之一。建议后续各入口分别重复 10～30 次，并将模型初始化移出循环后再比较稳态处理耗时。

### 4.3 推理

应用侧完整 inference：

```text
C      11.663 ms
Python 12.360 ms
```

Python 比 C 高 `0.697 ms`。

仅 BSNN task 的 run/wait：

```text
C      4.934 ms
Python 4.949 ms
```

两者只差 `0.015 ms`，说明 NPU 执行本身一致。应用侧 `inference_ms` 的额外部分主要来自：

- 输入 CPU memory acquire；
- 输入复制和同步；
- BSNN preprocess；
- 输出 acquire；
- postprocess；
- 输出同步和复制。

因此，本次 Python 与 C 的主要差异不在 NPU kernel，而在 runtime wrapper 和 CPU 侧调用路径。

### 4.4 可视化

```text
C      1.865 ms
Python 5.819 ms
```

Python 比 C 高 `3.954 ms`，约为 C 的 `3.12×`。

本次结果与旧版本中 Python 更快的结果相反，说明当前单帧结果受到 Python runtime/NumPy 调度和系统状态影响。两者图像逐字节一致，证明数值和映射公式没有差异；这里只能判断当前这一次运行的耗时，不能据此给出普遍语言性能结论。

### 4.5 保存

```text
C      11.326 ms
Python 22.754 ms
```

Python 比 C 高 `11.428 ms`。两种实现保存的文件集合相同、文件大小相同；差异可能来自：

- Python 文件写入路径和 NumPy `.tofile()` 调度；
- Python runtime/解释器调度；
- 单次运行的文件系统缓存和 CPU 负载；
- Python 版本将结果图和多路 bin 在同一解释器进程中保存。

`save_ms` 应理解为本次单帧观测，不应作为稳定吞吐指标。

### 4.6 模型初始化

```text
C      73.260 ms
Python 84.126 ms
```

Python 比 C 高 `10.866 ms`。Python 直接 ctypes runtime 需要：

- 动态加载 `libbsnnrt.so`；
- 创建 ctypes binding；
- 查询 tensor attributes；
- 创建和绑定 input/output BSNN memory；
- 创建长期 dataunit。

因此 Python 冷启动初始化略慢是合理的。若需要降低单帧总耗时，应保持进程常驻并复用 `BSNNModel`，不要每张图片重新初始化模型。

## 5. 单帧总耗时分析

```text
C      120.045 ms
Python 164.009 ms
```

Python 比 C 高 `43.963 ms`，约高 `36.6%`。

本次总耗时差异主要来自：

| 来源 | Python 相对 C 增量 |
|---|---:|
| model init | +10.866 ms |
| preprocess | +13.640 ms |
| inference | +0.697 ms |
| visualization | +3.954 ms |
| save | +11.428 ms |
| read | -0.547 ms |
| 合计与 frame total 差异 | 约 +43.963 ms |

本次结果说明：

- C 入口当前冷启动单帧总耗时更低；
- 两个入口的 NPU run/wait 时间几乎相同；
- Python 的主要开销在冷启动、预处理、可视化和文件保存，而不是 NPU 推理。

## 6. 与历史结果的关系

此前 `board_package_20261217/results/` 中的旧结果属于不同代码版本：

- 旧版 Python 通过自定义 C engine wrapper；
- 旧版 C 使用另一套 runtime 内存绑定路径；
- 当前结果使用重构后的 runtime 风格，并恢复了当前 DINOv2 板端所需的 `bsnn_mem_create + bsnn_set_*_mem` 初始化绑定。

因此，当前结果应作为新的应用结果记录，不能与旧版结果直接混合平均。当前结果也没有附带新的 sambench 日志，因此不能从本目录更新官方 benchmark FPS 或 bitmatch 数字。

## 7. 特征图结论

两个入口生成的图像完全一致：

- `patch_feature.jpg`：37×37 Patch token 与中心 Patch token 的 cosine similarity，最近邻放大为 518×518；
- `cls_feature.jpg`：384 个 CLS 通道按 16×24 网格排列，值裁剪到 [-2,2]；
- `result_panel.jpg`：原图、Patch map、CLS map 和计时展示。

Patch map 中主体区域的响应明显高于背景，符合当前 puppy 图像的空间特征分布。CLS channel map 仅是通道排列，不应解释为空间定位热力图。

## 8. 当前结论边界

### 已确认

1. 最新 C App 成功完成 JPG 读取、预处理、BSNN 推理、特征可视化和结果保存。
2. 最新 Python App 成功完成同样流程。
3. C/Python 输入 FP16、CLS 输出、Patch 输出和特征 JPG 均逐字节一致。
4. C/Python 的 BSNN run/wait 时间约为 `4.94 ms`，NPU 执行路径一致。
5. 当前单帧冷启动结果为 C `120.045 ms`、Python `164.009 ms`。

### 尚未确认

1. 当前目录没有新的 `bsnn-sambench` 输出，因此没有新的官方 FPS 数字。
2. 当前目录没有新的 bitmatch 日志，因此不新增当前重构版本的 golden bitmatch 结论。
3. 当前是单次单帧测试，不代表常驻应用稳态 FPS。
4. 当前没有多次重复统计，不能对 C/Python 的平均性能和方差做稳定结论。

## 9. 推荐后续性能测试

如需比较两个入口的实际稳定性能，建议：

1. 每个入口只初始化一次 `BSNNModel`/BSNN context；
2. 使用同一 JPG 连续运行 10～30 次；
3. 第 1 次作为 warmup，不计入平均值；
4. 分别统计 read、preprocess、inference、visualization、save；
5. 同时保存 `min/mean/max/std`；
6. 另用 sambench 统计纯模型 pipeline FPS；
7. 不把单帧 `frame_total_ms` 换算成官方 benchmark FPS。

当前最新结果文件均保留在：

```text
app/results/result_c/
app/results/result_python/
```
