# Paseo agent profiles

[English](./paseo-agent-profiles.md) | 简体中文

[Paseo](https://paseo.sh) 通过本地守护进程（daemon）运行编码 agent。Agent profile
是一组保存下来的设置：provider、模型、模式、思考级别和系统提示词。这个目录里有七个
profile，它们组成一个团队：主 agent 负责整个任务，把另一个 agent 做得更好的部分交给
worker。

- [Paseo 设置](#paseo-设置)：profile 存在哪里，每个字段的作用。
- [团队](#团队)：七个 profile 和它们的模型。
- [工作流](#工作流)：主 agent 怎样选路线、委派、安排检查。
- [应用 profile](#应用-profile)：怎样把它们写入 Paseo。

## Paseo 设置

Paseo 的设置保存在 `~/.paseo/config.json`。这个团队需要其中三项。

| 设置 | 需要的值 | 作用 |
| --- | --- | --- |
| `agents.providers` | 可用的 `claude` 和 `codex` provider | `claude`（Claude Code）运行 Opus profile，`codex`（Codex CLI）运行 GPT Sol profile。`paseo provider ls` 显示它们的状态。 |
| `daemon.mcp.injectIntoAgents` | `true` | 给每个 agent 注入 Paseo 工具。没有这些工具，主 agent 无法启动 worker。 |
| `daemon.agentProfiles` | 七个 profile | Profile 列表。本仓库的脚本负责写入。 |

一个 profile 有这些字段：

| 字段 | 含义 |
| --- | --- |
| `id` | 不透明的 ID，由 Paseo 或脚本生成。 |
| `name` | 在 Paseo 应用里显示的名称。 |
| `notes` | “何时使用”文字。主 agent 读它来挑选 worker。 |
| `provider`、`model` | Provider 和它的一个模型 ID。`paseo provider models claude` 和 `paseo provider models codex` 列出所有模型。 |
| `modeId` | 权限模式。可用的值由 provider 决定。这里的 profile 在 `claude` 上用 `auto`，在 `codex` 上用 `auto-review`。这两种模式都由自动审查处理批准请求。 |
| `thinkingOptionId` | 思考级别。可用的值由模型决定，例如 `high`、`xhigh`。 |
| `systemPrompt` | 角色和规则。Paseo 只在 agent 启动时应用它。 |

Profile 是一个模板。你可以在 Paseo 应用里用它启动 agent。主 agent 用 `list_profiles`
工具读取所有 profile，再把选中 profile 的字段复制到 `create_agent`。它可以为某个
worker 改一个字段，例如调高思考级别。

## 团队

| Profile | 模型 | 模式 | 工作 |
| --- | --- | --- | --- |
| [Coordinator](paseo-agent-profiles/coordinator.md) | Opus | `auto` | 主 agent。写方案、做小改动、委派、集成、验证。 |
| [Development Engineer](paseo-agent-profiles/development-engineer.md) | Opus | `auto` | 实现一个工作块：新行为或修正后的行为，前端或后端代码。 |
| [Refactorer](paseo-agent-profiles/refactorer.md) | Opus | `auto` | 改代码但不改行为：重构、删除死代码、性能优化。 |
| [Architect](paseo-agent-profiles/architect.md) | GPT Sol | `auto-review` | 写一份独立方案。 |
| [UI Reviewer](paseo-agent-profiles/ui-reviewer.md) | GPT Sol | `auto-review` | 评审界面的交互和文案。 |
| [Code Reviewer](paseo-agent-profiles/code-reviewer.md) | GPT Sol | `auto-review` | 评审本地分支的 diff。 |
| [QA Engineer](paseo-agent-profiles/qa-engineer.md) | GPT Sol | `auto-review` | 为高风险改动自己写测试并运行。 |

所有 profile 都使用 `high` 思考级别。Architect、UI Reviewer 和 Code Reviewer 只读，这个限制
来自它们的提示词。`auto-review` 模式不会阻止写文件，所以主 agent 在它们运行前后各执行一次
`git status`。

两个模型，两种工作：

- **Opus** 写所有代码。它是主 agent 和两个实现者。
- **GPT Sol** 给出第二意见。它写独立方案，评审交互、文案和代码，并运行独立测试。

只有当一个 profile 在模型、模式或方法上与其他 profile 不同，而且这套方法放不进工作单时，
它才有必要存在。前端和后端工作共用一个 profile，因为它们的模型相同，规则也大部分相同。

## 工作流

准确的规则写在 [Coordinator 的提示词](paseo-agent-profiles/coordinator.md)里。本节说明
规则背后的设计。

### 五条原则

1. **改动前有证据，改动后有证明。** 每条路线都规定了这两样东西。
2. **作者不检查自己的工作。** 由另一个模型来检查。
3. **只有写工作单比自己做更省时，才委派。**
4. **Worker 的报告只是一个说法。** 主 agent 自己读 diff、自己跑检查。
5. **方案和每一个对外步骤都由用户批准：** 推送、开 PR、合并、发布、部署。

### 路线

主 agent 根据请求选一条路线。路线决定改代码之前必须有什么，以及改完之后用什么来证明。

| 路线 | 请求 | 改动前的证据 | Worker | 改动后的证明 |
| --- | --- | --- | --- | --- |
| 功能 | 新行为 | 已批准的方案、固定的接口、验收标准 | Development Engineer | 每条标准都有测试通过 |
| 缺陷 | 行为错误 | 一个因预期原因而失败的测试，以及根因 | Development Engineer | 这个测试通过，每个调用方都正确 |
| 重构 | 行为不变，结构更好 | 基线 | Refactorer | 基线一致 |
| 死代码 | 没有可达路径的代码 | 基线和入口点 | Refactorer | 基线一致，并有保留清单 |
| 性能 | 行为正确但太慢 | 基线、当前数值、测量方法、目标 | Refactorer | 同一方法测到目标值，基线一致 |

基线是测试和构建命令，加上保存下来的输出。保留清单记录看起来是死代码但必须保留的内容，
例如通过反射调用的代码或公开 API。

合并、发布或部署的请求直接进入“交付”步骤。小请求不算路线：主 agent 直接做完、验证并
报告。

### 步骤

所有路线使用同一组步骤。

```mermaid
flowchart TD
  U["用户请求"] --> R["路线：主 agent 选一条"]
  R --> E["证据：由主 agent 产出"]
  E -->|功能| P["方案：大改动由 Architect 另写一份，用户批准"]
  P --> B
  E --> B["实现：小改动由主 agent 做，其余由 Development Engineer 或 Refactorer 在 worktree 里做"]
  B --> V["验证：主 agent 读 diff 并产出证明"]
  V -->|证明不成立| B
  V --> X["检查：UI Reviewer、QA Engineer、Code Reviewer"]
  X -->|Must fix| B
  X --> S["交付，需要用户同意：PR、CI、合并、发布、检查生产环境"]
  S --> F["最终报告"]
```

### 委派

小改动由主 agent 自己做，前端和后端代码都一样：一个模块、约 100 行以内。自包含、接口固定并且更大的工作块才
委派。两个工作块可以同时进行时也委派，例如同一个功能的前端和后端。

Worker 只能看到工作单：目标、它负责的文件、固定的接口和验收标准，以及路线要求的证据。
主 agent 只发文件路径，不发文件内容，也不发对话或自己的方案。

会写文件的 worker 各有一个 worktree，也就是独立的 Git 检出目录，所以两个 agent 不会改到
同一批文件。Profile 没有 worktree 设置。主 agent 用 `create_workspace` 创建 worktree，
再把它的 `workspaceId` 传给 `create_agent`。Worktree 的基准是主 agent 的本地任务分支
（`refs/heads/<branch>`）。默认基准是远端的默认分支，那里没有主 agent 的提交，例如缺陷
路线里那个失败的测试。Worker 在自己的 worktree 分支上提交，不推送。主 agent 读 diff，
然后合并这个分支。

### 检查

**高风险**改动是指涉及金额、登录、权限、对外消息或数据写入的改动。

| 检查者 | 时机 | 结果 |
| --- | --- | --- |
| Architect | 涉及多个模块、schema 或公开契约的功能 | 第二份方案。用户批准前，主 agent 对比两份方案。 |
| UI Reviewer | 每次界面改动一次：实现前评审草稿，没有草稿时评审运行中的界面 | 交互和文案方面的发现。 |
| QA Engineer | 高风险改动 | 用它自己写的测试给出 PASS 或 FAIL。 |
| Code Reviewer | 每条路线，在开 PR 之前评审本地分支。高风险改动使用 `xhigh` 思考级别。 | 分三个级别的发现。 |

验证后的改动需要多个检查者时，主 agent 同时启动它们。

代码评审的三个级别：

- **Must fix** 阻止开 PR。改动对项目里会出现的输入是错误或不安全的。
- **Should fix** 不阻止开 PR。主 agent 修掉它，或者在 PR 里写明不修的原因。
- **Nice to have** 由主 agent 决定。

第二轮只检查 Must fix 的修正。两轮之后，主 agent 询问用户。评审在开 PR 之前进行，所以
主 agent 只推送一次。

## 应用 profile

[paseo-agent-profiles](paseo-agent-profiles) 里每个文件是一个 profile。Front matter 的
键就是 Paseo profile 的字段，front matter 之后的正文是 `systemPrompt`。

```markdown
---
name: Code Reviewer
notes: >-
  “何时使用”文字。主 agent 在委派前读它。
provider: codex
model: gpt-6.2-sol
modeId: auto-review
thinkingOptionId: high
---

系统提示词。
```

脚本 [bump-paseo-agent-profiles.sh](bump-paseo-agent-profiles.sh) 让
`daemon.agentProfiles` 与这些文件保持一致。它需要 `jq` 和正在运行的 Paseo daemon。
运行 `paseo daemon start` 可以启动 daemon。

1. 编辑 `paseo-agent-profiles` 里的文件。
2. 运行脚本。它只打印会变化的字段，不写入。

   ```bash
   ./bump-paseo-agent-profiles.sh
   ```

3. 写入配置。脚本会先备份为 `config.json.bak-<日期和时间>`。

   ```bash
   ./bump-paseo-agent-profiles.sh --apply
   ```

4. 让 daemon 加载配置。

   ```bash
   paseo reload
   ```

脚本的行为：

- 按名称匹配 profile，不区分大小写、空格和连字符。
- 保留已有 profile 的 ID，为新文件生成 ID。
- 删除没有对应文件的 profile。想保留的 profile 都要有一个文件。
- Provider 没有列出该模型，或者模型不支持该思考级别时，脚本停止。
- 只修改 `daemon.agentProfiles`。

更换 provider 或模型之后，用这个 profile 启动一个 agent 并发一条简短的提示词，确认模型
能正常回答。
