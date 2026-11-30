---
id: TREE8
title: Tree layout: fixed radial positions and onion rings (pure)
status: doing
deps: 
area: ui
parent: 0.8
human: false
owner: worker-TREE8
since: 2026-11-30T01:16:19
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. New scripts/tree_layout.gd, class TreeLayout, pure static funcs. Independent of TREE7: input is just the graph shape.
## Contract
- `TreeLayout.rings(nodes: Dictionary) -> Dictionary` id -> depth (int, 1 = a root: no in-chapter parents; else 1 + max of parents).
- `TreeLayout.place(nodes: Dictionary, ring_gap := 140.0) -> Dictionary` id -> Vector2, centre (the ✦ hub) at (0, 0).
  `nodes` is id -> {parents: Array[String]} (extra keys ignored). Roots split the circle into sectors weighted by
  subtree size; children sit in their parent's sector on the next ring; an "all of" node (several parents) sits at the mean
  angle of its parents. Nodes on one ring never closer than a minimum arc gap (spread them if needed).
- `TreeLayout.onion(nodes, outward: bool) -> Array` of Arrays of ids, ring by ring (outward: centre first).
- Deterministic: the same graph always gives the same positions (sort ids, no randomness).
## Acceptance
tests/test_tree_layout.gd: depths, determinism, every node at radius ≈ depth·gap, no two nodes closer than the minimum gap
on a 30-node test graph with 5 roots and 2 "all of" nodes, all-of node between its parents' angles, onion order both
ways. A debug shot: tests/show_tree_layout.gd draws the 30-node test graph as plain circles and lines on CREAM
(shots/TREE8.png). ./gd check ok.
