---
id: TREE2
title: Park tree screen v2: integrate star map, nodes, scroll, chapters, half-half card, claim; switch caps to the tree
status: done
deps: TREE7, TREE9, TREE10, TREE11, TREE12
area: ui
parent: 0.8
human: false
owner: worker-TREE2
since: 2026-11-30T13:52:24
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

> **review 2026-11-30T12:55:17:** Rebuilt from master per the 2026-11-30 redesign (the old screen is gone). Demo: ./gd demo res://tests/show_tree.gd

BUILT
- scripts/tree_screen.gd (TreeScreen, CanvasLayer 5): ScrollReveal opens onto a StarMap; chapter ribbons on the left roller (bottom-up in opening order, finished = crown); default chapter = most recently opened. Nodes laid out by TreeLayout (ring gap 120) and drawn by TreeNodeView; lines from the hub for roots, lit/fuse/none by state, all-of knots. Drag/wheel/Home/double-click go to the map; the sky Control eats mouse events so the park doesn't pan underneath. Click a node -> half-half card via InsetPanel.place (map pans the node into the centre of its half; the card hides the ribbons): big icon, name, kind, Gets, Needs with live ticks, Claim (Locked/disabled until claimable), theme picker buttons on a claimed Choose a theme while picks()>0, Drop theme on a theme's root (inline confirm Keep/Drop). Esc or a click on the sky closes the card; Esc/P again closes the scroll. Claim plays TreeMotion: pop, a star flies to the hub for point gets, fuse burns, locks pop and drop, newly shown lines draw in. Chapter switch plays the onion out/in. Refreshes once a second while open.
- HUD: a squircle chip with a 4-point star next to the park name (butter + count of claimable nodes, bounces when the count rises); click or P opens the tree (not while visiting). Opening notes the 'book' fact (ch.1's last quest). Claims/picks/drops save.
- Caps switch: ParkMap.tree (set by ParkSim, also when a restore replaces sim.tree); ParkMap.cap(key) = tree.cap(key) (no tree = no limit, bot parks). plot_needs/shed_needs/opens_at/upgrade_needs now return 0 open / 1 waits for the tree / -1 never; texts say 'in the park tree'. Fences glass/wall/net and the animals the old levels gated open via ParkTree.gives(build|animal) from the zoo nodes; starters and the wood fence stay open. Sim calls tree.note_level(ParkLevel.of(xp)) once per sim second. Level-up card says '+1 park point'. ParkLevel.describe/needed/building_opens removed.
- Old 0.5.0 saves (no 'tree' key): ParkTree.migrated(level) claims+pays the Your-park buy nodes whose caps the old level gave, opens Your park, and sets tree.level so those levels give no points again.
- Fixes on the way: TreeNodeView badges named after icons (point, coin, ribbon, gate, fountain) drew as text, now glyphs; ScrollReveal ribbons grow to fit long labels ('A fresh start' overflowed); FrameMeter could run _process once after queue_free (flaky check failures in test_palette etc).

TESTS: tests/test_tree_screen.gd (default chapter, titles, line modes, knots, claimable count, card needs/gets/hidden/picks/drop, caps via sim tree, restore reaches the map, level-ups give points, migration at lv 4 and 1, a claim on the real screen opens the child and lights its line, Esc). Rewrote level-gate tests to the tree: test_unlocks, test_plots, test_park_level, test_construction, test_animal_flow, test_specialties, test_habitats, test_select, test_tree_feed, bench_frame. ./gd check: all ok, nothing else.

SHOTS looked at: show_tree.gd Zoo chapter (claimed/claimable/open/locked, hub 3 points, ribbons), CARD=zoo_wall (card on the right half, node centred in the left), CH=park CARD=park_theme, CH=park CLAIM=park_lv3, main scene HUD chip.

NOT VERIFIED: mouse feel of drag/zoom/click inside the scroll in a window; the claim motion's look frame by frame (only state at the end is tested); the onion switch visually; the HUD chip with a count (the shot park had 0).

GUESSES: no Pin button (TREE13 owns pins); the chip is always visible (ch.1 is the onboarding, its last quest is opening the tree); old saves get Your park opened and no points for past levels; only what levels used to gate (glass/wall/net, capybara etc) is now tree-gated, the wood fence and starter animals stay open until TREE3 reworks the bar; the chapter title label stays fixed top-left and nodes can pass under it; card is cream on the night sky.

> **todo 2026-11-30T13:20:01:** Owner: looks amazing. Fix the chapter-switch APPEAR transition (disappear is great): sometimes the order is wrong and middle nodes come in before the rest, sometimes the whole tree pops in at once, sometimes the new chapter first plays the disappear transition, stops after a few ms, then plays appear. Notes: (1) _step_switch recomputes 'half' every frame from chapter_nodes(chapter); after _build(to) the chapter changed, so half = the NEW chapter's onion time. Fewer rings -> k jumps past the end -> everything pops at once. More rings -> t < half again -> coming=false -> disappear plays on the new nodes, then appear. Store half in _switch at the start. (2) Order: _depth comes from TreeLayout.rings but the ring count from TreeLayout.onion(...).size(); check they agree (and that lines/knots get the right owner's depth) so it really goes ring by ring from the centre. Add a test that steps a switch between chapters with different ring counts and checks each ring's alpha in order, and that no node is 1.0 before its ring. (3) Owner: no care for old saves (pre-alpha); old saves start the tree fresh. Remove ParkTree.migrated and its tests; no 'tree' key -> a new ParkTree. (4) The starter fence/animals staying open is fine, the starting base changes soon anyway. Everything else stays as built.

> **review 2026-11-30T13:25:06:** Fixed the chapter-switch APPEAR transition, removed old-save migration. Everything else as built.

FIX (scripts/tree_screen.gd): show_chapter now stores both onion lengths in _switch at the start: half = the OLD chapter's out time, rings = the NEW chapter's ring count. _step_switch no longer recomputes them from 'chapter', which _build(to) had already changed, so: fewer rings no longer pops everything in at once, more rings no longer replays the disappear on the new nodes, and the order is now strictly ring by ring. Checked note (2): _depth (TreeLayout.rings) and the ring count (TreeLayout.onion, built from rings) agree, and lines/knots take their target node's depth (a knot's lines -> the all-of node).
TEST (tests/test_tree_screen.gd): steps real switches park(7 rings) -> start(6) -> park -> zoo(4) -> park at 60 fps. After the build, every dot's alpha must equal onion_alpha(its ring, t-half), must never drop, and no deeper ring may be ahead of a shallower one. Every switch must end with all nodes at 1.0. On the old code this fails 4 ways (e.g. 'start -> park: park_theme (ring 4) alpha 1.00 off its ring's time'), and it passes with the fix.
OLD SAVES: ParkTree.migrated and its tests are gone. A save with no 'tree' key gets ParkTree.new() (save_game.gd, test_tree_feed). That left ParkLevel.cap/BASE and the cap keys in ParkLevel.UNLOCKS with no reader, so I removed them too (UNLOCKS keeps fences/animals for opens_at). CHANGELOG line now says parks saved before the tree start it fresh.
DEMO: show_tree.gd has a new SWITCH=1 that cycles Zoo -> Your park -> A fresh start every 3 s.
./gd check: all ok. Frame: mean 0.84 ms, worst 1.01 ms (show_tree)
SHOTS looked at: SWITCH=1 at 4 s (Your park mid-appear: hub and inner rings solid, outer rings still faded, all in ring order) and the default Zoo still (unchanged).
NOT VERIFIED: how the switch feels live in a window (only the stepped alphas and one still).
GUESSES: none new.
Demo: SWITCH=1 ./gd demo res://tests/show_tree.gd (chapters switch every 3 s: watch each new chapter come in ring by ring from the centre)

> **review note 2026-11-30 (reviewer):** Owner APPROVED (switch appear is good). `./tix approve TREE2` aborted: untracked
> scripts/tree_node_view.gd.uid, tests/show_tree_nodes.gd.uid, tests/spike_frame.gd.uid, tests/test_tree_node_view.gd.uid in the
> main checkout would be overwritten by the branch's tracked copies. Remove those four, then rerun `./tix approve TREE2`.
> Already done: branch's frame_meter.gd line set to master's (TEST1) so it merges clean; owner's edge draw-in idea is TREE18.
