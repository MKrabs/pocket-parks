---
id: TREE13
title: Pins under the park name + hero transition into the tree; chapter 1 replaces the goal card
status: todo
deps: TREE2
area: ui
parent: 0.8
human: false
owner: 
since: 
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. → "Pins" and the hero card in "Opening and closing". Pins (up to 3) replace the goal card; chapter 1 nodes auto-pin
in turn; Claim works from a pin's card; Open in tree runs the hero transition (the card sticks to the inner roller edge,
ScrollReveal.inner_edges()). Claims outside the tree queue their fuse animations for the next open.
