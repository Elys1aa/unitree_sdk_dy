# §7 完成验收（Definition of Done）

> 对齐 onboarding 指南 **§7**。下面 **全部** 打勾才算「流水线配通」。  
> **仓库内**可由 `bash scripts/dod_check.sh` 自动验一部分；**带 GitHub / 本机账号**的项须在你电脑上核对。

**仓库**: `Elys1aa/unitree_sdk_dy`

---

## A. 本机 / 账号（须在你电脑执行）

| # | 验收项 | 怎么验证 | 结果（owner 勾选） |
|---|--------|----------|-------------------|
| A1 | `ssh -T git@github.com` 出现 `Hi Elys1aa!`（以实际用户名为准） | `ssh -T git@github.com`；退出码 1 属正常 | [ ] |
| A2 | `gh auth status` 已登录 `github.com` | `gh auth status` | [ ] |
| A3 | `git remote -v` 的 `origin` 为 `git@github.com:Elys1aa/unitree_sdk_dy.git` | `git remote -v` | [ ] |

---

## B. 仓库与 CI

| # | 验收项 | 怎么验证 | 结果 |
|---|--------|----------|------|
| B1 | `bash scripts/verify.sh` 本地通过 | `bash scripts/verify.sh` | [ ] |
| B2 | `.github/workflows/*.yml` 调用 `verify.sh`（与本地一致） | 打开 `ci.yml` 或 `bash scripts/dod_check.sh` | [ ] |
| B3 | `AGENTS.md` 含 **P0 / P1 / P2 / P3** | `grep -E 'P0|P1|P2|P3' AGENTS.md` | [ ] |
| B4 | `.cursor/rules/00-workflow.mdc` 与 `.cursor/commands/ship.md` 已就位 | `test -f .cursor/rules/00-workflow.mdc && test -f .cursor/commands/ship.md` | [ ] |

**一键（B 类）**：

```bash
cd ~/WorkSpace/unitree_sdk_dy
git checkout main
git pull origin main
bash scripts/dod_check.sh
```

---

## C. GitHub PR 与分支保护

| # | 验收项 | 怎么验证 | 结果 |
|---|--------|----------|------|
| C1 | **bootstrap PR** 已合并进 `main` | `main` 上有 `.github/workflows/`、`AGENTS.md`、`.cursor/` | [ ] |
| C2 | **demo PR** 已合并 | `main` 上有 `arith.py`、`tests/test_ratio.py` 等 | [ ] |
| C3 | `main` protection：`contexts` 含 **`build`** 且非空；`enforce_admins: True` | 见下方命令 | [ ] |

```bash
gh api repos/Elys1aa/unitree_sdk_dy/branches/main/protection | python3 -c "
import json,sys
d=json.load(sys.stdin)
rsc=d.get('required_status_checks') or {}
ctx=rsc.get('contexts') or []
print('contexts:', ctx)
print('enforce_admins:', (d.get('enforce_admins') or {}).get('enabled'))
assert 'build' in ctx, 'build must be in required contexts'
assert len(ctx) > 0, 'contexts must not be empty'
assert (d.get('enforce_admins') or {}).get('enabled') is True, 'enforce_admins should be true'
print('OK')
"
```

---

## D. Codex（若启用；否则勾 N/A）

| # | 验收项 | 怎么验证 | 结果 |
|---|--------|----------|------|
| D1 | demo PR 上有 `chatgpt-codex-connector[bot]` 的 reaction 或 review | 查看已合并 **#2** | [ ] 已见 / [ ] N/A |

---

## E. 留档

| # | 验收项 | 怎么验证 | 结果 |
|---|--------|----------|------|
| E1 | `doc/pipeline_test_report*.md` 存在 | `ls doc/pipeline_test_report*.md` | [ ] |

---

## 验收结论（owner 填写）

- **验收日期**: ____年__月__日  
- **结论**: [ ] 全部通过，流水线已配通 / [ ] 未通过（缺项：__________）
