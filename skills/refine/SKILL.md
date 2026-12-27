---
name: refine
description: Use when the user seeks to improve a project, or part of it, without saying what to improve, leaving the agent to judge what matters most across code, design and user experience. Applies to open-ended requests to refine, polish or level up a project. For a specific goal, use the matching skill, such as dead-code-purge for removing code, perf-100x for speed, repo-docs for docs, agent-docs-prune for agent instructions, improve-codebase-architecture for architecture, or code-review for a diff, branch or PR.
---

Refine the project, or the part the user names, to the standards of a world-class engineer and designer: correct, secure, reliable under its real load, fast, simple to maintain, and clear, consistent and accessible to use.

The user has set no specific goal, so decide for yourself what matters most. Learn what the project is for, who uses it and what its docs promise, and judge it against that. Look at the whole, then rank by what hurts users most. Address root causes, and prefer changes that remove code or interface over changes that add them. Keep intended behavior, public contracts and visual identity; mark any proposal that would change them.

Plan first and edit nothing. Include only concrete problems, not taste, each confirmed in the code or the running project. Deliver a numbered plan ranked by impact: for each item, its location, the input or situation and what goes wrong, the fix, and how to verify it. Leave out problems not worth the cost of fixing, say what you did not check, then stop.

Edit code only when the user asks, and only the items they choose. Prove each fix by exercising the real behavior, in the browser for UI, and keep the project's checks passing. Report what changed and how it was verified.
