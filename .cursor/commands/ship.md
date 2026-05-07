# /ship — 一句话触发本地交付流水线

> 用法：在 Cursor chat 输入 `/ship <一句话需求>`，例如：  
> `/ship 给 main.py 增加 --dry-run 且单测覆盖`

按下面步骤**顺序**执行。任一步失败：**先停下汇报**，不要为走完流程而造假通过。

---

## 步骤

### 1. 准备

- 仓库根目录：`/home/dingyi/WorkSpace/unitree_sdk_dy`。
- 读 `AGENTS.md` 与本文件同目录上一级规则 `.cursor/rules/00-workflow.mdc`。
- `git status`：
  - 在 `main` 且干净 → 步骤 2。
  - 在 `main` 有未提交改动 → stash 或新开分支（让用户选）。
  - 不在 `main` → 确认远端是否已有同名分支；问用户继续用该分支还是新开。

### 2. 拉新分支

```bash
git fetch origin
git checkout -b <type>/<topic> origin/main
```

命名：`feature/`、`fix/`、`docs/`、`chore/` 等。

### 3. 最小计划

- 用 todo 列 3–5 步，**最小文件集合**；禁止无关重构。
- 若明显要动很多文件，先问用户是否拆 PR。

### 4. 实现

- 按 todo 执行；Python 改动后至少能 import / 跑通相关路径。
- 中间可局部验证，**不得**跳过最终 `verify.sh`。

### 5. 本地验证（强制）

```bash
bash scripts/verify.sh
```

- 过 → 步骤 6。
- 不过 → 读报错、最小修复、再跑；**禁止**绕过 verify。

### 6. 整理

- `git diff --stat`。
- `git add <仅本次相关文件>`，**禁止**盲目 `git add -A`。
- 准备 1–3 行 commit message。

### 7. Commit

```
<type>: <一句话>

<可选：为何改>
```

禁止对已 push 的 commit `--amend`；禁止 `--no-verify`。

### 8. Push

```bash
git push -u origin <branch>
```

失败（权限/网络）→ 停下汇报；**禁止** force push。

### 9. 创建 PR

```bash
gh pr create \
  --base main \
  --head <branch> \
  --title "<type>: <一句话>" \
  --body-file /tmp/pr-body-<branch>.md
```

PR 正文按 `.github/PULL_REQUEST_TEMPLATE.md`：**Summary / Test plan / Risk / Related**。

### 10. Auto-merge（若仓库已启用）

```bash
gh pr merge --auto --squash <pr-number或 URL>
```

若报错未开启 auto-merge → 在汇报里列人工待办。

### 11. 收尾汇报（固定格式）

```text
## 完成情况
### 改动
- ...
### 验证
- bash scripts/verify.sh: PASS / FAIL
### PR
- <URL>
### 还需要人类做
- [ ] ...
```

---

## 中止

- 用户 `/cancel` 等 → 保留分支，由用户善后。
- 永不：跳过 verify、删测试凑绿、顺手改无关代码、push --force、直推 main。
