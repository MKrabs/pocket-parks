---
id: PERF
title: The game lags: measure first, then fix the biggest cost
status: done
deps: 
area: core
parent: 0.7
human: false
owner: worker-PERF
since: 2026-11-27T18:43:42
---
## Goal
The owner reports lag "for no reason". Don't guess: measure. Write `tests/bench_frame.gd` (not a test_*, so check stays fast)
that loads a busy park (the full seed plus bought plots, ~60 guests, a few habitats with animals) and times a sim step and a
frame's `_process`/`_draw` work per system (ZooView, WalkerView, AnimalViews, PinView, HUD, InfoCard). Suspects to check, not
assume: ZooView._process touches every view every frame (setters call queue_redraw, so everything redraws each frame);
`Buildings.get_def` loops all themes per call; `ParkSim.charm` hashes litter keys per call. Fix the top one or two, measure again.
## Acceptance
Handoff lists the numbers before and after per system. Tests still pass (`./gd check`). CHANGELOG Fixed line if it got faster.

> **review 2026-11-27T18:12:01:** Measured with new tests/bench_frame.gd (run: $GODOT --headless --path . -s res://tests/bench_frame.gd). Busy park: seed + 8 bought plots, 2 crossing paths, 4 habitats x3 animals, ~46-60 guests, janitor+guard. Times each script's _process by hand, and each draw from the gap between draw signals (headless, so this is CPU only, not GPU).
BIGGEST COST, not among the suspects: Net.announce (LAN discovery, every 2 s) froze the main thread for 0.5-1.9 s. Godot's put_packet keeps retrying while the socket buffer is full, and directed broadcasts into network interfaces with no carrier (idle Docker bridges here, 13 of them) fill it. That is the periodic lag 'for no reason'.
Fix 1 (scripts/net.gd): announce sends from a WorkerThreadPool task on its own socket (_out). It skips while the last one is still sending and waits for it in _exit_tree.
Fix 2 (scripts/buildings.gd): get_def/family were linear scans over every theme. They now use flat dicts built once in themes(). This made ParkSim charm rebuilds about 4x cheaper.
BEFORE -> AFTER (run 1 / run 2):
Net _process: mean 6.24/1.68 ms -> 0.03 ms; worst frame 1863/494 ms -> 0.46/0.37 ms.
charm rebuild (all paths, happens on every litter/wreck change): 4.9/4.4 ms -> 1.27/1.23 ms.
Main (sim steps) worst frame 8.2/6.6 ms -> 3.5/3.4 ms; sim step mean ~0.32 -> ~0.29 ms.
BuildBar _process 0.27 -> 0.17 ms. Whole frame (wall) 11.9/7.2 ms -> 5.9/5.9 ms.
Unchanged (ms/frame, process+draw): WalkerView 0.09+1.1-1.3 (40 row layers redraw every frame), Hud 0.05+0.3, ZooView 0.2+0, PinView 0.2+0, AnimalView 0.03+0.2, InfoCard 0.04+0.
Suspects checked: ZooView does NOT redraw buildings every frame (the setters skip unchanged values: 0 BuildingView redraws/frame). ParkSim.charm hashing per call is negligible next to the rebuild.
./gd check: all ok. Screenshot shots/PERF.png: the main scene renders as before (nothing visual changed). CHANGELOG Fixed line added.
Not verified: the owner's machine (macOS?). The freeze needs interfaces with no carrier, so it may not be the owner's lag. If it still lags there, run bench_frame.gd on that machine. Guess: WalkerView's per-frame draw of 40 layers is the next candidate (redraw only the rows that changed), not done.
