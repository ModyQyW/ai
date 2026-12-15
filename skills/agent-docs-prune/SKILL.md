---
name: agent-docs-prune
description: Audit a repo's agent-facing text (AGENTS.md, skills, rule files and the docs they point to), delete what restates code, move what a lint, type, test or hook can enforce into that check, and optionally measure by ablation whether the rest helps. Read-only until the user approves items. Use to prune, slim or justify agent instructions, 精简 AGENTS.md, 精简 skills, or /agent-docs-prune. To write or fact-check AGENTS.md, use repo-docs.
metadata:
  source: "https://x.com/poteto/status/2128595523787431957"
---

# agent-docs-prune

Decide which agent-facing text should exist at all. **Text must earn its
context:** a claim stays only when no check can enforce it and an agent would
get it wrong without it.

Scope: AGENTS.md at every level, skills, editor rule files (`.cursor/rules`,
`.github/copilot-instructions.md`, …) and the architecture or spec docs those
files send agents to. README and CONTRIBUTING are for people and stay out.
CLAUDE.md is inventoried and reported, never edited.

**Read-only until the user approves.** Steps 1–2 end in a report. Applying
items (Step 3) and running the eval (Step 4) each need their own yes.

## Step 1 — Inventory and classify

One row per file: path, bytes, and when it loads — **always** (root
instructions, unfiltered rule files, every skill `description`) or **on
demand** (skill bodies, references, nested AGENTS.md, linked docs).
Always-loaded bytes are paid every turn; prune them first.

Classify every claim (sentence, bullet or table row):

| Class | Test | Action |
| --- | --- | --- |
| Wrong | Contradicts code, config or history | Fix or delete |
| Restates | One step away in the manifest, types, config or tree | Delete |
| Enforceable | A lint rule, compiler flag, type, test, hook or permission rule can reject the violation | Move into that check, then delete the prose |
| Guard | Safety, authorization, secrets, destructive or production actions | Keep; also enforce where a hook, permission rule or branch protection can |
| Judgment | None of the above | Keep only if concise; Step 4 tests it |

## Step 2 — Propose, then stop

Report the inventory, then numbered items: claim (`file:line`), class, action,
bytes saved. For an Enforceable item name the check, cheapest first:

1. A rule or flag in a tool the repo already runs (linter, formatter,
   `tsconfig`).
2. A type or API shape that makes the mistake unrepresentable.
3. A test at the behavior boundary.
4. A hook or CI step.

No new dependency and no custom lint plugin for one rule. When the check costs
more to maintain than the line it replaces, keep the line and say so.

## Step 3 — Apply approved items

Per item: add the check, plant one violation and see the check fail, remove
it, run lint, typecheck and tests, then delete the prose. If the check fails
on existing code, stop and report — fixing that code is a separate decision.
Shrink root instructions to what no check can catch. No commits unless asked.

## Step 4 — Ablation eval (optional)

Tests whether the surviving Judgment text earns its context. State the cost
first (tasks × 3 conditions × 3 runs, plus judging) and skip it when too
little text survives to justify that.

1. **Tasks:** 1–2 realistic tasks modeled on the repo's recent history, each
   with a 10-point rubric and probe tests written before any run and kept out
   of the agents' reach.
2. **Prune rule, written down before any run:** e.g. drop the larger text set
   unless its median beats the smaller set's by 2 points.
3. **Conditions**, differing only in the text under test (Guards stay in all):
   - A — everything that survived Step 3.
   - B — repo-domain text only (architecture, gotchas, invariants); no
     generic process or style rules.
   - C — minimal root instructions; no skills, no extra docs.
4. **Runs:** 3 per condition, each a fresh agent session in its own detached
   worktree (`git worktree add --detach`) under a temp dir **outside the
   repo** — agents also load instruction files from parent directories. Commit
   the condition's text there first (no branch, never pushed) so each run's
   diff holds only the agent's work. Same model, prompt and permissions.
   Global instructions and skills load in every condition: disable them if
   the runner can, else list them as a constant.
5. **Leak audit:** from each transcript, list the instruction, skill and doc
   files actually opened versus merely present in the system prompt. A run
   that read text its condition excludes is void; rerun it.
6. **Grade blind:** strip branch names, SHAs, condition labels and agent
   notes; shuffle. Probe tests first, then a judge on a different model than
   the runner scores diff and built artifact against the rubric. Judge scores
   are claims: check outliers against the diff yourself.

Remove the worktrees when grading is done.

## Step 5 — Report

- Scorecard per task and condition: probes passed and every run's score, not
  only the median. Three runs is weak evidence; a gap inside the run-to-run
  spread is "no measurable difference", so the smaller set wins.
- Files never opened in any run.
- Where extra text helped and where it hurt.
- Text that fails the pre-registered rule, as numbered delete items for
  approval. Guards are exempt whatever the scores: a typical task never
  triggers them.
- Failure modes that recurred across runs, each with the check that would
  catch it (Step 2 order). Propose prose only when no check can.
