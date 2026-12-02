---
id: TREE19
title: Frozen building card: one line saying it's from a dropped theme (why there's no Upgrade)
status: todo
deps: TREE3, THEME11
area: progression
parent: themes
human: true
owner: worker-TREE19
since: 2026-11-30T14:30:24
---
## Goal
A building from a dropped theme loses Upgrade with no reason given (TREE3). Add one short line to its info card.

> **review 2026-11-30T14:30:24:** Info card of a frozen building (dropped theme, upgradable kind) gets one body line: 'Dropped theme · no upgrades', in the slot where the Upgrade button used to be explained. Files: scripts/info_card.gd (_building, 2 lines), tests/show_tree_bar.gd (header comment only; it already opens on a frozen zoo snack cart card), CHANGELOG.md (Added). ./gd check: all ok. Screenshot: Snack Cart Lv 1 card reads Shop / Today / Paths / Open, all fine / Dropped theme · no upgrades, on one line, then Demolish; no Upgrade button. Guesses: wording (tried 'From a dropped theme: keeps working, no upgrades' first; it wrapped to two lines, so shortened); line only shows for buildings that could be upgraded at all, since for the others there's no missing Upgrade to explain; theme isn't named. No unit test: it's a single condition on map.frozen(), which test_tree_bar already covers. Not verified: nothing beyond the screenshot.
Frame: mean 0.59 ms, worst 0.66 ms (show_tree_bar)
Demo: ./gd demo res://tests/show_tree_bar.gd (Snack Cart card on the right: last line 'Dropped theme · no upgrades', no Upgrade button)

> **owner 2026-11-30:** On hold, not merged. The owner wants to rethink themes in a park (including dropping one) first; see THEME11. Branch t/TREE19 kept as is.
