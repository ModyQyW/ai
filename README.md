# AI

[English](https://www.google.com/search?q=./README.md) | 简体中文

> This doc is translated by [Gemini](https://gemini.google.com/).

> Last updated on 2026-11-30; please keep in mind that information may become outdated.

> If you are a beginner, this repository is likely not suitable for you. It is recommended to start your AI journey with [Cherry Studio](https://docs.cherry-ai.com/), [DeepSeek Chat](https://chat.deepseek.com/), and [Yuanbao](https://yuanbao.tencent.com/).

Personal global rules for AI Coding Agents.

## Background

In my day-to-day work, I use Claude Code, Cursor, and Codex simultaneously (primarily Claude Code), mainly developing TypeScript and React applications. On open-source projects, I mainly use OMP to develop libraries across ecosystems such as TypeScript, React, Vue, and Node. Because their underlying designs and behaviors differ, I tried to unify my experience across different Coding Agents and models—hence this repository.

Your actual situation is very likely different from mine—for example, [egolite](https://lite.ego.app/) that I use currently only supports macOS—so I strongly recommend forking this repository and customizing it to your own needs.

## Models

In terms of both code quality and cost-effectiveness, Opus is the best choice among overseas models, followed by GPT and Gemini. Among domestic models, DeepSeek is the best choice.

> **Never skimp on models!** The highest cost in programming is often rework time, whereas top-tier models waste far, far less time [than lesser ones]!
> In mainland China, the easiest way to use Opus, GPT, and Gemini is to buy a relay/proxy service. A relay must not dilute/fake models or maliciously intercept requests, as that severely impacts usage. Personally recommended: [aicentos](https://www.google.com/search?q=https://aicentos.com/sign-up%3Faff%3DmgM8), [AiGoCode](https://www.google.com/search?q=https://aigocode.com/invite/7XH6NZZZ), and [CCSub](https://www.google.com/search?q=https://www.ccsub.net/register%3Fref%3DTUM8D23V).

## Tools

For overseas tools: [Claude Code](https://claude.com/product/claude-code) > [Codex](https://chatgpt.com/codex/) > [Pi](https://pi.dev/) ≈ [OMP](https://omp.sh/) > [Cursor](https://cursor.com/) >> [OpenCode](https://opencode.ai/)

Claude Code has the best engineering polish, runs smoothly, and makes integrating models from various providers easy.

The latest version of Codex restricts connections to the Responses API only, with lower model support and tighter constraints. If you really want to connect other models, you can use [magpie](https://usemagpie.ai/), [CC Switch](https://ccswitch.io/), or [opencodex](https://github.com/lidge-jun/opencodex).

> 👍 If you are able, please sponsor and support these great open-source projects!

Pi emphasizes free-form assembly, has very strong engineering, and supports a wide range of models. OMP builds a ready-made assembly on top of Pi while preserving Pi's strengths. If you enjoy tinkering, try tinkering with Pi; if you don't want to tinker, you can use OMP directly.

Cursor only offers pay-as-you-go/usage-based billing and its engineering is not as strong as Claude Code and Codex. It now heavily pushes its own Composer and Grok models, and you have to pay first just to bring in third-party providers. It feels somewhat clunky right now.

OpenCode is purely open-source with relatively poor engineering and many rough edges in user experience; its main advantage is being open-source and controllable. Better to avoid it, and don't buy OpenCode's products either—it seems to involve quantization and context pruning 😅

Domestic tools are even more complex, as model providers often offer official tools that you can use directly, such as:

* Kimi provides the [Kimi series](https://www.kimi.com/products/download)
* GLM provides [ZCode](https://zcode.z.ai/)
* Qwen provides the [Qoder series](https://qoder.com.cn/)
* Seed provides the [Trae series](https://www.trae.cn/)
* HY provides the [Buddy series](https://www.codebuddy.cn/)
* Mimo provides [mimo-code](https://mimo.xiaomi.com/zh/mimocode) and [mimo-desktop](https://mimo.xiaomimimo.com/desktop/)

DeepSeek is a special case: I think its official tool, DeepSeek Harness, still lacks polish, so using Pi or OMP is recommended.

## My Personal Evaluation

For evaluating model capability and intelligence, I recommend referring to [Artificial Analysis](https://artificialanalysis.ai/), though actual performance still depends on whether the model itself has degraded/dumbed down, whether the tools match, etc. Below are my personal evaluations based on tool + model combinations, for reference only.

1. 👍 Claude Code + Official Subscription / Relay
* Medium speed
* Recommended to use Opus 5.5 as the main model with Effort Level set to `high` for daily use, and `xhigh` or `max` for complex tasks
* Suited for complex work such as planning, architecture decisions, and coding tasks
* One of the best models


2. 👍 Codex + Official Subscription / Relay
* Medium speed
* Recommended to use GPT 6.2 Sol as the main/workhorse model with Effort Level set to `high` for daily use, and `xhigh` or `max` for complex tasks
* Suited for reviewing plans, architecture, and code implementations; tends to over-engineer and do defensive programming, which can be mitigated with prompts
* One of the best models


3. 👍 Pi / OMP
* Speed mainly depends on the model provider
* Configure model connections as you like, though setting a default primary model and subagent model is still recommended
* Personally, I use DeepSeek v4.1 Flash Max as the primary model and DeepSeek v4.1 Flash High as the subagent model


4. 👎︎ Cursor + Composer 2.5 / Grok 4.7
* Very fast, but already falling behind
* Composer 2.5 is suited for simple tasks like quick Q&A, locating code, tracing call chains, and minor tweaks; Grok 4.7 is suited for complex tasks
* Chinese and English output are generally fine, though occasional Chinese replies to English prompts happen; doesn't affect normal use
* Mindset shift: If you are more accustomed to using an editor / IDE rather than CLI or Desktop apps, Cursor is your best option—you need to treat Cursor as a $20 top-tier model connector + high-quota Composer 2.5 / Grok 4.7 usage tool
* Not as good as VS Code + Claude Code / Codex subscription, or buying a Grok plan directly


5. 👎︎ ZCode + GLM 5.4 / GLM 5.3 Flash
* Medium speed
* Recommended to use GLM 5.4 as the primary model and GLM 5.3 Flash as the subagent model, with Effort Level set to `max`
* GLM 5.4 Max is suited for complex tasks like planning and architecture decisions; occasionally over-engineers and does defensive programming, often overthinking or underthinking (left vs. right brain fighting each other), yet delivers results in the end
* GLM 5.3 Flash Max is more suited for daily use
* One of the best domestic coding models, but its operations/product execution are terrible—better to just use DeepSeek directly



## Global Rules Setup

[AGENTS.md](https://agents.md/) is a universal guide for Coding Agents and can be used for global rule settings.

This repository provides the [AGENTS.md](https://www.google.com/search?q=./AGENTS-md.md) I use myself along with a shell script for syncing it. **Note: you need to install [bun](https://bun.com/) and the latest [Node.js LTS](https://nodejs.org/).**

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-agents-md.sh)"

```

## Global Packages and Skills Setup

This repository provides a shell script for setting up the global package tools and Skills I use myself.

**Note: you need to install [bun](https://bun.com/) and use the latest [Node.js LTS](https://nodejs.org/).**

```shell
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ModyQyW/ai/refs/heads/main/bump-global-packages-and-skills.sh)"

```

**Note: after running the command above, you also need to manually install [ponytail](https://github.com/DietrichGebert/ponytail) and [planning-with-files](https://github.com/OthmanAdi/planning-with-files), otherwise some commands will not work.**

## Common Workflows

### Plan a Feature

```mermaid
flowchart TD
   A[Plan a Feature] --> B(Provide PRD or requirements\nRun /pwf or /planning-with-files or /plan\nAI generates plan files)
   B --> C(Run /grilling\nAI reviews plan decision branches and details\nOptional)
   C --> D(Human reviews generated plan)
   D --> E{Plan approved?}
   E -->|Approved| F(Run /plan-start/, /plan-execute, /plan-goal, or /plan-loop; optionally run /ego-browser\nAI implements plan and self-tests behavior)
   E -->|Not approved| G(Provide feedback, AI revises plan)
   G --> C
   F --> H(Human tests behavior)
   H --> I{Behavior passes test?}
   I -->|Passes| J(Run /ponytail-review with subagents\nAI reviews implementation)
   I -->|Fails| K(Provide feedback, AI fixes and self-tests behavior)
   K --> H
   J --> L(Human reviews implementation)
   L --> M{Implementation approved?}
   M -->|Approved| N(Commit and push)
   M -->|Not approved| O(Provide feedback, AI revises implementation and self-tests behavior)
   O --> H
   N --> P[End]

```

### Fix an Issue

```mermaid
flowchart TD
   A[Fix an Issue] --> B(Provide issue description and reproduction steps\nRun /diagnosing-bugs)
   B --> C(Human reviews fix plan)
   C --> D{Plan approved?}
   D -->|Approved| E(AI implements plan and self-tests behavior\nOptionally run /ego-browser)
   D -->|Not approved| F(Provide feedback, AI revises plan)
   F --> C
   E --> G(Human tests behavior)
   G --> H{Behavior passes test?}
   H -->|Passes| I(Run /ponytail-review with subagents\nAI reviews implementation)
   H -->|Fails| J(Provide feedback, AI fixes and self-tests behavior)
   J --> G
   I --> K(Human reviews implementation)
   K --> L{Implementation approved?}
   L -->|Approved| M(Commit and push)
   L -->|Not approved| N(Provide feedback, AI revises implementation and self-tests behavior)
   N --> G
   M --> O[End]

```

### Optimize Codebase Architecture

```mermaid
flowchart TD
   A[Optimize Codebase Architecture] --> B(Run /improve-codebase-architecture\nAI generates plan files)
   B --> C(Human reviews generated plan)
   C --> D{Plan approved?}
   D -->|Approved| F(AI implements plan and self-tests behavior\nOptionally run /ego-browser)
   D -->|Not approved| E(Provide feedback, AI revises plan)
   E --> C
   F --> G(Human tests behavior)
   G --> H{Behavior passes test?}
   H -->|Passes| I(Run /ponytail-review with subagents\nAI reviews implementation)
   H -->|Fails| J(Provide feedback, AI fixes and self-tests behavior)
   J --> G
   I --> K(Human reviews implementation)
   K --> L{Implementation approved?}
   L -->|Approved| M(Commit and push)
   L -->|Not approved| N(Provide feedback, AI revises implementation and self-tests behavior)
   N --> G
   M --> O[End]

```

### Handle Merges

```text
Merge main into feat-xxx. Resolve the conflicts properly. Commit & push.

```

```text
Squash merge feat-xxx into main.

```

## FAQ

### I am using multiple GitHub accounts—is there a way to switch automatically?

Please refer to [Ability to set a default GH CLI user in a repository](https://github.com/cli/cli/discussions/12237).

### I don't want to use ponytail-review for code review—are there other options?

* Both Claude Code and Codex provide built-in Code Review
* [mattpocock/skills](https://github.com/mattpocock/skills) provides a Code Review Skill
* [tw93/Waza](https://github.com/tw93/Waza) provides a Check Skill

### I don't like pieced-together workflows—are there other all-in-one options?

If you want to use a complete set of workflows rather than the current pieced-together workflow, check out the following:

* [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
* [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
* [Innei/artideck](https://github.com/Innei/artideck)
* [mattpocock/skills](https://github.com/mattpocock/skills)
* [obra/superpowers](https://github.com/obra/superpowers)
* [tw93/Waza](https://github.com/tw93/Waza)

## Acknowledgments

* [AGENTS.md](https://agents.md/)
* [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills)
* [cursor/plugins pstack](https://github.com/cursor/plugins/tree/main/pstack)
* [Innei/artideck](https://github.com/Innei/artideck)
* [mattpocock/skills](https://github.com/mattpocock/skills)
* [obra/superpowers](https://github.com/obra/superpowers)
* [tw93/Waza](https://github.com/tw93/Waza)