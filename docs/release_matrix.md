# SideWalk Release Matrix

本文件记录可复现实验组合。只有两个仓库工作区干净、smoke test 通过后，才应将条目标记为 `ready` 或 `released`。

## 当前工作区快照

| Component | Path | Branch | Commit | Status |
| --- | --- | --- | --- | --- |
| ms-swift | `repos/ms-swift` | `feat/sidewalk-navigation` | `0f2dd66c59b3e256f19331284461f73720f97b78` | submodule snapshot |
| InternNav | `repos/InternNav` | `feat/SAM-supervisor-and-QA-module` | `7e3f8a85090547d5dcb1c7dddeb8157b2feb849f` | submodule snapshot |

## Release Matrix

| E2E Version | ms-swift Commit | InternNav Commit | Bundle | Smoke Status | Notes |
| --- | --- | --- | --- | --- | --- |
| `dev-local-2026-06-01` | `0f2dd66c59b3e256f19331284461f73720f97b78` | `7e3f8a85090547d5dcb1c7dddeb8157b2feb849f` | pending | partial | Current local development state; do not tag until both worktrees are clean. |

## 更新规则

新增 release 行时必须填写：

- ms-swift commit
- InternNav commit
- System2 bundle path or artifact id
- smoke test result
- known limitations

示例：

```markdown
| `sidewalk-e2e-v0.1.0` | `abc123` | `def456` | `qwen3_5_phase1_v0.1.0` | pass | Phase1 trajectory head only |
```

## Smoke Checklist

ms-swift:

- [ ] Build SideWalk manifest.
- [ ] Run 2-step Phase0 or Phase1/2 smoke train.
- [ ] Run text inference.
- [ ] Run head inference if Phase1/2.
- [ ] Confirm sidecar head files are saved.

InternNav:

- [ ] Load System2 bundle.
- [ ] Dummy FPV/BEV -> `S2SidewalkOutput`.
- [ ] `output_trajectory` shape is `[N, 2]`.
- [ ] Optional `output_latent` shape is `[B, n_query, D]`.
- [ ] Optional System1 one-step inference passes.
