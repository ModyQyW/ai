# AI

English | [简体中文](./README.zh-CN.md)

> Last updated on 2026-12-27. Some of this information can be out of date.

> This repository is not for beginners. If you are new to AI, start with [Cherry Studio](https://docs.cherry-ai.com/), [DeepSeek Chat](https://chat.deepseek.com/) or [Yuanbao](https://yuanbao.tencent.com/).

This repository contains my global rules and skills for AI coding agents.

## Background

At work, I use Claude Code, Cursor and Codex at the same time. Claude Code is my primary tool. I mainly develop TypeScript and React applications.

For open-source projects, I mainly use OMP. I develop libraries for TypeScript, React, Vue, Node and related ecosystems.

These tools have different designs and give different results. I made this repository to get the same experience with all agents and models.

Your situation is probably different from mine. For example, I use [egolite](https://lite.ego.app/), which supports only macOS at this time. Fork this repository and change it for your own needs.

## Models

I compare models by code quality and by value for money:

- **Models from outside China:** Opus is the best choice. GPT and Gemini are next.
- **Models from China:** DeepSeek is the best choice.

> **Do not use a weaker model to save money.** Rework is frequently the largest cost in programming. Weaker models cause much more rework than the best models.
>
> In mainland China, the easiest way to use Opus, GPT and Gemini is to buy a relay service. Do not use a relay that replaces models with weaker ones or intercepts requests for malicious purposes. I recommend [aicentos](https://aicentos.com/sign-up?aff=mgM8), [AiGoCode](https://aigocode.com/invite/7XH6NZZZ) and [CCSub](https://www.ccsub.net/register?ref=TUM8D23V).

## Tools

### Tools from Outside China

This is my order of preference: [Claude Code](https://claude.com/product/claude-code) > [Codex](https://chatgpt.com/codex/) > [Pi](https://pi.dev/) ≈ [OMP](https://omp.sh/) > [Cursor](https://cursor.com/) >> [OpenCode](https://opencode.ai/)

- **Claude Code** has the best engineering. It operates smoothly, and you can easily connect models from different providers.
- **Codex** connects only to the Responses API in its latest version. It supports fewer models and has more limits. To connect other models, use [magpie](https://usemagpie.ai/), [CC Switch](https://ccswitch.io/) or [opencodex](https://github.com/lidge-jun/opencodex).
- **Pi** lets you assemble your own setup. It has very good engineering and supports many models. Use Pi if you like to customize your tools.
- **OMP** is a ready-made setup that uses Pi and keeps its advantages. Use OMP if you do not want to customize your tools.
- **Cursor** has only usage-based billing. Its engineering is not as good as that of Claude Code and Codex. It promotes its own Composer and Grok models, and you must pay before you can connect other providers.
- **OpenCode** is fully open source, and you can control it. This is its only advantage. Its engineering is poor, and the user experience has many defects. I do not recommend OpenCode or its paid products. I suspect that they use quantization and remove context 😅

> 👍 If you can, sponsor these open-source projects.

### Tools from China

Most model providers in China have an official tool. Use the official tool for each model:

- Kimi: [Kimi series](https://www.kimi.com/products/download)
- GLM: [ZCode](https://zcode.z.ai/)
- Qwen: [Qoder series](https://qoder.com.cn/)
- Seed: [Trae series](https://www.trae.cn/)
- HY: [Buddy series](https://www.codebuddy.cn/)
- Mimo: [mimo-code](https://mimo.xiaomi.com/zh/mimocode) and [mimo-desktop](https://mimo.xiaomimimo.com/desktop/)

DeepSeek is an exception. Its official tool, DeepSeek Harness, is not sufficiently mature. Use Pi or OMP with DeepSeek.

## My Personal Evaluation

To compare the capability of models, refer to [Artificial Analysis](https://artificialanalysis.ai/). The actual results also change with the tool and with the current quality of the model.

This list gives my opinion of each tool and model combination. Use it only as a reference.

1. 👍 Claude Code + official subscription or relay
   - The speed is medium.
   - Use Opus 5.5 as the main model. Set the effort level to `high` for daily work, and to `xhigh` or `max` for complex work.
   - Use it for complex work, such as plans, architecture decisions and code.
   - It is one of the best models.
2. 👍 Codex + official subscription or relay
   - The speed is medium.
   - Use GPT 6.2 Sol as the main model. Set the effort level to `high` for daily work, and to `xhigh` or `max` for complex work.
   - Use it to review plans, architecture and code.
   - It frequently writes code that is too complex or too defensive. Prompts can decrease this behavior.
   - It is one of the best models.
3. 👍 Pi / OMP
   - The speed mainly depends on the model provider.
   - You can connect the models that you prefer. Set a default main model and a default subagent model.
   - I use DeepSeek v4.1 Flash Max as the main model and DeepSeek v4.1 Flash High as the subagent model.
4. 👎︎ Cursor + Composer 2.5 / Grok 4.7
   - The speed is very high, but the quality is now behind other models.
   - Use Composer 2.5 for simple work, such as short questions, code search, call chains and small changes. Use Grok 4.7 for complex work.
   - Its Chinese and English are satisfactory. Sometimes it answers an English prompt in Chinese, but this does not prevent normal use.
   - If you prefer an editor or IDE to a CLI or desktop app, Cursor is the best option. For $20, it gives you access to the best models and a large quota for Composer 2.5 and Grok 4.7.
   - VS Code with a Claude Code or Codex subscription is a better choice. A Grok subscription is also a better choice.
5. 👎︎ ZCode + GLM 5.4 / GLM 5.3 Flash
   - The speed is medium.
   - Use GLM 5.4 as the main model and GLM 5.3 Flash as the subagent model. Set the effort level to `max`.
   - Use GLM 5.4 Max for complex work, such as plans and architecture decisions. Sometimes its code is too complex or too defensive.
   - GLM 5.4 Max frequently thinks too much or too little, and it can contradict itself. But it completes the work.
   - GLM 5.3 Flash Max is better for daily work.
   - GLM is one of the best coding models from China, but the company operates the service very badly. DeepSeek is a better choice.

## Global Rules Setup

[AGENTS.md](https://agents.md/) is a standard format for instructions to coding agents. You can also use it for global rules.

This repository contains my [AGENTS.md](./AGENTS-md.md) and a shell script that installs it.

Before you run the script, install [bun](https://bun.com/) and the latest [Node.js LTS](https://nodejs.org/).

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-agents-md.sh)"
```

## Global Packages and Skills Setup

This repository contains a shell script that installs the global packages and skills that I use.

> ⚠️ **This script removes all global skills** (`skills rm -g --all`), and then installs only the skills in its list. To keep your other skills, add them to the script in your fork before you run it.

Before you run the script, install [bun](https://bun.com/) and the latest [Node.js LTS](https://nodejs.org/).

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-packages-and-skills.sh)"
```

## My Skills

I wrote the skills in the [skills](./skills) folder. They obey the [Agent Skills specification](https://agentskills.io/specification). The setup script above installs all of them.

| Skill | What it does |
| --- | --- |
| [refine](./skills/refine/SKILL.md) | Improves a project when you have no specific goal. The agent decides what is most important in the code, design and user experience. It gives you a numbered plan first. It changes code only when you tell it to. |
| [open-pr](./skills/open-pr/SKILL.md) | Opens GitHub PRs from the current branch and links them to the Linear issue of the branch. The target is the default branch, the newest test branch, or both. It asks for your settings one time and keeps them in git config. |
| [repo-docs](./skills/repo-docs/SKILL.md) | Creates, checks or improves README.md, CONTRIBUTING.md, AGENTS.md, and the banner and logo SVGs. It keeps the two languages of a document the same. Its check script finds broken links, incorrect commands and incorrect badges. If you ask only for a check, it changes nothing. |
| [agent-docs-prune](./skills/agent-docs-prune/SKILL.md) | Makes agent instructions shorter: AGENTS.md, skills and rule files. It finds text that repeats the code, rules that a tool can enforce, and skills that need a rewrite. It can also measure if the remaining text helps. It changes nothing before you approve. |
| [dead-code-purge](./skills/dead-code-purge/SKILL.md) | Finds code, dependencies, flags, config, assets and strings that no entry point uses. The target is a decrease of 15% or more in the code. After each deletion, it makes sure that the behavior is the same. It deletes nothing before you approve. |
| [perf-100x](./skills/perf-100x/SKILL.md) | Finds the performance limits of a system from its code and runtime data. Then it gives you a plan for a 100x improvement with the same resources and functions. If 100x is not possible, it tells you. It writes no code before you approve. |

To install only these skills, use the first command. To install one skill, use the second command with the name of the skill.

```shell
bunx skills@latest add -y -g ModyQyW/ai -s '*' -a '*'
bunx skills@latest add -y -g ModyQyW/ai -s open-pr -a '*'
```

Requirements:

- **open-pr** needs `git`, `bash` and [GitHub CLI](https://cli.github.com/). Log in to GitHub CLI with the account that you configure. If [linear-cli](https://github.com/schpet/linear-cli) is installed, the skill uses it to read the Linear issue.
- **repo-docs** needs `git` and Node.js or Bun for its check script. If [baoyu-image-gen](https://github.com/JimLiu/baoyu-skills) is installed, the skill can use it to make drafts of the banner and logo.

Related skills from [mattpocock/skills](https://github.com/mattpocock/skills), which are not part of this repository:

- To correct one slow regression, use diagnosing-bugs, not perf-100x.
- To improve the architecture, use improve-codebase-architecture, not refine.
- To review a diff, branch or PR, use code-review, not refine.

Sources:

- dead-code-purge: [post by @chenchengpro](https://x.com/chenchengpro/status/2129906800980041948)
- perf-100x: [post by @poteto](https://x.com/poteto/status/2126754224843473374)
- agent-docs-prune: [post by @poteto](https://x.com/poteto/status/2128595523787431957)

## Paseo Agent Profiles

I also have seven [Paseo](https://paseo.sh) agent profiles that work as one team. Refer to [paseo-agent-profiles.md](./paseo-agent-profiles.md).

## Workflow

All tasks use the same workflow. Only the first step is different:

| Task | First step |
| --- | --- |
| Feature that you can complete in one session | Give the requirements or a PRD to the agent in plan mode |
| Bug | Run `/diagnosing-bugs` with the symptom and the steps to reproduce it |
| Architecture improvement | Run `/improve-codebase-architecture` |

```mermaid
flowchart TD
   A[Do the first step from the table] --> B(AI writes a plan and stops)
   B --> C(Optional: run /grilling to examine the plan)
   C --> D{Is the plan approved?}
   D -->|No| E(Give feedback. AI changes the plan)
   E --> C
   D -->|Yes| F(AI implements the plan and does tests. For UI, it uses /ego-browser)
   F --> G(Human tests the behavior)
   G --> H{Is the behavior correct?}
   H -->|No| I(Give feedback. AI corrects the code and tests it again)
   I --> G
   H -->|Yes| J(Run /code-review. AI corrects the findings that you select)
   J --> K(Human reviews the implementation)
   K --> L{Is the implementation approved?}
   L -->|No| I
   L -->|Yes| M(Commit. Then push or run /open-pr)
   M --> N[End]
```

- `/code-review` needs a start point, such as `/code-review main`. It compares the changes after that point with the coding standards and the specification. It gives only a report. Tell the AI which findings to correct.
- `/open-pr` pushes the branch and opens the PRs. If the repository does not use PRs, commit and push.

For other work, use the skill for your goal:

- To remove unused code, run `/dead-code-purge`.
- To make the project faster, run `/perf-100x`.
- To update the documentation, run `/repo-docs`.
- To make the agent instructions shorter, run `/agent-docs-prune`.
- If you have no specific goal, run `/refine`. The agent decides what to improve.

### Handle Merges

```text
Merge main into feat-xxx. Resolve the conflicts properly. Commit & push.
```

```text
Squash merge feat-xxx into main.
```

## FAQ

### Can I change between GitHub accounts automatically?

Yes. Refer to [Ability to set a default GH CLI user in a repository](https://github.com/cli/cli/discussions/12237).

### What can I use as an alternative to code-review?

- Claude Code and Codex have a built-in code review.
- [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) has the ponytail-review skill.
- [tw93/Waza](https://github.com/tw93/Waza) has the check skill.

### What can I use as an alternative to this workflow?

This workflow uses skills from different sources. If you prefer one complete workflow, refer to these projects:

- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
- [Innei/artideck](https://github.com/Innei/artideck)
- [mattpocock/skills](https://github.com/mattpocock/skills)
- [obra/superpowers](https://github.com/obra/superpowers)
- [tw93/Waza](https://github.com/tw93/Waza)

## Acknowledgments

- [AGENTS.md](https://agents.md/)
- [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
- [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
- [Innei/artideck](https://github.com/Innei/artideck)
- [mattpocock/skills](https://github.com/mattpocock/skills)
- [obra/superpowers](https://github.com/obra/superpowers)
- [tw93/Waza](https://github.com/tw93/Waza)