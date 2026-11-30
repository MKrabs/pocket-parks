---
id: PERF3
title: Performance review: go through the slowdown list below, every now and then
status: todo
deps: 
area: core
parent: 0.8
human: true
---
## Goal
Owner, 2026-11-30: keep a list of changes that made frames slower; a periodic performance review starts from it.
Reviewers append one line per slowdown seen (date, show script / place, numbers, suspected source).

## Slowdowns
- 2026-11-30: tests/show_tree_nodes.gd (TREE10, tree_node_view.gd) frame mean 4.46–4.53 ms vs 4 ms budget in 2 of 3 `./gd check` runs (seen in TREE15 review); flaky on the edge.
