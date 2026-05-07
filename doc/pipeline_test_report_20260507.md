# Pipeline 端到端测试报告 — 2026-05-07

> 仓库: `Elys1aa/unitree_sdk_dy`  
> 对应指南: Cursor Agent 流水线 onboarding — **阶段 14**（demo PR + 留档）  
> Q7=A: 最小真实改动 PR，用于验证 **PR → CI (`build`) →（可选）Codex → squash merge**

---

## 1. 本次 demo PR 改动摘要

| 文件 | 说明 |
|------|------|
| `arith.py` | 新增 `ratio()`：显式使用浮点除法 `/`，并对分母为 0 抛出 `ValueError` |
| `tests/test_ratio.py` | 单测覆盖 `3/2→1.5`、整除结果、`denominator==0` |

**分支名**: `fix/pipeline-demo-ratio-helper`  
**本地验证**: `bash scripts/verify.sh` — **PASS**（`uv sync` + `pytest`，共 4 个测试通过）。

**设计意图**: 用「易误写成 `//` 的除法场景」做**可测的最小真实逻辑**，满足阶段 14「合入真实修复、CI 可重复跑」的要求（非仅改 Markdown 空改动）。

---

## 2. 人类在本机需完成的 Git / PR 步骤

> Agent 运行环境若无法 `ssh`/`git push` 到 GitHub，以下命令在**你的电脑**、仓库根目录执行。

```bash
cd /home/dingyi/WorkSpace/unitree_sdk_dy
git checkout fix/pipeline-demo-ratio-helper
git push -u origin fix/pipeline-demo-ratio-helper
```

创建 PR（二选一）：

```bash
gh pr create --base main --head fix/pipeline-demo-ratio-helper \
  --title "fix: add ratio() helper for float-safe division" \
  --body "$(cat <<'EOF'
## Summary

- 新增 `arith.ratio()`，用显式 `/` 表达「需要浮点比例」的语义，避免误用 `//`。
- 对 `denominator == 0` 抛出 `ValueError`。
- 新增 `tests/test_ratio.py` 覆盖典型与边界情况。

## Test plan

- [x] 本地 `bash scripts/verify.sh` 通过（4 tests passed）

## Risk / 影响面

- 纯新增模块与测试；不改变现有 `main.py` 行为。

## Related

- 阶段 14 demo PR（流水线验证）
EOF
)"
```

若已开启 **Allow auto-merge** 且 **main** 上已配置 **required check `build`**：

```bash
gh pr merge <PR号或 URL> --auto --squash
```

否则在 PR 页手动 **Squash and merge**，并确认 **CI `build` 已绿**再合。

---

## 3. 前置条件自检（若 CI / Codex 异常）

| 检查项 | 期望 |
|--------|------|
| `main` 上已有 `.github/workflows/ci.yml` 且 job 名为 `build` | 否则 branch protection 搜不到 `build` |
| `main` 含 `scripts/verify.sh` 且可执行 | CI 最后一步与其一致 |
| GitHub **Actions** 对该仓库允许运行 | Settings → Actions |
| Codex（若 Q6=A）已对 `Elys1aa/unitree_sdk_dy` 授权 | ChatGPT Codex 设置中仓库在列表内 |

**若远程 `main` 仍极旧**（例如仅有 Initial commit）：请先合并 **bootstrap PR**（`chore/agent-pipeline-bootstrap`），再合本 demo PR，否则 CI 与保护规则不完整。

---

## 4. 阶段 14 验收（指南 §7 Definition of Done 摘录）

合入并跑通后，由 owner 勾选：

- [ ] `bash scripts/verify.sh` 本地通过（本报告 §1 已完成于 agent 侧）
- [ ] GitHub Actions **build** 在 demo PR 上为绿色
- [ ] PR 已 **squash merge** 进 `main`
- [ ] （若启用 Codex）PR 上可见 `chatgpt-codex-connector[bot]` 的 reaction 或 review
- [ ] 合入后 `main` 上存在 `arith.py` 与 `tests/test_ratio.py`

---

## 5. 备注

- 本报告在 **阶段 14** 编写；**PR 的打开/合并/Codex 反应时间**以 GitHub 与 ChatGPT 侧为准，请在合并后把 **PR 链接**与 **Codex 是否反应**补记到团队 wiki 或 issue。
- Agent 环境若 DNS 受限导致 `git push` 失败，不影响你在本机重复执行 §2。

---

**报告结束**
