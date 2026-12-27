---
name: dead-code-purge
description: Use when the user seeks to remove dead code, unused dependencies, stale flags or unused assets, or to make a codebase smaller. For open-ended improvement without a specific goal, use refine.
metadata:
  source: "https://x.com/chenchengpro/status/2129906800980041948"
---

Find everything in this codebase that has no live path from a real entry point, and delete what the user approves. That covers dead code, unused dependencies, flags that never change, duplicate helpers, and unused config, assets and strings. Aim for a big cut, at least 15% of the code. Find what's dead with whole-program reachability analysis, the way a linker drops unused code. Count public exports, framework conventions and dynamic references as live paths, and keep anything you can't prove dead.

First change nothing: list the proposed deletions as numbered items, each with its location, the evidence that it's dead and the size of the cut, along with the total against the 15% target. Then stop until the user approves specific items.

Delete only the approved items. Prove that behavior didn't change by recording the test and output results before the first deletion and checking they still match after each deletion. Finish with a before/after table of lines, files, dependencies and build size, and a list of anything that looks dead but has to stay, with the reason for each. If the cut falls short of 15%, say why and give the number you actually reached.
