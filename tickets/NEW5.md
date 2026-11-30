---
id: NEW5
title: Build bar for beginners: chapter 1's builds first, locked items say why and lead to the tree
status: todo
deps: 
area: ui
parent: ch1
human: false
owner: 
since: 
---
## Goal
From GATE7 → Clarity. A new player can spend into the ground before the park opens, doesn't find the shop at "Connect
the path", and can't tell why the Fountain doesn't build or how to get the park café.
**Defaults (owner took defaults 2026-11-30):**
1. Until chapter 1 is done, the build bar offers only chapter 1's builds (gate repair, path, snack cart, tree) plus
   what the player already owns. Everything else appears when chapter 1 is done (existing saves past ch. 1 see no change).
2. The build bar is open by default during chapter 1, so "Connect the gate to the path" shows the path right away.
3. A locked or not-buildable item says why in its tooltip ("Needs a Water builder", "Unlocked in the park tree"), and a
   click on a tree-locked item opens the tree on the node that unlocks it.

## Acceptance
- A test on the pure rule: which items are offered at each chapter 1 step.
- A show script: the bar during chapter 1, then after it; a locked item's tooltip; the click into the tree.

## Guesses allowed
Tooltip wording, how "locked" looks (dimmed, a small lock badge), where the bar's open/closed state lives.
