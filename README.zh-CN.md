# AI

[English](./README.md) | 简体中文

> 最后更新于 2026-12-15，请留意信息是否过期。

> 如果你是一个新手，本仓库大概率不适合你。推荐先从 [Cherry Studio](https://docs.cherry-ai.com/)、[DeepSeek Chat](https://chat.deepseek.com/) 和 [元宝](https://yuanbao.tencent.com/) 开始你的 AI 之旅。

自用的 AI Coding Agent 全局规则和 Skills。

## 背景

在日常工作中，我同时使用 Claude Code、Cursor、Codex（Claude Code 为主），主要开发 TypeScript 和 React 应用。在开源项目上，我主要使用 OMP，开发 TypeScript、React、Vue、Node 等相关生态的库。它们的底层设计各异，表现也各不相同，我试图统一我在不同 Coding Agent、不同模型上的体验，因此有了该仓库。

你的实际情况很有可能和我不同，比如我使用的 [egolite](https://lite.ego.app/) 目前只支持 macOS，所以我非常建议你分叉该仓库并自行定制。

## 模型

根据代码质量和性价比这两方面来看，海外模型中 Opus 是最佳选择，其次是 GPT 和 Gemini。国内模型中 DeepSeek 是最佳选择。

> **绝对不要在模型上省钱！编程最贵的成本往往是返工时间，而非顶尖模型浪费的时间比顶尖模型多得多得多！**
>
> 国内用上 Opus、GPT、Gemini 最简单的方案就是买中转站。中转站不能掺水，或者恶意拦截，否则极其影响使用。个人推荐 [aicentos](https://aicentos.com/sign-up?aff=mgM8)、[AiGoCode](https://aigocode.com/invite/7XH6NZZZ) 和 [CCSub](https://www.ccsub.net/register?ref=TUM8D23V)。

## 工具

海外工具方面，[Claude Code](https://claude.com/product/claude-code) > [Codex](https://chatgpt.com/codex/) > [Pi](https://pi.dev/) ≈ [OMP](https://omp.sh/) > [Cursor](https://cursor.com/) >> [OpenCode](https://opencode.ai/)

Claude Code 的工程化做得最好，使用流畅，各家模型接入也容易。

Codex 最新版限制了只能接入 Responses API，但模型支持度较低，限制较大。实在想接入可以用 [magpie](https://usemagpie.ai/)、 [CC Switch](https://ccswitch.io/) 或 [opencodex](https://github.com/lidge-jun/opencodex) 接入。

> 👍 如果有条件，请赞助支持这些优秀的开源项目！

Pi 更强调自由组装，工程化非常优秀，适配模型广。OMP 在 Pi 基础上做好了组装，保留了 Pi 的优点。能接受折腾的话可以试试折腾 Pi，不想折腾的话可以直接用 OMP。

Cursor 只有按量计费，工程化做得不如 Claude Code 和 Codex。现在强推自家的 Composer 和 Grok 模型，要接入第三方还要先付费。在当下显得有些笨拙。

OpenCode 纯开源，工程化比较差，很多体验细节打磨不足，只胜在开源可控。建议别用，也别买 OpenCode 家的产品，疑似存在量化和上下文裁剪😅

国内工具方面更为复杂，模型提供方往往提供了官方工具，直接使用即可，比如

- Kimi 提供了 [Kimi 系列](https://www.kimi.com/products/download)
- GLM 提供了 [ZCode](https://zcode.z.ai/)
- Qwen 提供了 [Qoder 系列](https://qoder.com.cn/)
- Seed 提供了 [Trae 系列](https://www.trae.cn/)
- HY 提供了 [Buddy 系列](https://www.codebuddy.cn/)
- Mimo 提供了 [mimo-code](https://mimo.xiaomi.com/zh/mimocode) 和 [mimo-desktop](https://mimo.xiaomimimo.com/desktop/)

比较特别的是 DeepSeek，我认为官方工具 DeepSeek Harness 打磨度仍然不足，建议使用 Pi 或 OMP。

## 我的个人评价

模型能力和智能程度评估，建议参考 [Artificial Analysis](https://artificialanalysis.ai/)，但具体表现仍然取决于模型本身有无降智、工具是否匹配等。以下基于工具 + 模型给出我个人评价，仅供参考。

1. 👍 Claude Code + 官方订阅 / 中转
   - 速度中等
   - 推荐将 Opus 5.5 作为主力，Effort Level 设置为 high，可日常使用，复杂工作可以设置为 xhigh 或 max
   - 适合做制定计划、架构确定和编码任务等复杂工作
   - 最佳模型之一
2. 👍 Codex + 官方订阅 / 中转
   - 速度中等
   - 推荐将 GPT 6.2 Sol 作为主力，Effort Level 设置为 high，复杂工作可以设置为 xhigh 或 max
   - 适合 review 计划、架构、代码实现等，经常过度设计和防御性编程，可以用提示词削弱这类行为
   - 最佳模型之一
3. 👍 Pi / OMP
   - 速度主要取决于模型供应商
   - 模型接入随自己心意，但仍然推荐设置默认的主模型和子代理模型
   - 我个人使用 DeepSeek v4.1 Flash Max 作为主模型，使用 DeepSeek v4.1 Flash High 子代理模型
4. 👎︎ Cursor + Composer 2.5 / Grok 4.7
   - 速度很快，但已经落后
   - Composer 2.5 适合做快速问答、确认代码位置、确认代码链路、小修小改等简单工作，Grok 4.7 适合做复杂任务
   - 中英文表达正常，但偶尔会出现英文提问中文回答的情况，不影响正常使用
   - 转变心态：如果你更习惯使用编辑器 / IDE 而不是其它 CLI / Desktop APP，Cursor 是你的最优选择，你需要将 Cursor 视为 $20 的顶级模型接入器 + 超大额度 Composer 2.5 / Grok 4.7 使用工具
   - 不如直接 VS Code + Claude Code / Codex 订阅，又或者直接买 Grok 套餐
5. 👎︎ ZCode + GLM 5.4 / GLM 5.3 Flash
   - 速度中等
   - 推荐将 GLM 5.4 作为主模型，GLM 5.3 Flash 作为子代理模型，Effort Level 设置为 max
   - GLM 5.4 Max 适合做制定计划和架构确定等复杂任务，偶尔过度设计和防御性编程，经常思考过度或不足、左右脑互搏，但最后能交付成果
   - GLM 5.3 Flash Max 更适合日常使用
   - 国内最佳编程模型之一，但运营特别特别差，不如直接用 DeepSeek

## 全局规则设置

[AGENTS.md](https://agents.md/) 是通用的 Coding Agents 指南，可用于全局规则设置。

本仓库提供了我自己使用的 [AGENTS.md](./AGENTS-md.md) 以及同步所用的 shell 脚本。**注意，你需要安装 [bun](https://bun.com/) 和最新版本的 [Node.js LTS](https://nodejs.org/)。**

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-agents-md.sh)"
```

## 全局包和 Skills 设置

本仓库提供了我自己使用的全局包工具和 Skills 所用的 shell 脚本。

**注意，你需要安装 [bun](https://bun.com/)，并使用最新版本的 [Node.js LTS](https://nodejs.org/)。**

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-packages-and-skills.sh)"
```

> ⚠️ 该脚本会先删除**所有**全局安装的 skill（`skills rm -g --all`），包括脚本里没有列出的，然后再安装脚本列出的 skill。运行之前，请先把你另外安装的 skill 加进你分叉的脚本里。

## 自用 Skills

[skills](./skills) 目录存放我自己编写的 skills，均遵循 [Agent Skills 规范](https://agentskills.io/specification)，上面的设置脚本会全部安装。

| Skill | 作用 |
| --- | --- |
| [quality-review](./skills/quality-review/SKILL.md) | 审计整个仓库（或你指定的目录）的当前代码：bug、安全和数据丢失风险、负载问题、缺失的测试、慢路径，以及不该存在的代码。不改动源码，最后给出按优先级排序并编号的报告。 |
| [open-pr](./skills/open-pr/SKILL.md) | 从当前分支提 GitHub PR，并关联分支上的 Linear issue：提到默认分支，也可以同时提到最新的测试分支。第一次使用时询问标题前缀、GitHub 账号、测试分支模式和标签，之后记在 git config 里复用。 |
| [repo-docs](./skills/repo-docs/SKILL.md) | 为各种形态的仓库创建或检查 README.md、CONTRIBUTING.md、AGENTS.md，以及 banner 和 logo SVG。保持双语文档同步。自带的检查脚本会报告失效链接、已不存在的命令和从别的仓库复制来的徽章。 |
| [agent-docs-prune](./skills/agent-docs-prune/SKILL.md) | 审计面向 agent 的文字——AGENTS.md、skills、规则文件——删掉重复代码的内容，把 lint、类型、测试或 hook 能约束的规则移进对应检查。之后可以用消融实验衡量剩下的文字是否有用。经你批准前只读。 |
| [dead-code-purge](./skills/dead-code-purge/SKILL.md) | 删除所有无法从真实入口到达的内容（代码、依赖、开关、资源、文案），并在每次删除后证明行为没有变化。 |
| [perf-100x](./skills/perf-100x/SKILL.md) | 测量系统离硬件极限还有多远，在不增加资源的前提下提出 10–100 倍的提升方案。你批准之前不改动源码。 |
| [invariant-hunt](./skills/invariant-hunt/SKILL.md) | 找出代码依赖却没写明的规则，逐条尝试打破，并证明风险最高的那些。你批准之前不改动源码。 |

单独安装：全部安装，或用 `-s <name>` 只装一个。

```shell
bunx skills@latest add -y -g ModyQyW/ai -s '*' -a '*'
bunx skills@latest add -y -g ModyQyW/ai -s open-pr -a '*'
```

说明：

- open-pr 需要 `git`、`bash`，以及已登录你所配置账号的 [GitHub CLI](https://cli.github.com/)。已安装 [linear-cli](https://github.com/schpet/linear-cli) 时，会用它读取 Linear issue。
- invariant-hunt 和 perf-100x 在修复单个当前 bug 或性能回退时指向 diagnosing-bugs，quality-review 在审查 diff、分支或 PR 时指向 code-review。两者都来自 [mattpocock/skills](https://github.com/mattpocock/skills)，不属于本仓库。
- repo-docs 在已安装 [baoyu-image-gen](https://github.com/JimLiu/baoyu-skills) 时，用它起草 banner 和 logo 的视觉草图。它的检查脚本需要 `git` 以及 Node.js 或 Bun。
- dead-code-purge 基于 [@chenchengpro 的这条帖子](https://x.com/chenchengpro/status/2129906800980041948)；invariant-hunt 和 perf-100x 基于 [@poteto 的这条帖子](https://x.com/poteto/status/2126754224843473374)；agent-docs-prune 基于 [@poteto 的另一条帖子](https://x.com/poteto/status/2128595523787431957)。
- quality-review 是 [ponytail](https://github.com/DietrichGebert/ponytail) 审计和审查 skill 的轻量版，合并成一个针对整个仓库的审计。

## Paseo Agent Profiles

我还维护了七个 [Paseo](https://paseo.sh) agent profile，它们组成一个团队。详见 [paseo-agent-profiles.zh-CN.md](./paseo-agent-profiles.zh-CN.md)。

## 工作流

所有任务都走同一个循环，只有第一步随任务不同：

| 任务 | 起点 |
| --- | --- |
| 一个会话能做完的功能 | 提供需求或 PRD，使用 Agent 自带的计划模式 |
| 修复问题 | 提供问题现象和复现步骤，运行 `/diagnosing-bugs` |
| 优化架构 | 运行 `/improve-codebase-architecture` |

```mermaid
flowchart TD
   A[按上表选择起点] --> B(AI 写出计划后停下)
   B --> C(可选：运行 /grilling 拷问计划)
   C --> D{计划通过审查？}
   D -->|不通过| E(提出要求，AI 修改计划)
   E --> C
   D -->|通过| F(AI 实施计划并自行测试，UI 改动使用 /ego-browser)
   F --> G(人工测试功能表现)
   G --> H{功能表现通过测试？}
   H -->|不通过| I(提出要求，AI 修改并重新测试)
   I --> G
   H -->|通过| J(运行 /code-review，再让 AI 修复你选中的问题)
   J --> K(人工审查实现)
   K --> L{实现通过审查？}
   L -->|不通过| I
   L -->|通过| M(提交，然后推送或运行 /open-pr)
   M --> N[结束]
```

- `/code-review` 需要一个起点，比如 `/code-review main`。它对照仓库写明的编码规范和需求文档，检查从该起点以来的改动，只出报告。告诉 AI 要修哪些问题。
- `/open-pr` 会推送分支并创建 PR。仓库不走 PR 时，直接提交并推送即可。

循环之外，仓库需要对应的审计时，我会运行 `/quality-review`、`/dead-code-purge`、`/perf-100x` 和 `/invariant-hunt`；文档落后时运行 `/repo-docs`；agent 指令膨胀时运行 `/agent-docs-prune`。

### 处理合并

```text
Merge main into feat-xxx. Resolve the conflicts properly. Commit & push.
```

```text
Squash merge feat-xxx into main.
```

## FAQ

### 我正在使用多个 GitHub 账号，有自动切换的方案吗？

请参考 [Ability to set a default GH CLI user in a repository](https://github.com/cli/cli/discussions/12237)。

### 我不想使用 code-review，有其它选择吗？

- Claude Code 和 Codex 都提供了自带的 Code Review
- [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) 提供了 ponytail-review Skill
- [tw93/Waza](https://github.com/tw93/Waza) 提供了 Check Skill

### 我不喜欢拼凑的工作流，有其它整套的选择吗？

如果你希望使用一整套的工作流，而不是当前拼凑的工作流，推荐看看以下内容：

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