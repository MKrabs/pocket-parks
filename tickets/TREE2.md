---
id: TREE2
title: Park tree screen v2: integrate star map, nodes, scroll, chapters, half-half card, claim; switch caps to the tree
status: todo
deps: TREE7, TREE9, TREE10, TREE11, TREE12
area: ui
parent: 0.8
human: false
owner: 
since: 2026-11-29T10:15:41
---
## Goal
`docs/design/game.md` → "The park tree". A gate card (like the goal card) with the 5 conditions ticked off. Once open, a tree
screen (HUD button + key) showing your theme(s): 3 tiers, nodes as drawn icons with cost, owned/open/locked states, the tier
checklist, your points, "Start a second theme" when allowed, "Drop theme" with a confirm. Palette, Nunito, squircles.
## Acceptance
Shots: the gate card part-done; the tree screen with one theme at tier 2 and the second-theme offer. Tests for the screen's
state from ParkTree. `./gd check` ok. CHANGELOG line.

> **review 2026-11-29T09:13:02:** Built: scripts/gate_card.gd (GateCard: 5 gate conditions with round ticks, under the goal card in the HUD's top-left column; once the tree is open it shrinks to a green 'Park tree · P' button) and scripts/tree_screen.gd (TreeScreen, a centred CanvasLayer panel: header with tree points chip + Close; per theme a column with Drop theme (inline confirm: 'Its buildings stay but freeze.' Keep / Drop), tiers 1-3 with Open/Locked/Coming later chip and the tier checklist ticked from ParkTree.met, nodes as 96x88 squircle buttons with a drawn icon (first animal, else first building with parts), name, cost chip (butter; coral when short of points), owned = green with a tick, locked = stone and faded; below, 'Choose your first theme' / 'Start a second theme' offer buttons with a drawn building, or the line 'A second theme can start once Zoo is at tier 2'). Wiring in main.gd: tree saved under 'tree', updated once per sim second (_tick_tree), P toggles the screen (only when open, not while visiting), Esc closes it, a toast 'The park tree is open: press P' when it opens. Gate sources wired: caught = any non-wrongful sim.arrests; got_away = new ParkSim.escaped[sender] set in _settle when an actor leaves with loot (bot parks; live friend parks not tracked); good_day = note_day at day end when there were guests. hud.gd: gate_card slot. Tests: tests/test_tree_screen.gd (GateCard.ticks, TreeScreen.node_state owned/open/short/locked, offers + offer_title through start/tier 2/two themes/drop). ./gd check: all 50 ok. Shots: res://tests/show_tree.gd (default = gate card with 2 of 5 ticked; SCREEN=1 = zoo at tier 2, 4 owned, 2 points left, second-theme offer of the 4 other themes) - both looked at, fit 1280x720, no overlaps except a takin horn tip under its cost chip. CHANGELOG Added line. Not verified: mouse feel of buying/dropping in a window, the toast on opening, a real escaped-thief run. Guesses: key P; gate card hidden until the first-start goals are done; the screen also offers the FIRST theme when none is started (TREE3 migrates old saves); checklists shown for open tiers too (all ticked); buying a node does not change the build bar yet (TREE3).

> **todo 2026-11-29T10:15:41:** Owner: the screen is unintuitive and doesn't make sense at first: unclear what a node is, how tiers and their checklists work, where points come from. It reads as a list of unlocks, not a tree. Wait for TREE6 (the owner redesigns it as a real skill tree with connected nodes and prerequisites) and build the screen to that. Notes: (1) UI only: remove the sim feed and the save from this branch (_tick_tree's caught/got_away/note_day, ParkSim.escaped, d['tree'] in main.save). TREE4 owns that and puts the tree on ParkSim, so read sim.tree. Your got_away also counted the avatar and thieves still inside at day end, which the owner ruled out. (2) Your guesses (P key, card hidden until the first-start goals, first-theme offer) can stay but aren't locked in. (3) The takin horn tip sits under its cost chip. (4) The worktree's gd has no 'demo' subcommand; rebase on master so './gd demo res://tests/show_tree.gd' works.

> **todo 2026-11-30 (Claude, from the owner's TREE6 redesign):** Start over against docs/design/game.md → "The park tree" (2026-11-30).
> The old screen on t/TREE2 is superseded: reset the branch to master (`git reset --hard master` in the worktree is fine, nothing
> there is kept). Build the screen from the parts: TreeLayout (TREE8), StarMap (TREE9), TreeNodeView (TREE10), the tree motion
> (TREE11), ScrollReveal (TREE12), on the ParkTree model (TREE7). Chapters as ribbons with the onion switch, the half-half node
> card (reuse InsetPanel.place's split logic), Claim/Pin/Drop, the ✦ chip by the park name + P. Switch building level, sheds,
> specialties, plots and variants from ParkLevel.UNLOCKS to tree.cap(), and fences/animals to the theme chapters; level-ups
> call tree.note_level. Old 0.5.0 saves: claim for free the Your-park buy nodes their level already gave. Pins + hero are TREE13.
