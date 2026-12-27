# Paseo agent profiles

English | [简体中文](./paseo-agent-profiles.zh-CN.md)

[Paseo](https://paseo.sh) runs coding agents through a local daemon. An agent profile is a
saved set of provider, model, mode, thinking level, and system prompt. This directory holds
seven profiles that work as one team: a lead agent owns the task, and it starts workers for
the parts that a second agent does better.

- [Paseo settings](#paseo-settings): where the profiles live and what each field does.
- [The team](#the-team): the seven profiles and their models.
- [The workflow](#the-workflow): how the lead picks a route, delegates, and gets the work examined.
- [Apply the profiles](#apply-the-profiles): how to write them into Paseo.

## Paseo settings

Paseo keeps its settings in `~/.paseo/config.json`. The team needs three of them.

| Setting | Needed value | What it does |
| --- | --- | --- |
| `agents.providers` | Working `claude` and `codex` providers | `claude` (Claude Code) runs the Opus profiles. `codex` (Codex CLI) runs the GPT Sol profiles. `paseo provider ls` shows their status. |
| `daemon.mcp.injectIntoAgents` | `true` | Gives each agent the Paseo tools. Without them the lead cannot start a worker. |
| `daemon.agentProfiles` | The seven profiles | The list of profiles. The script in this repo writes it. |

A profile has these fields:

| Field | Meaning |
| --- | --- |
| `id` | An opaque ID. Paseo or the script makes it. |
| `name` | The name in the Paseo app. |
| `notes` | The "when to use" text. A lead agent reads it to choose a worker. |
| `provider`, `model` | The provider and one of its model IDs. `paseo provider models claude` and `paseo provider models codex` list them. |
| `modeId` | The permission mode. The provider sets the allowed values. The profiles here use `auto` for `claude` and `auto-review` for `codex`. In both modes, an automatic reviewer handles the approval requests. |
| `thinkingOptionId` | The thinking level. The model sets the allowed values, for example `high` or `xhigh`. |
| `systemPrompt` | The role and the rules. Paseo applies it only when the agent starts. |

A profile is a template. You start an agent from it in the Paseo app. A lead agent reads all
profiles with the `list_profiles` tool and copies the fields of one profile into
`create_agent`. It can change a field for one worker, for example a higher thinking level.

## The team

| Profile | Model | Mode | Work |
| --- | --- | --- | --- |
| [Coordinator](paseo-agent-profiles/coordinator.md) | Opus | `auto` | The lead. It plans, does small work, delegates, integrates, and verifies. |
| [Development Engineer](paseo-agent-profiles/development-engineer.md) | Opus | `auto` | Builds one block of new or corrected behavior, in frontend or backend code. |
| [Refactorer](paseo-agent-profiles/refactorer.md) | Opus | `auto` | Changes the code and keeps the behavior: refactor, dead code, performance. |
| [Architect](paseo-agent-profiles/architect.md) | GPT Sol | `auto-review` | Writes an independent plan. |
| [UI Reviewer](paseo-agent-profiles/ui-reviewer.md) | GPT Sol | `auto-review` | Reviews the interaction and the copy of a screen. |
| [Code Reviewer](paseo-agent-profiles/code-reviewer.md) | GPT Sol | `auto-review` | Reviews the diff of the local branch. |
| [QA Engineer](paseo-agent-profiles/qa-engineer.md) | GPT Sol | `auto-review` | Writes and runs its own tests for a high-risk change. |

All profiles use `high` thinking. Architect, UI Reviewer, and Code Reviewer only read. Their
prompts set this limit. The `auto-review` mode does not block a file write, so the lead runs
`git status` before and after each of them.

Two models, two jobs:

- **Opus** writes all the code. It is the lead and both builders.
- **GPT Sol** gives the second opinion. It writes the independent plan, reviews the
  interaction, the copy, and the code, and runs the independent tests.

A profile exists only when it differs from the others in model, in mode, or in a method that
does not fit a work order. Frontend and backend work share one profile, because they share a
model and most of their rules.

## The workflow

The [Coordinator prompt](paseo-agent-profiles/coordinator.md) holds the exact rules. This
section gives the design behind them.

### Five principles

1. **Evidence before a change, proof after it.** Each route names both.
2. **An author does not examine its own work.** A different model does.
3. **Delegate only when the work order costs less than the work.**
4. **A worker's report is a claim.** The lead reads the diff and runs the checks itself.
5. **The user approves the plan and every outward step:** push, PR, merge, release, deploy.

### Routes

The lead picks one route from the request. A route decides what must exist before the code
changes and what proves the change after it.

| Route | Request | Evidence before a change | Worker | Proof after the change |
| --- | --- | --- | --- | --- |
| Feature | New behavior | An approved plan, a fixed interface, acceptance criteria | Development Engineer | A test for each criterion passes |
| Bug | Wrong behavior | A test that fails for the expected reason, and the root cause | Development Engineer | That test passes, and every caller is correct |
| Refactor | Same behavior, better structure | The baseline | Refactorer | The baseline matches |
| Dead code | Code with no live path | The baseline and the entry points | Refactorer | The baseline matches, and a keep list exists |
| Performance | Right behavior, too slow | The baseline, the number now, the method, the target | Refactorer | The same method gives the target, and the baseline matches |

The baseline is the test and build commands with their saved output. The keep list holds the
items that look dead but must stay, such as code reached by reflection or a public API.

A request to merge, release, or deploy goes directly to the Ship step. A small request is
not a route: the lead does it, verifies it, and reports.

### Steps

Every route uses the same steps.

```mermaid
flowchart TD
  U["User request"] --> R["Route: the lead picks one"]
  R --> E["Evidence: the lead produces it"]
  E -->|feature| P["Plan: Architect adds a second plan for a large change, the user approves"]
  P --> B
  E --> B["Build: the lead when the work is small, else Development Engineer or Refactorer in a worktree"]
  B --> V["Verify: the lead reads the diff and produces the proof"]
  V -->|proof fails| B
  V --> X["Examine: UI Reviewer, QA Engineer, Code Reviewer"]
  X -->|Must fix| B
  X --> S["Ship, with the user's go-ahead: PR, CI, merge, release, production check"]
  S --> F["Final report"]
```

### Delegation

The lead does small work itself, in frontend or backend code: one module, under about 100
lines. It delegates a block that is self-contained, has a fixed interface, and is larger
than that. It also delegates when two blocks can build at the same time, for example the
frontend and the backend of one feature.

A worker sees only its work order: the goal, the files it owns, the fixed interface and the
acceptance criteria, and the evidence of the route. The lead sends file paths, not file
contents, and never its conversation or its plan.

A worker that writes files gets its own worktree, a separate Git checkout, so two agents
never edit the same files. A profile has no worktree setting. The lead creates the worktree
with `create_workspace` and passes its `workspaceId` to `create_agent`. The base of the
worktree is the lead's local task branch (`refs/heads/<branch>`). The default base is the
remote default branch, which does not have the lead's commits, such as the failing test of a
bug. The worker commits on its worktree branch and does not push. The lead reads the diff
and merges the branch.

### Examination

A change is **high-risk** when it touches money, login, permissions, outbound messages, or
data writes.

| Examiner | When | Result |
| --- | --- | --- |
| Architect | A feature that touches more than one module, a schema, or a public contract | A second plan. The lead compares the two plans before the user approves. |
| UI Reviewer | Each screen change, one time: the draft before the build, or the running UI when there is no draft | Findings on the interaction and the copy. |
| QA Engineer | A high-risk change | PASS or FAIL from tests that it wrote itself. |
| Code Reviewer | Every route, on the local branch before the PR opens. `xhigh` thinking for a high-risk change. | Findings in three levels. |

When the verified change needs more than one examiner, the lead starts them at the same time.

The three levels of the code review:

- **Must fix** stops the PR. The change is wrong or unsafe for an input that occurs in the project.
- **Should fix** does not stop the PR. The lead fixes it, or records the reason in the PR.
- **Nice to have** is the lead's decision.

A second round checks only the Must fix corrections. After two rounds, the lead asks the
user. The review runs before the PR opens, so the lead pushes one time.

## Apply the profiles

Each file in [paseo-agent-profiles](paseo-agent-profiles) is one profile. The front matter
keys are the Paseo profile fields. The text after the front matter is `systemPrompt`.

```markdown
---
name: Code Reviewer
notes: >-
  The "when to use" text. The lead reads it before it delegates.
provider: codex
model: gpt-6.2-sol
modeId: auto-review
thinkingOptionId: high
---

The system prompt.
```

The script [bump-paseo-agent-profiles.sh](bump-paseo-agent-profiles.sh) makes
`daemon.agentProfiles` equal to these files. It needs `jq` and a running Paseo daemon.
To start the daemon, run `paseo daemon start`.

1. Edit a file in `paseo-agent-profiles`.
2. Run the script. It prints the fields that change. It does not write.

   ```bash
   ./bump-paseo-agent-profiles.sh
   ```

3. Write the config. The script makes a backup first, `config.json.bak-<date and time>`.

   ```bash
   ./bump-paseo-agent-profiles.sh --apply
   ```

4. Load the config into the daemon.

   ```bash
   paseo reload
   ```

What the script does:

- It finds a profile by its name. Capital letters, spaces, and hyphens make no difference.
- It keeps the ID of a profile that exists, and makes an ID for a new file.
- It removes a profile that has no file. Give each profile that you want to keep a file.
- It stops when the provider does not list the model, or the model does not have the thinking level.
- It changes only `daemon.agentProfiles`.

After a change of provider or model, start one agent with that profile and send it a short
prompt. This shows that the model answers.
