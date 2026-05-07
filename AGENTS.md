# AGENTS.md — 本仓库给 Cursor / Codex / 其他 coding agent 的规则

> 仓库: `Elys1aa/unitree_sdk_dy`（Unitree SDK 相关 Python 工作区）。**任何 agent 改本仓库时必须遵守下文。**

---

## 1. 仓库目标（Definition of Done）

把「提需求 → 改代码 → 本地验证 → push 分支 → 开 PR → CI 跑 verify → 合并进 `main`」做成稳定、可重复的流水线。任务**完成**指：

1. 本地 `bash scripts/verify.sh` 通过。
2. 改动经 **feature / fix / chore 分支 + PR** 进 `main`，**不直推 `main`**。
3. PR 上 GitHub Actions 全绿。
4. 网页端配置（auto-merge、branch protection、Codex 等）agent 无法代劳时，必须在回复里列出**人工待办清单**。

---

## 2. 唯一验证命令（Single Source of Truth）

```bash
bash scripts/verify.sh
```

当前脚本会：

1. `uv sync` — 安装/锁定依赖（与 `uv.lock` 一致）。
2. `uv run pytest -q` — 运行测试。

**禁止**为赶进度改 `verify.sh` 跳过上述任一步，或把失败改成「假绿」。

不在 verify 内（除非明确扩展脚本）：

- 真机 / 机器人上跑集成或硬件回归（由人类在 PR Risk 里决策）。
- 未写入 `verify.sh` 的额外格式化 / lint（若要加，单独 PR 改脚本与 CI）。

---

## 3. 强制规则

### 3.1 Git / 分支

- **禁止** `git push` 直接更新远端 `main`。
- **禁止** `git push --force` 到 `main` 或他人正在用的远端分支。
- 单次 PR 只做一件事；禁止无关大重构混进同一 PR。

### 3.2 验证

- 任意代码改动后，**至少**本地跑一次 `bash scripts/verify.sh` 再 push。
- **禁止**注释测试、删断言、改 `exit` 让 verify / CI 假绿。

### 3.3 文件与体积

- 勿提交：`.venv/`、`__pycache__/`、`*.pyc`、`.pytest_cache/`、`.env`、密钥、大体积二进制（见 `.gitignore`）。
- 单文件 > 50 MB 须与 owner 确认是否用 Git LFS。

### 3.4 密钥与隐私

- **禁止**将 token、密码、私钥、内网未脱敏地址写入仓库或 PR 描述。

### 3.5 流水线首迁

- 第一发搭 `verify.sh` / `AGENTS.md` / `.cursor` / `.github` 时，**不要**顺手做大范围重构或目录搬迁。

---

## 4. PR 规则

### 4.1 标题

```
<type>: <一句话>
```

`type`: `feat` / `fix` / `chore` / `docs` / `refactor` / `ci` / `test`。

### 4.2 PR 描述须包含

1. **Summary**：改什么、为何改（1–3 条 bullet）。
2. **Test plan**：至少含 `bash scripts/verify.sh`；若有其它验证请列出。
3. **Risk / 影响面**：影响模块、是否要硬件/现场回归。
4. **Related**：issue / 相关 PR（无则写 N/A）。

---

## 5. 技术栈速查

| 项 | 值 |
|----|----|
| 语言 | Python ≥ 3.12 |
| 包管理 | [uv](https://github.com/astral-sh/uv)（`pyproject.toml` + `uv.lock`） |
| 测试 | pytest |
| 入口脚本 | `main.py`（占位） |
| 远程 | `origin` → `git@github.com:Elys1aa/unitree_sdk_dy.git`（SSH，可走 443） |

---

## 6. 角色分工

| 角色 | 谁 | 做什么 |
|------|----|--------|
| 编排 / 改代码 / verify / Git / PR | **Cursor 本地 Agent** | 实现需求、跑 verify、开 PR、（若已开启）auto-merge |
| 第二视角 review | **Codex GitHub App**（若已启用） | PR 上评论；不代替人类点网页开关 |
| Owner | **人类** | 提需求、网页配置、硬件回归决策 |

---

## 7. Codex review 分级（P0 / P1 / P2 / P3）

### 7.1 级别

| 级别 | 含义 | Codex |
|------|------|--------|
| **P0** | 安全 / 数据丢失 / 机器人或人身风险 / 仓库不可恢复 | 须明确 BLOCK，合并前修复 |
| **P1** | 功能明显回归、依赖或 API 破坏性变更、CI 必红类问题 | 标出并建议修复 |
| **P2** | 可读性、重复代码 | 可选，不阻塞 |
| **P3** | typo、注释笔误、纯风格 | **不要 flag** |

### 7.2 本仓库 P0 示例（命中应 BLOCK）

1. **Secret 入库**：API key、token、密码、私钥、含凭据的 `.env`。
2. **`git push --force` 到 `main`** 或删改他人可见历史的操作出现在改动意图中。
3. **命令 / 路径注入**：对用户或网络输入未校验即 `subprocess` / `os.system` / `eval`。
4. **故意削弱 verify**：删测试、改 `verify.sh` 跳过 `uv sync` / `pytest`。
5. **未授权的大文件 / 闭源二进制**强行塞进 git。

### 7.3 本仓库 P1 示例

1. **`pyproject.toml` 主依赖**大版本升级且无迁移说明、无测试覆盖。
2. **对外的 CLI / 配置格式**不兼容变更未在 PR Risk 写明。
3. **删除或显著弱化**已有测试且无等价替代。

### 7.4 P2 / P3 — 不必 flag

- 纯文档排版、无关紧要的注释 typo（除非误导安全或 API）。
- 与行为无关的格式偏好。

### 7.5 Review 输出格式（建议）

```text
## P0 (Blocking)
- <文件:行> 一句话

## P1 (Recommend fix)
- <文件:行> 一句话

## 通过 / 风险
- 是否需要硬件回归: 是 / 否 / 不确定
```

### 7.6 需要 Codex 动手修时

在 PR 里可写：`@codex fix the CI failures`、`@codex add unit test for ...`。普通评审请写 **`@codex review`**，避免误触高额度 cloud task。
