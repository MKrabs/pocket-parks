---
id: FIX6
title: Janitors bunch up and walk together; 10 janitors don't keep the park clean
status: done
deps: 
area: sim
parent: fixes
human: false
owner: worker-FIX6
since: 2026-11-30T19:05:22
---
## Goal
From the owner's playtest (GATE7 bug 11): after a while all janitors walk together as one group, and with about 10
janitors the park still isn't clean. Find the cause in the sim (likely they all pick the same dirtiest tile / target),
and spread them out.

## Acceptance
- A test in the sim: N janitors in a dirty park end up working different areas, and dirt goes down faster with more
  janitors.
- A show script where you can watch them spread.

## Guesses allowed
How targets are split (nearest dirty tile not already claimed, zones, ...). Pick the simplest that passes.

> **review 2026-11-30T18:37:00:** Cause: in ParkSim._step_staff every idle janitor headed for the nearest litter within reach, and nothing stopped two janitors from taking the same spot. Once they met, they all chose the same next tile, arrived together and worked the same spot at once. The test shows the old code with 10 janitors cleaning exactly as much as 1, all on one tile.
Fix (scripts/park_sim.gd): a janitor walking to litter or working on it holds it as its 'goal'. Other janitors skip spots that are taken and don't start work on a tile someone else is already cleaning. If every spot in reach is taken, a janitor wanders off (as before for litter out of reach), so a crew spreads out. Goals are cleared on new_day and are not saved (they rebuild on the next tick).
Test tests/test_janitors.gd: a 12x12 plaza with litter on every tile, no guests, 60 s. Litter left of 144: 1 janitor 118, 4 janitors 44, 10 janitors 0 (old code: 118/118/118). No two janitors ever work one spot, and after 60 s the 10 janitors stand on at least 9 different tiles.
./gd check: all ok. On the first run show_janitors, show_habitat_card and show_habitat_items went over the frame budget while the machine was busy. Run alone, show_janitors measures the same on the old and new code (2.7 ms), and the clean re-run passed everything.
Screenshot shots/FIX6.png: the start park's paths widened into a small plaza with 10 janitors on separate tiles across it, each at its own litter spot.
Could not verify: how it feels over a long real day with guests (the test runs without guests).
Guesses: claims in the nearest-unclaimed style, not zones. Reach and wander rules are unchanged. The demo widens the start paths by 2 rings to make room.
Tooling: the worktree's ./tix (older) crashes on tickets/BUNDLES.md (KeyError 'id'), so this was submitted with the main checkout's tix.
Changelog: one Fixed line.
Frame: mean 2.77 ms, worst 4.65 ms (show_janitors)
Demo: ./gd demo res://tests/show_janitors.gd (10 janitors fan out over a littered plaza, each to its own spot; the litter comes back whenever the plaza is almost clean)
