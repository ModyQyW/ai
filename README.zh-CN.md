# AI

[English](./README.md) | 简体中文

> 最后更新于 2026-12-27，部分信息可能已经过期。

> 本仓库不适合新手。如果你刚接触 AI，请先使用 [Cherry Studio](https://docs.cherry-ai.com/)、[DeepSeek Chat](https://chat.deepseek.com/) 或 [元宝](https://yuanbao.tencent.com/)。

本仓库存放我自用的 AI Coding Agent 全局规则和 skills。

## 背景

工作中，我同时使用 Claude Code、Cursor 和 Codex，以 Claude Code 为主。我主要开发 TypeScript 和 React 应用。

在开源项目上，我主要使用 OMP。我开发 TypeScript、React、Vue、Node 等相关生态的库。

这些工具的设计不同，表现也不同。我建立本仓库，是为了在不同的 agent 和模型上获得一致的体验。

你的情况很可能和我不同。比如，我使用的 [egolite](https://lite.ego.app/) 目前只支持 macOS。请分叉本仓库，并按自己的需要修改。

## 模型

我从代码质量和性价比两方面比较模型：

- **海外模型：** Opus 是最佳选择，其次是 GPT 和 Gemini。
- **国内模型：** DeepSeek 是最佳选择。

> **不要为了省钱使用较弱的模型。** 编程中最大的成本往往是返工。较弱的模型造成的返工比顶尖模型多得多。
>
> 在国内使用 Opus、GPT 和 Gemini，最简单的方法是购买中转服务。不要使用掺入较弱模型或恶意拦截请求的中转。我推荐 [aicentos](https://aicentos.com/sign-up?aff=mgM8)、[AiGoCode](https://aigocode.com/invite/7XH6NZZZ) 和 [CCSub](https://www.ccsub.net/register?ref=TUM8D23V)。

## 工具

### 海外工具

我的推荐顺序：[Claude Code](https://claude.com/product/claude-code) > [Codex](https://chatgpt.com/codex/) > [Pi](https://pi.dev/) ≈ [OMP](https://omp.sh/) > [Cursor](https://cursor.com/) >> [OpenCode](https://opencode.ai/)

- **Claude Code** 的工程化最好。它使用流畅，也容易接入各家模型。
- **Codex** 最新版只能接入 Responses API。它支持的模型较少，限制较多。如果要接入其它模型，请使用 [magpie](https://usemagpie.ai/)、[CC Switch](https://ccswitch.io/) 或 [opencodex](https://github.com/lidge-jun/opencodex)。
- **Pi** 让你自由组装。它的工程化非常好，支持的模型很多。如果你喜欢定制工具，请使用 Pi。
- **OMP** 是基于 Pi 的现成组装，保留了 Pi 的优点。如果你不想定制工具，请使用 OMP。
- **Cursor** 只有按量计费。它的工程化不如 Claude Code 和 Codex。它主推自家的 Composer 和 Grok 模型，你必须先付费才能接入第三方。
- **OpenCode** 完全开源，并且可控。这是它唯一的优点。它的工程化较差，用户体验有很多缺陷。我不推荐 OpenCode，也不推荐它的付费产品。我怀疑它们使用了量化和上下文裁剪 😅

> 👍 如果有条件，请赞助这些开源项目。

### 国内工具

国内的模型提供方大多有官方工具。请使用各模型的官方工具：

- Kimi：[Kimi 系列](https://www.kimi.com/products/download)
- GLM：[ZCode](https://zcode.z.ai/)
- Qwen：[Qoder 系列](https://qoder.com.cn/)
- Seed：[Trae 系列](https://www.trae.cn/)
- HY：[Buddy 系列](https://www.codebuddy.cn/)
- Mimo：[mimo-code](https://mimo.xiaomi.com/zh/mimocode) 和 [mimo-desktop](https://mimo.xiaomimimo.com/desktop/)

DeepSeek 是例外。它的官方工具 DeepSeek Harness 还不够成熟。请用 Pi 或 OMP 搭配 DeepSeek。

## 我的个人评价

比较模型能力时，请参考 [Artificial Analysis](https://artificialanalysis.ai/)。实际表现还取决于工具，以及模型当前有没有降智。

下面是我对各个工具和模型组合的个人评价，仅供参考。

1. 👍 Claude Code + 官方订阅或中转
   - 速度中等。
   - 使用 Opus 5.5 作为主模型。日常工作将 Effort Level 设置为 `high`，复杂工作设置为 `xhigh` 或 `max`。
   - 用它做复杂工作，比如制定计划、确定架构和编码。
   - 它是最佳模型之一。
2. 👍 Codex + 官方订阅或中转
   - 速度中等。
   - 使用 GPT 6.2 Sol 作为主模型。日常工作将 Effort Level 设置为 `high`，复杂工作设置为 `xhigh` 或 `max`。
   - 用它审查计划、架构和代码。
   - 它经常过度设计和防御性编程。提示词可以减少这类行为。
   - 它是最佳模型之一。
3. 👍 Pi / OMP
   - 速度主要取决于模型供应商。
   - 你可以接入自己喜欢的模型。请设置默认的主模型和子代理模型。
   - 我使用 DeepSeek v4.1 Flash Max 作为主模型，使用 DeepSeek v4.1 Flash High 作为子代理模型。
4. 👎︎ Cursor + Composer 2.5 / Grok 4.7
   - 速度很快，但质量已经落后。
   - 用 Composer 2.5 做简单工作，比如快速问答、查找代码、确认调用链路和小修改。用 Grok 4.7 做复杂工作。
   - 中英文表达正常。它偶尔用中文回答英文提问，但不影响正常使用。
   - 如果你更喜欢编辑器或 IDE，而不是 CLI 或桌面应用，Cursor 是最佳选择。你花 $20 就能使用顶级模型，并获得大量 Composer 2.5 和 Grok 4.7 额度。
   - VS Code 搭配 Claude Code 或 Codex 订阅是更好的选择。直接购买 Grok 套餐也是更好的选择。
5. 👎︎ ZCode + GLM 5.4 / GLM 5.3 Flash
   - 速度中等。
   - 使用 GLM 5.4 作为主模型，使用 GLM 5.3 Flash 作为子代理模型。将 Effort Level 设置为 `max`。
   - 用 GLM 5.4 Max 做复杂工作，比如制定计划和确定架构。它偶尔过度设计和防御性编程。
   - GLM 5.4 Max 经常思考过多或不足，也会自相矛盾。但它最后能完成工作。
   - GLM 5.3 Flash Max 更适合日常工作。
   - GLM 是国内最佳编程模型之一，但运营非常差。DeepSeek 是更好的选择。

## 全局规则设置

[AGENTS.md](https://agents.md/) 是一种给 Coding Agent 提供指令的通用格式，也可以用于全局规则。

本仓库提供我自用的 [AGENTS.md](./AGENTS-md.md)，以及安装它的 shell 脚本。

运行脚本之前，请安装 [bun](https://bun.com/) 和最新的 [Node.js LTS](https://nodejs.org/)。

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-agents-md.sh)"
```

## 全局包和 Skills 设置

本仓库提供一个 shell 脚本，用来安装我自用的全局包和 skills。

> ⚠️ **该脚本会删除所有全局 skill**（`skills rm -g --all`），然后只安装列表中的 skill。如果要保留其它 skill，请在运行之前把它们加进你分叉的脚本。

运行脚本之前，请安装 [bun](https://bun.com/) 和最新的 [Node.js LTS](https://nodejs.org/)。

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-packages-and-skills.sh)"
```

## 自用 Skills

[skills](./skills) 目录存放我编写的 skills。它们遵循 [Agent Skills 规范](https://agentskills.io/specification)。上面的设置脚本会安装全部 skills。

| Skill | 作用 |
| --- | --- |
| [refine](./skills/refine/SKILL.md) | 在你没有明确目标时改进项目。由 agent 判断代码、设计和用户体验中最重要的问题。它先给出编号的计划。你要求之后，它才改动代码。 |
| [open-pr](./skills/open-pr/SKILL.md) | 从当前分支创建 GitHub PR，并关联该分支的 Linear issue。目标是默认分支、最新的测试分支，或两者。它只询问一次设置，并保存在 git config 中。 |
| [repo-docs](./skills/repo-docs/SKILL.md) | 创建、检查或改进 README.md、CONTRIBUTING.md、AGENTS.md，以及 banner 和 logo SVG。它让双语文档保持一致。它的检查脚本会找出失效链接、错误命令和错误徽章。如果你只要求检查，它不做改动。 |
| [agent-docs-prune](./skills/agent-docs-prune/SKILL.md) | 精简 agent 指令：AGENTS.md、skills 和规则文件。它找出重复代码的文字、工具可以约束的规则，以及需要重写的 skill。它还可以衡量剩下的文字是否有用。你批准之前，它不做改动。 |
| [dead-code-purge](./skills/dead-code-purge/SKILL.md) | 找出没有任何入口使用的代码、依赖、开关、配置、资源和文案。目标是减少 15% 或更多的代码。每次删除之后，它都确认行为没有变化。你批准之前，它不做删除。 |
| [perf-100x](./skills/perf-100x/SKILL.md) | 根据代码和运行时数据找出系统的性能极限。然后在资源和功能不变的前提下，给出提升 100 倍的计划。如果达不到 100 倍，它会告诉你。你批准之前，它不写代码。 |

如果只安装这些 skills，请使用第一条命令。如果只安装一个 skill，请使用第二条命令，并填写该 skill 的名称。

```shell
bunx skills@latest add -y -g ModyQyW/ai -s '*' -a '*'
bunx skills@latest add -y -g ModyQyW/ai -s open-pr -a '*'
```

使用要求：

- **open-pr** 需要 `git`、`bash` 和 [GitHub CLI](https://cli.github.com/)。请用你配置的账号登录 GitHub CLI。如果已安装 [linear-cli](https://github.com/schpet/linear-cli)，该 skill 会用它读取 Linear issue。
- **repo-docs** 的检查脚本需要 `git`，以及 Node.js 或 Bun。如果已安装 [baoyu-image-gen](https://github.com/JimLiu/baoyu-skills)，该 skill 可以用它制作 banner 和 logo 的草图。

以下相关 skills 来自 [mattpocock/skills](https://github.com/mattpocock/skills)，不属于本仓库：

- 修复单个性能回退时，使用 diagnosing-bugs，不使用 perf-100x。
- 优化架构时，使用 improve-codebase-architecture，不使用 refine。
- 审查 diff、分支或 PR 时，使用 code-review，不使用 refine。

来源：

- dead-code-purge：[@chenchengpro 的帖子](https://x.com/chenchengpro/status/2129906800980041948)
- perf-100x：[@poteto 的帖子](https://x.com/poteto/status/2126754224843473374)
- agent-docs-prune：[@poteto 的帖子](https://x.com/poteto/status/2128595523787431957)

## Paseo Agent Profiles

我还有七个 [Paseo](https://paseo.sh) agent profile，它们组成一个团队。请参考 [paseo-agent-profiles.zh-CN.md](./paseo-agent-profiles.zh-CN.md)。

## 工作流

所有任务使用同一个工作流，只有第一步不同：

| 任务 | 第一步 |
| --- | --- |
| 一个会话能完成的功能 | 在计划模式中，把需求或 PRD 交给 agent |
| 修复问题 | 运行 `/diagnosing-bugs`，并提供问题现象和复现步骤 |
| 优化架构 | 运行 `/improve-codebase-architecture` |

```mermaid
flowchart TD
   A[执行上表中的第一步] --> B(AI 写出计划，然后停下)
   B --> C(可选：运行 /grilling 检验计划)
   C --> D{计划通过？}
   D -->|不通过| E(提出反馈，AI 修改计划)
   E --> C
   D -->|通过| F(AI 实施计划并测试，UI 使用 /ego-browser)
   F --> G(人工测试行为)
   G --> H{行为正确？}
   H -->|不正确| I(提出反馈，AI 修改代码并重新测试)
   I --> G
   H -->|正确| J(运行 /code-review，AI 修复你选中的问题)
   J --> K(人工审查实现)
   K --> L{实现通过？}
   L -->|不通过| I
   L -->|通过| M(提交，然后推送或运行 /open-pr)
   M --> N[结束]
```

- `/code-review` 需要一个起点，比如 `/code-review main`。它对照编码规范和需求文档，检查该起点之后的改动。它只出报告。请告诉 AI 要修复哪些问题。
- `/open-pr` 推送分支并创建 PR。如果仓库不使用 PR，请直接提交并推送。

其它工作请按目标选择 skill：

- 清理无用代码时，运行 `/dead-code-purge`。
- 提升项目性能时，运行 `/perf-100x`。
- 更新文档时，运行 `/repo-docs`。
- 精简 agent 指令时，运行 `/agent-docs-prune`。
- 没有明确目标时，运行 `/refine`。由 agent 决定改进什么。

### 处理合并

```text
Merge main into feat-xxx. Resolve the conflicts properly. Commit & push.
```

```text
Squash merge feat-xxx into main.
```

## FAQ

### 可以自动切换 GitHub 账号吗？

可以。请参考 [Ability to set a default GH CLI user in a repository](https://github.com/cli/cli/discussions/12237)。

### 除了 code-review，还能用什么？

- Claude Code 和 Codex 都有内置的代码审查。
- [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) 提供 ponytail-review skill。
- [tw93/Waza](https://github.com/tw93/Waza) 提供 check skill。

### 除了这个工作流，还能用什么？

这个工作流使用不同来源的 skills。如果你更喜欢一套完整的工作流，请参考以下项目：

- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
- [Innei/artideck](https://github.com/Innei/artideck)
- [mattpocock/skills](https://github.com/mattpocock/skills)
- [obra/superpowers](https://github.com/obra/superpowers)
- [tw93/Waza](https://github.com/tw93/Waza)

## 致谢

- [AGENTS.md](https://agents.md/)
- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
- [Innei/artideck](https://github.com/Innei/artideck)
- [mattpocock/skills](https://github.com/mattpocock/skills)
- [obra/superpowers](https://github.com/obra/superpowers)
- [tw93/Waza](https://github.com/tw93/Waza)