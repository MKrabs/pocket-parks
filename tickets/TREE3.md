---
id: TREE3
title: Themes add to the bar: neutral pack + up to two theme packs, frozen buildings, goal 6
status: done
deps: TREE2
area: progression
parent: 0.8
human: false
owner: worker-TREE3
since: 2026-11-30T14:25:40
---
## Goal
`docs/design/game.md` → "The park tree". The build bar shows the neutral park pack plus the owned nodes of the park's themes
(not a whole-theme swap). Frozen buildings of a dropped theme keep working but offer no Upgrade and can't be placed. Onboarding
goal 6 becomes "Open the park tree" (points at the gate card) instead of the direction picker; the picker goes. T stays a debug
key. Existing saves: their current theme becomes their first theme with tier 1 owned.
## Acceptance
Tests: the bar lists neutral + owned nodes; frozen rules; old-save migration. Shot of the bar with two themes. `./gd check` ok.
CHANGELOG line.

> **review 2026-11-30T14:06:08:** Built: the build bar is the neutral park pack plus whatever the claimed tree nodes build (ParkTree.bar_ids, BuildBar.items). T stays a debug key: any other active theme shows that whole pack, which also keeps the finished test zoo and old tests as they were. Frozen: ParkMap.frozen(id) (dropped theme, no open node builds it) blocks can_place and can_upgrade, and the info card hides Upgrade. The zoo snack stand keeps working. Goal 6 is now 'Open the park tree' (30 XP). It's met by TreeScreen.open() noting 'book'. The direction picker is gone (GoalCard, Goals.choose and direction removed). Migration: SaveGame.restore calls tree.adopt(saved theme) when the tree has no theme and hasn't dropped it. That opens the theme and claims its 1-✦ buy nodes, i.e. the old tier 1 (zoo: gate, wood habitat, trees/fountain/pond, snack cart). After that main always loads with Buildings.use('park'). The tree's claim/pick/drop now also refills the bar. Specialties: a park's tree themes offer theirs (otherwise zoo specialists would never appear once active stays 'park'). net.theme announces the first tree theme.
Files: scripts/park_tree.gd, park_map.gd, build_bar.gd, goals.gd, goal_card.gd, info_card.gd, save_game.gd, main.gd, CHANGELOG.md. New tests/test_tree_bar.gd (migration, bar lists, frozen) and tests/show_tree_bar.gd. Updated test_goals (goal 6). test_save and test_tree_feed now pack in 'park', because a 'zoo' save is migrated.
./gd check: all ok.
Screenshot (shots/TREE3.png): the zoo was dropped and the park runs festival + cinema. The Attractions tab shows Pond (neutral), Bandstand (festival) and Screen Room (cinema), with no zoo. The frozen zoo Snack Cart card shows Demolish but no Upgrade, even though building level 2 is owned.
Guesses: (1) 'tier 1 owned' = the theme's 1-✦ buy nodes with no money and no cross-chapter need. They count as ✦ spent, so dropping that theme refunds 4 ✦ once. (2) I read 'points at the gate card' as the caretaker's line at the gate pointing at the ✦ chip: 'Click the ✦ by your park's name, or press P.' Please check that wording. (3) A frozen card just has no Upgrade button. There's no 'theme dropped' line on it. (4) A save made after pressing T in another theme gets that theme adopted on reload (debug only).
Not verified: mouse feel, and a real old save file from disk (covered by the restore test only). docs/design/game.md → First start goal 6 still describes the picker, so the orchestrator should update it.
Frame: mean 0.54 ms, worst 0.58 ms (show_tree_bar)
Demo: ./gd demo res://tests/show_tree_bar.gd (Attractions tab has neutral + festival + cinema items, no zoo; Snack Cart card on the right has no Upgrade; click Shops to see stalls + popcorn)

> **owner 2026-11-30:** Goal 6 line kept as worded. Old-save migration may refund the 4 adopted ✦ on a drop (fine, pre-alpha).
> Frozen card without a reason line is enough for now (follow-up TREE19).
