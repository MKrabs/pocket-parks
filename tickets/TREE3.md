---
id: TREE3
title: Themes add to the bar: neutral pack + up to two theme packs, frozen buildings, goal 6
status: todo
deps: TREE2
area: progression
parent: 0.8
human: false
owner: 
since: 
---
## Goal
`docs/design/game.md` → "The park tree". The build bar shows the neutral park pack plus the owned nodes of the park's themes
(not a whole-theme swap). Frozen buildings of a dropped theme keep working but offer no Upgrade and can't be placed. Onboarding
goal 6 becomes "Open the park tree" (points at the gate card) instead of the direction picker; the picker goes. T stays a debug
key. Existing saves: their current theme becomes their first theme with tier 1 owned.
## Acceptance
Tests: the bar lists neutral + owned nodes; frozen rules; old-save migration. Shot of the bar with two themes. `./gd check` ok.
CHANGELOG line.
