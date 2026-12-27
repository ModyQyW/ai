---
name: agent-docs-prune
description: Use when the user seeks to prune, slim down or justify agent instructions such as AGENTS.md, skills, rule files and the docs they point to, including when those instructions crowd the context or agents keep ignoring them. For writing or fact-checking AGENTS.md, use repo-docs.
metadata:
  source: "https://x.com/poteto/status/2128595523787431957"
---

Cut the repo's agent-facing text to what earns its context: a claim stays only when no check can enforce it and an agent would get it wrong without it. Prune always-loaded text first (root instructions, unfiltered rule files, skill descriptions), because every turn pays for it.

Cover AGENTS.md at every level, skills, editor rule files, and the architecture or spec docs they send agents to. README and CONTRIBUTING are for people and stay out. Report on CLAUDE.md but never edit it.

## Judge every claim

- **Wrong:** contradicts the code, config or history. Fix or delete it.
- **Restates:** one step away in the manifest, types, config or tree. Delete it.
- **Enforceable:** move it into a check, then delete the prose. Prefer a rule in a tool the repo already runs, then a type, a test, and a hook or CI step. Add no dependency or custom lint plugin for one rule. Keep the line when the check would cost more to maintain.
- **Guard:** covers safety, authorization, secrets, or destructive or production actions. Always keep it, and also enforce it where a hook or permission rule can.
- **Judgment:** everything else. Keep it only if concise.

## Shape of a skill

Propose a rewrite for each skill written in this repo that doesn't follow this shape. Leave out skills installed from elsewhere, because updates overwrite them.

- **Description (when to trigger):** start with "Use when the user seeks…", not what the skill does. Name user intents and the contexts where it applies, including requests that don't name the domain. Leave out steps, approval gates and proof methods. End with one boundary sentence: "For X, use Y." Keep it to a few sentences, 1024 characters at most.
- **Body (what to achieve):** state the goal, constraints, approach, required evidence, deliverable and stop condition. Cut procedures, tool tables, reference numbers, report templates and git workflow that a capable model can work out. Keep repo-specific commands and scripts, which a model cannot infer.

## Propose, then stop

Stay read-only and report each file's size and when it loads, then numbered items with the claim's `file:line`, verdict, evidence, action, replacement check and bytes saved. Wait for the user to approve specific items.

For each approved item that adds a check, plant a violation and see the check fail before deleting the prose. If existing code already violates the check, stop and report: fixing that code is a separate decision. Finish with lint, typecheck and tests passing, and report the bytes saved.

## Measure what survives (optional)

An ablation eval tests whether the remaining Judgment text helps. It is expensive, so state the number of runs and get a separate yes. Skip it when little text survives.

- Compare all surviving text, repo-domain text only, and minimal root instructions, on one or two realistic tasks from the repo's history, three fresh sessions each. Guards stay in every condition; model, prompt and permissions stay the same.
- Fix the tasks, rubric, probe tests and pruning threshold before any run, and keep them out of the agents' reach.
- Run each session in a detached worktree outside the repo, because agents also load instruction files from parent directories. Commit the condition's text there first so the diff holds only the agent's work. Disable global instructions and skills, or report them as a constant.
- Check transcripts for the instruction files each run actually opened. Void and rerun any run that read text its condition excludes.
- Grade blind: probe tests first, then a judge on a different model. Check outlier scores against the diff.

Report every run's score, files no run opened, and where extra text helped or hurt. A gap within the run-to-run spread means no measurable difference, so the smaller set wins. Propose the resulting deletions, never Guards, as numbered items for approval, and remove the worktrees.
