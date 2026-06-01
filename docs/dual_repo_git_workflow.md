# 双仓库 Git 工作流

## 1. 长期原则

SideWalk Navigation 采用双仓库 + 集成仓的长期管理方式：

```text
ms-swift fork
  -> 训练 System2
  -> 产出 checkpoint bundle

InternNav
  -> 加载 System2 bundle
  -> 接入 Agent/Policy/System1 runtime

sidewalk-nav-integration
  -> submodule 固定两个仓库 commit
  -> 记录 release matrix
  -> 运行跨仓 smoke test
```

不要把 InternNav runtime 代码复制进 ms-swift，也不要把 ms-swift trainer 搬进 InternNav。两个仓库只通过协议、bundle 和测试同步。

## 2. 仓库职责

### ms-swift fork

保留：

- `swift/sidewalk_nav/`
- `examples/sidewalk_nav/`
- `docs/dataset/`
- `docs/`

负责：

- source JSONL / PAVE JSONL 到 ms-swift manifest 的转换。
- Phase0/1/2 训练。
- LoRA adapter、trajectory head、seg head 的保存/加载。
- 文本轨迹、head 轨迹、seg loss 的离线验证。
- 导出 `system2_bundle.json`。

不负责：

- Habitat / simulator runtime。
- InternNav Agent 生命周期。
- System1 执行动作闭环。
- 在线地图服务、LLM teacher、SoM runtime。

### InternNav

负责：

- `SideWalkNavAgent`
- `SideWalkPolicy`
- ms-swift System2 bundle runtime backend。
- System1 AsyncNextDiT/NavDP 接入。
- VLN episode loop / Habitat / real-world 推理。

不负责：

- 训练 Qwen3.5 LoRA。
- 维护 ms-swift 自定义 trainer。
- 复制 `swift/sidewalk_nav/trainer.py`。

## 3. 分支策略

建议分支：

```text
ms-swift
  main
  upstream-sync
  feat/sidewalk-system2

InternNav
  main
  feat/sidewalk-ms-swift-runtime

integration
  main
  exp/sidewalk-e2e-smoke
```

当前已有分支可先继续使用：

```text
ms-swift: feat/sidewalk-navigation
InternNav: feat/SAM-supervisor-and-QA-module
```

在后续稳定后再重命名或新建清晰分支。

## 4. 同步上游 ms-swift

ms-swift fork 有两个 remote：

```text
origin   git@github.com:Suhao07/UrbanNav.git
upstream https://github.com/modelscope/ms-swift.git
```

推荐流程：

```bash
cd repos/ms-swift
git fetch upstream

git checkout upstream-sync
git merge --ff-only upstream/main

git checkout feat/sidewalk-navigation
git rebase upstream-sync
```

如果 rebase 冲突，只解决 SideWalk 相关文件，不要顺手改 ms-swift 主链路。

## 5. 双仓库状态检查

只读检查：

```bash
bash scripts/dual_repo_status.sh
```

输出包括：

- branch
- commit
- remotes
- dirty files
- ahead/behind 信息

## 6. 显式同步命令

默认只检查：

```bash
bash scripts/dual_repo_sync.sh status
```

拉取远端引用：

```bash
bash scripts/dual_repo_sync.sh fetch
```

只允许 fast-forward 更新当前分支：

```bash
bash scripts/dual_repo_sync.sh pull-ff
```

`pull-ff` 要求工作区干净。不要在有未提交训练代码或 runtime 代码时执行。

## 7. Integration Repo 模板

建议新建：

```bash
mkdir -p /home/ubuntu/WorkSpace/project/SR/Code/sidewalk-nav-integration
cd /home/ubuntu/WorkSpace/project/SR/Code/sidewalk-nav-integration
git init
mkdir -p repos bundles scripts docs

git submodule add -b feat/sidewalk-navigation git@github.com:Suhao07/UrbanNav.git repos/ms-swift
git submodule add -b feat/SAM-supervisor-and-QA-module git@github.com:Suhao07/MemNav.git repos/InternNav

git commit -m "Initialize SideWalk integration workspace"
```

更新 submodule 指针：

```bash
cd repos/ms-swift
git fetch origin
git checkout <ms-swift-commit>

cd ../InternNav
git fetch origin
git checkout <internnav-commit>

cd ../..
git add repos/ms-swift repos/InternNav
git commit -m "Pin SideWalk E2E versions"
```

## 8. Tag 规则

建议 tag：

```text
ms-swift:
  sidewalk-system2-train-v0.1.0

InternNav:
  sidewalk-system2-runtime-v0.1.0

integration:
  sidewalk-e2e-v0.1.0
```

只有满足以下条件才能打 tag：

- 两个仓库工作区干净。
- `release_matrix.md` 已记录 commit。
- ms-swift smoke train/infer 通过。
- InternNav dummy FPV/BEV policy smoke test 通过。
- 如果接 System1，则 `traj_latents` shape/dtype/device smoke test 通过。

## 9. 提交流程

单次 PR/commit 只属于一个职责域：

```text
训练代码改动 -> ms-swift
运行代码改动 -> InternNav
协议或版本说明 -> 两边都要更新，且 integration pin 新 commit
```

提交前检查：

```bash
bash scripts/dual_repo_status.sh
python -m py_compile swift/sidewalk_nav/*.py
bash -n repos/ms-swift/examples/sidewalk_nav/*.sh scripts/*.sh
```
