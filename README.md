# SideWalk 双仓库管理

本目录记录 SideWalk Navigation 长期工程管理方式。目标是把 ms-swift 训练工程与 InternNav 运行工程解耦，但保持 Git、协议、checkpoint bundle 和实验版本可同步、可复现。

## 核心仓库

| 仓库 | 本地路径 | 职责 |
| --- | --- | --- |
| ms-swift fork | `/home/ubuntu/WorkSpace/project/SR/Code/ms-swift` | System2 训练、数据 manifest、LoRA/head checkpoint、离线评估、bundle 导出 |
| InternNav | `/home/ubuntu/WorkSpace/research/code/Navigation/InternNav` | VLN runtime、SideWalk Agent/Policy、System1 AsyncNextDiT/NavDP、Habitat/real-world 推理 |
| integration repo | 建议新建 | 用 submodule 固定两个仓库 commit，记录 release matrix 和 smoke test |

## 文档

- [docs/dual_repo_git_workflow.md](docs/dual_repo_git_workflow.md)：双仓库 Git 分支、同步、tag、submodule 集成流程。
- [docs/system2_internnav_contract.md](docs/system2_internnav_contract.md)：ms-swift System2 与 InternNav runtime 的稳定接口协议。
- [docs/release_matrix.md](docs/release_matrix.md)：当前/历史可复现实验版本矩阵。

## 辅助脚本

```bash
bash scripts/dual_repo_status.sh
bash scripts/dual_repo_sync.sh status
```

默认路径可通过环境变量覆盖：

```bash
MS_SWIFT_REPO=/path/to/ms-swift \
INTERNNAV_REPO=/path/to/InternNav \
bash scripts/dual_repo_status.sh
```
