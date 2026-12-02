---
id: TF8
title: The selected node in the tree glows red so it stands out
status: todo
deps: TF1
area: ui
parent: tree
human: false
owner: 
since: 
---
## Goal
(Owner, 2026-12-03) When a node is selected in the tree (its card is open), it should glow or look different from the
rest by being red. **Default:** a soft red halo plus a red ring on top of its normal state look (claimable keeps its
pulse), fading in with the card and out when it closes (use TF1's card open/close timing). Add a warm pastel red to
palette.gd (e.g. `SELECT := Color("#D9706A")`); CORAL already means "invalid" in the park. The owner judges the shade.

## Acceptance
- A show script with a selected node next to unselected ones in each state (open, claimable, claimed, locked).
  Screenshot it.
- `./gd check` passes.

## Guesses allowed
Halo size and shade.
