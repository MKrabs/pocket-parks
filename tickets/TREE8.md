---
id: TREE8
title: Tree layout: fixed radial positions and onion rings (pure)
status: done
deps: 
area: ui
parent: 0.8
human: false
owner: worker-TREE8
since: 2026-11-30T10:20:47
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

> **review 2026-11-30T01:20:53:** Built scripts/tree_layout.gd (class TreeLayout, pure static funcs): rings() (depth, 1 = no in-chapter parents, parents not in the dict count as cross-chapter and are ignored), place(nodes, ring_gap=140) and onion(nodes, outward). Each node hangs off its deepest parent (ties: smallest id). Roots split the circle by subtree size, starting at the top. Children split their parent's sector. An 'all of' node takes the circular mean angle of its parents. Each ring is then spread to MIN_GAP = 64 px straight-line distance (cut at the widest gap, merge clusters that overlap, so nodes move as little as possible; if a ring is too crowded, spacing falls back to even). Tests: tests/test_tree_layout.gd on a 30-node graph with 5 roots and 2 all-of nodes covers depths, determinism (including reversed key order), radius = depth*gap, every pair >= MIN_GAP, all-of strictly between its parents' angles, onion order both ways, a crowded 12-child ring and an empty graph. ./gd check: all ok. Screenshot shots/TREE8.png: the graph on CREAM with faint ring guides. Roots are blue, all-of links clay, every node on its ring, x1 between a12 and b1, x2 between c2 and d1, nothing overlaps or leaves the screen. Guesses: MIN_GAP 64 px is a fixed constant, not tied to ring_gap; angle 0 is the top; sectors re-centre on a node after it is spread. I merged master into the branch to get the 2026-11-30 spec. Not verified: how it looks with real node art (that comes with the screen ticket).
Demo: ./gd demo res://tests/show_tree_layout.gd (static picture of the 30-node graph: sectors, rings, all-of nodes between their parents)

> **owner 2026-11-30:** Root branches go clockwise from the top in id order (sorted ids); authors pick ids to set the order. MIN_GAP 64 px stays until the screen ticket tunes it with real art.
