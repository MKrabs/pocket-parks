---
id: TF6
title: Show scripts the owner can watch: no name dialog, about 10 s before each change
status: done
deps: 
area: tools
parent: tree
human: false
owner: worker-TF6
since: 2026-12-04T17:17:18
---
## Goal
(Owner, NEW2 review) Show scripts run too fast to watch, and the park name dialog covers them.
1. Show scripts start with the name dialog skipped (the park already named).
2. Each step the owner should watch holds for about 10 s before the change happens (a shared const that a show
   script can read, not a number per script). Update the existing show_*.gd that step through changes, and keep
   their `Demo:` timings in the handoffs current only for this bundle's tickets.

## Acceptance
- `./gd check` still passes, including the frame budget (shows get longer; check the check run time and name it).
- Name every show script you changed.

## Guesses allowed
How the dialog is skipped; which scripts count as "stepping through changes".

> **review 2026-12-03T00:45:59:** Built: (1) Show scripts skip the park-name dialog. main.gd has a new ask_name flag. In _ready it is set to false when the SceneTree script is res://tests/show_*. _tick_goals only opens 'Name your park' when ask_name is true, so no show script needed editing for this. Tests (test_goals) still get the dialog. (2) A shared const main.gd SHOW_HOLD := 10.0. Show scripts that use main read main.SHOW_HOLD; show_tree and show_tree_why read it through const MAIN := preload('res://main.gd'). Show scripts changed, all in tests/: show_beginner_bar (one step every 10 s, the last at 80 s), show_built_after (the new tree at 10 s), show_charm (stroll marks at 10 s), show_got_away (notice closes and comes back every 10 s), show_first_catch (first approach at 10 s, bubbles click every 10 s, 10 s rest after each scene before the next), show_tree_pins (7 steps 10 s apart, then 10 s before the loop restarts; AT= still works in seconds), show_tree_why (each card step 10 s), show_tree (the SWITCH=1 and CARDS=1 modes step every 10 s). The ./gd shot seconds in their header comments are updated. main.gd also changed. Not changed, on purpose (my guess at what counts as stepping): show_scroll, show_tree_motion, show_travel, show_star_map (the motion itself is what you watch), show_chat (lines all come at once after a 1.5 s walk), show_net (dev env flows), show_feedback/host/readme (late freeze for the readme still). No CHANGELOG line: players don't see this. ./gd check: all ok, 32 s wall. The frame check runs a fixed 120 frames, so longer shows don't make it slower. A first run while the machine was loaded (load 16, other workers) failed 5 show scripts I didn't touch (builder_xp, habitat_card, habitat_items, janitors, specialty_card). Alone they gave different numbers on each run (builder_xp 15.1, then 5.5 ms), and the full re-run at lower load passed everything. Screenshots: show_built_after at 12 s has the park named 'Pocket Park' with no dialog, the 'A tree by the path' pin, and a new tree site by the cart. show_beginner_bar at 22 s has the Shops tab with the Park Café 'unlock in tree' and no dialog. Not verified: how long 10 s actually feels in a window. Guesses: the dialog is skipped by script path, not by a flag in each show; first_catch's first scene also waits 10 s. Earlier Demo: timings for this bundle: no TF1-5 show scripts exist yet on this branch, so there was nothing to update. NEW2's and NEW5's old Demo lines (3 s and ~2 s a step) are now 10 s and 10 s a step. Frame: mean 0.69 ms, worst 0.99 ms (show_beginner_bar)
Demo: ./gd demo res://tests/show_built_after.gd (no name dialog; the pin stays empty for 10 s, then the new tree goes up beside the path)

> **owner 2026-12-04:** 10 s hold is fine; motion shows (scroll, travel, star_map, chat, ...) keep their own pace.
