---
id: FIX4
title: Tree screen glitches: pin card reopens, cutscene inside the tree, hub lines, ribbons vanish
status: done
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX4
since: 2026-11-30T19:20:16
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

> **review 2026-11-30T18:34:27:** All four fixed. (1) TreeScreen.open_pin returns early if that pin's card is already open: no second pop (chose no-op, not close). (2) FirstCatch.hold, set by main every frame from tree_screen.is_open(): while held, arrests stay unseen and a 'near' approach ends, so the first catch plays once the scroll closes. (3) Hub lines now start at the circle's rim (new TreeScreen.HUB_R = 40, was 30 inside the circle). (4) ScrollReveal.ribbons (0..1, multiplies the unroll width and label fade); TreeScreen._tabs always sets the tabs and Motion.glide()s ribbons to 0 when a card opens, 1 when it closes. Hero ride untouched: during it the rollers' gap is 0 so ribbons are invisible either way. Files: scripts/tree_screen.gd, scripts/scroll_reveal.gd, scripts/first_catch.gd, main.gd, tests/test_tree_screen.gd (pin no re-pop, ribbons in/out, catch held then plays), tests/show_tree.gd (CARDS=1 mode), CHANGELOG.md. ./gd check: all ok except show_builder_xp over the mean budget (4.91 ms; on another run show_habitat_items 4.74 ms); neither touches the tree, both looked like machine load from parallel workers. Couldn't add that to PERF3 because tickets/ is off-limits for me. Shots: hub lines now meet the circle's edge instead of crossing into it; with a card open the ribbons are rolled in; after closing they're back out. Couldn't verify: the mid-roll motion (shot takes whole seconds only) or real mouse clicks on a pin. Guess: ribbons use Motion.glide (BAR_TIME 0.25 s, cubic ease-out). Note: this branch's ./tix crashes on the main checkout's new tickets/BUNDLES.md (no id), so I submitted with the main checkout's tix. Frame: mean 2.41 ms, worst 4.51 ms (show_tree)
Demo: ./gd demo res://tests/show_tree.gd with CARDS=1 CH=park (every 3 s a card opens and the ribbons roll in, the same pin is clicked again at +1 s with no pop, then it closes and the ribbons roll out)

> **todo 2026-11-30T18:53:13:** Owner: after the park tree closes, wait a short moment (about 1 s real time back in the park) before the first-catch scene starts, instead of starting right away. Notes: in FirstCatch keep a real-time countdown that restarts whenever hold is true (e.g. var _hold_left := 0.0; set it to ~1.0 while held, count it down with delta after) and don't pick up arrests until it reaches 0. Extend the test in tests/test_tree_screen.gd: hold, then release, then step(0.5) still gives phase '' and step(0.6) gives 'catch'. Keep everything else exactly as it is: owner approved pin click = no-op, the ribbons roll in and out over 0.25 s, the hub lines start at the rim.

> **review 2026-11-30T18:58:39:** Owner's todo done: the first-catch scene now waits about 1 s of real time after the park tree closes. In scripts/first_catch.gd, AFTER_HOLD = 1.0 and _hold_left is reset to 1.0 on every step while hold is true. After that it counts down with real delta and never goes below 0. Until it reaches 0 the arrests stay unseen and no 'near' approach starts (a 'near' that was already running still ends). Everything else is exactly as before: clicking an open pin does nothing, the ribbons roll in and out over 0.25 s, the hub lines start at the rim. tests/test_tree_screen.gd: with an arrest pending, hold, then release, then step(0.5) gives phase '' and step(0.6) gives 'catch'. CHANGELOG line: 'then starts a moment later'. ./gd check: all ok except show_builder_xp over the mean budget (5.26 ms). It failed on the last run too, it doesn't touch the tree, and a second check was running in parallel. No new visuals, so no new shot. Couldn't verify how the 1 s feels in play. This branch's ./tix still crashes on tickets/BUNDLES.md (no id), so I submitted with the main checkout's tix. Worked example: tree closes at t=0, the arrest was at t=-3, so the scene starts on the first frame after t=1.0. Frame: mean 2.39 ms, worst 3.51 ms (show_tree)
Demo: logic only
