---
id: FIX3
title: Clicks: UI owns the mouse everywhere, clicking outside closes cards and popups, no dead buttons
status: doing
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX3
since: 2026-11-30T18:22:06
---
## Goal
From the owner's playtest (GATE7 bugs 1 and 6).
- With a card, menu or popup open, clicks fall through to the map: plots and buildings react under it.
- The park-name popup can't be closed by clicking outside it.
- Buttons sometimes don't react (claim, Open the gate, ...). The pin bar rebuilding its rows every second was one
  cause (fixed in GATE7 with queue_free); find any other: something rebuilding or re-popping a card while the mouse
  is down, a Motion.pop scale under the cursor, an invisible control on top.

## Acceptance
- One shared rule (a helper in the existing HUD code, not a new framework): a click outside an open card or popup
  closes it, and that click doesn't also act on the map. Applies to the tree card, pin card, info card, park name.
- Nothing under an open UI element reacts to clicks or hover.
- Named cause for the dead clicks, with a test that would have caught it if it's logic.

## Guesses allowed
Which panels count as "modal" (closes on outside click) vs. always-on bars (build bar, HUD): bars stay, cards close.
