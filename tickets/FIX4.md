---
id: FIX4
title: Tree screen glitches: pin card reopens, cutscene inside the tree, hub lines, ribbons vanish
status: doing
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX4
since: 2026-11-30T18:22:08
---
## Goal
From the owner's playtest (GATE7 bugs 3, 7, 8, 9).
1. Clicking a pin while its card is already open opens it again and replays the pop. Open = no-op (or close).
2. The first-catch cutscene played while the tree scroll was open. It waits until the scroll is closed.
3. The hub ✦: lines from the centre draw over the centre circle. Start them under it (draw order or start point).
4. Ribbons disappear abruptly when a card opens (TREE13 hides them). Animate them out and back in with the existing
   Motion kit; keep the hero ride exactly as it is (the owner loves it).

## Acceptance
Each of the four, with a check in tests/test_tree_screen.gd where it's logic (1, 2), and a shot for 3 and 4.
