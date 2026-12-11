---
id: TF8
title: The selected node in the tree glows red so it stands out
status: done
deps: TF1
area: ui
parent: tree
human: false
owner: worker-TF8
since: 2026-12-04T17:31:11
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

> **review 2026-12-04T17:22:02:** Built: the node whose card is open in the tree gets a soft red halo (3 layers, r+8..r+20, alpha 0.22/0.16/0.10) and a 3 px red ring just outside its rim, on top of its normal state look. Claimable keeps its pulse. The ring is drawn under the node so the rim dots, lock and badge stay on top. It fades in over CARD_IN (0.22 s) when the card opens and out over CARD_OUT (0.16 s) when it closes. Switching nodes moves the glow from one to the other. New colour Palette.SELECT = #D9706A.
Files: scripts/palette.gd (SELECT), scripts/tree_node_view.gd (draw_node gets an optional sel 0..1), scripts/tree_screen.gd (Dot.sel with a redraw setter, plus _glow(), called from open_card, _close_card and open_in_tree, one tween per dot), tests/show_tree_nodes.gd (new row: locked/open/claimable/claimed, plain next to selected), CHANGELOG.
./gd check: all ok.
Screenshots: shots/TF8.png shows the selected pairs on the night sky. The red reads clearly on all four states and does not clash with the butter claimable glow. shots/TF8-live.png (AT=2 show_tree_card) shows the real tree with the 2nd builder shed card open and that node glowing.
Not verified: the feel of the fade (watch it in show_tree_card). There's no unit test for _glow because it's a tween wired to the card. Pin cards over the park don't light the node (the tree isn't visible there).
Guesses: halo size and alpha, ring width and offset, and the shade (the ticket's suggested #D9706A).
Frame: mean 2.71 ms, worst 12.46 ms (show_tree_nodes)
Demo: ./gd demo res://tests/show_tree_nodes.gd (the 'selected' row: each state plain, then selected). For the fade: ./gd demo res://tests/show_tree_card.gd (cards open at 2 s and 4.5 s and close at 3.5 s)
