---
id: PERF
title: The game lags: measure first, then fix the biggest cost
status: doing
deps: 
area: core
parent: 0.7
human: false
owner: worker-PERF
since: 2026-11-27T18:04:14
---
## Goal
The owner reports lag "for no reason". Don't guess: measure. Write `tests/bench_frame.gd` (not a test_*, so check stays fast)
that loads a busy park (the full seed plus bought plots, ~60 guests, a few habitats with animals) and times a sim step and a
frame's `_process`/`_draw` work per system (ZooView, WalkerView, AnimalViews, PinView, HUD, InfoCard). Suspects to check, not
assume: ZooView._process touches every view every frame (setters call queue_redraw, so everything redraws each frame);
`Buildings.get_def` loops all themes per call; `ParkSim.charm` hashes litter keys per call. Fix the top one or two, measure again.
## Acceptance
Handoff lists the numbers before and after per system. Tests still pass (`./gd check`). CHANGELOG Fixed line if it got faster.
