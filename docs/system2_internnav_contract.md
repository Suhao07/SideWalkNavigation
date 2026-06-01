# System2 与 InternNav Runtime 协议

## 1. 稳定边界

ms-swift 训练出的模型在 InternNav 中只作为 System2 使用。InternNav 不应依赖 ms-swift trainer batch，也不应读取训练内部字段。

稳定边界：

```text
InternNav S2SidewalkInput
  -> ms-swift System2 backend
  -> S2SidewalkOutput
  -> optional System1 condition
```

## 2. 输入协议

InternNav runtime 输入：

```text
idx: int
instruction: str
rgb_fpv: np.ndarray[H, W, 3]
bev_map: optional np.ndarray[H, W, 3]
pose: optional (x, y, yaw)
history_rgb_fpv: optional list[np.ndarray]
history_bev_map: optional list[np.ndarray]
```

ms-swift backend 必须将其转换为：

```text
messages:
  user content contains <image> tokens and SideWalk prompt

images:
  [FPV, BEV] or [FPV]
```

## 3. 输出协议

System2 输出必须满足：

```text
trajectory_norm:
  shape [N, 2]
  dtype float32
  coordinate normalized FPV [0, 1]

trajectory_pixel:
  optional shape [N, 2]
  only for visualization or pixel prompt compatibility

trajectory_text:
  raw generated text, optional

traj_latents:
  optional shape [B, n_query, D]
  dtype follows model hidden dtype
  device follows model device
```

InternNav `S2SidewalkOutput` 映射：

```text
output_trajectory = trajectory_norm as numpy [N, 2]
output_action     = fallback discrete action only when trajectory is unavailable
output_latent     = traj_latents for System1
output_reasoning  = raw text or structured CoT text
```

## 4. 坐标规则

跨仓库统一使用：

```text
模型内部: normalized FPV coordinates [0, 1]
bundle: normalized_fpv
评估/overlay: 按 image_width/image_height 转 pixel
prompt text: 可以输出 pixel text，但 parser 后必须转 normalized
```

禁止在 System1 runtime 中猜测坐标类型。若 bundle 写的是 `normalized_fpv`，InternNav 下游就按 normalized 处理。

## 5. Bundle 协议

每个可运行 System2 版本必须导出：

```json
{
  "schema_version": "sidewalk_system2_v1",
  "phase": "phase1",
  "base_model": "Qwen/Qwen3.5-4B",
  "adapter_dir": "checkpoint-xxx",
  "checkpoint_dir": "checkpoint-xxx",
  "num_trajectory_points": 16,
  "trajectory_coord": "normalized_fpv",
  "prompt_template": "baseline_trajectory",
  "enable_thinking": false,
  "seg_num_classes": null,
  "ms_swift_commit": "abc123",
  "internnav_min_commit": "def456"
}
```

Phase 2 可增加：

```json
{
  "seg_num_classes": 31,
  "seg_labelmap_path": "PAVE_labelmap.json",
  "semantic_label_format": "label_png_uint8"
}
```

## 6. Phase 兼容性

| Phase | InternNav 可用字段 | System1 可用性 |
| --- | --- | --- |
| Phase0 | `trajectory_text`, parsed `trajectory_norm` | 不保证 latent |
| Phase1 | `trajectory_norm`, optional `traj_latents` | 可接 System1 smoke |
| Phase2 | Phase1 + optional seg/grounding debug | 不改变 System1 主协议 |

Phase2 segmentation 只能作为 debug 或辅助 grounding，不应成为 System1 必需输入。

## 7. Import 规则

ms-swift 可以有轻量 `internnav_adapter.py`，但不能 import InternNav runtime。

InternNav 可以新增 ms-swift backend，但建议只在 runtime 环境中 import：

```python
from swift.sidewalk_nav.infer import load_sidewalk_model
from swift.sidewalk_nav.internnav_adapter import SidewalkSystem2Adapter
```

如果环境冲突，优先将 ms-swift System2 backend 作为独立进程或服务加载，InternNav 通过 JSON/RPC 调用。

## 8. 必须测试

跨仓 smoke test：

```text
1. ms-swift loads bundle
2. dummy FPV + BEV -> text trajectory
3. dummy FPV + BEV -> head trajectory
4. optional: hidden -> traj_latents [B, n_query, D]
5. InternNav S2SidewalkOutput.validate() returns true
6. optional: System1 receives traj_latents and runs one forward/inference step
```

失败时按边界定位：

```text
prompt/parser mismatch       -> protocol issue
checkpoint missing head      -> ms-swift bundle issue
output shape mismatch        -> schema issue
System1 dtype/device mismatch -> InternNav adapter issue
```

