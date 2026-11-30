---
id: PERF2
title: Catch lag before review: frame-time readout in demos, a draw budget in check, a draw-once rule
status: done
deps: 
area: core
parent: 0.8
human: false
owner: worker-PERF2
since: 2026-11-30T11:58:15
---
## Goal
Owner, 2026-11-30 (TREE9 review): the star map demo was "super laggy" and nothing caught it before review. Make lag show
up on the worker's side, not the owner's. Cause there: every star (~7400 circles) plus 30 full-screen glow circles redrawn
every frame, although almost all of it is still.
Strategies, technical to practical (do 1-3; 4 is a doc line):
1. **Draw budget in `./gd check`:** a `tests/test_frame_budget.gd` (or a flag on show scripts) runs each `tests/show_*.gd`
   headless for ~120 frames and fails if the mean CPU frame time (process + draw, `Performance.TIME_PROCESS`) or the canvas
   draw-command count per frame goes over a budget (start at 4 ms / say 3000 primitives; owner may tune). Headless has no GPU,
   but this lag was CPU-side canvas command building, so it would have failed.
2. **Readout in `./gd demo`:** a small corner overlay (fps, worst frame ms over the last 2 s) on every demo, so the owner and
   the worker see the same number. Off in `./gd shot`.
3. **Handoff line:** workers add `Frame: mean X ms, worst Y ms (show_<x>)` to every handoff with a demo; reviewer flags
   anything over budget before the owner sees it.
4. **Rule in CLAUDE.md (Godot conventions):** "Draw still things once. Never `queue_redraw()` every frame on a node that
   draws more than a few dozen primitives; split moving parts into their own small node."
## Acceptance
Check fails on a deliberately heavy show script and passes on the current ones (name any that fail today, don't fix them
here). Demo overlay visible in `./gd demo`, absent in shots. CLAUDE.md line added. ./gd check ok.

> **review 2026-11-30T10:48:03:** Built 1-4 of the ticket.
- scripts/frame_meter.gd: an autoload (FrameMeter, registered in project.godot) that frees itself unless called with --fps or --budget after --. --budget: headless, 20 warm-up and 120 measured frames, prints FRAME mean X worst Y, then quits. --fps: a small readout at the top centre (fps · worst frame ms over the last 2 s).
- gd: check now also runs every tests/show_*.gd under --budget (4 at a time) and fails if the mean is over FRAME_BUDGET_MS (default 4). An over-budget script gets a second run on its own before it fails, so a busy machine alone doesn't fail it. New ./gd frame <script> prints 'mean worst'. ./gd demo passes --fps. ./gd shot doesn't, so shots have no readout.
- tests/heavy_frame.gd: 8000 circles redrawn every frame, kept outside the show_* glob. tests/test_frame_budget.gd checks that it measures over 4 ms and that show_park stays under 1 ms.
- CLAUDE.md: the draw-once rule under Godot conventions, plus check/demo lines. worker.md: the Frame: handoff line. reviewer.md: flag a missing or over-budget Frame: line first.
Check: ./gd check passes with only ok lines, and each show script prints its own line (e.g. 'ok tests/show_hud.gd frame mean 0.65 ms, worst 0.98 ms'). It took ~96 s, up from ~75 s. With heavy_frame.gd copied in as tests/show_heavy.gd: 'FAIL tests/show_heavy.gd frame mean 11.29 ms over the 4 ms budget', rc=1. Nothing fails today. Heaviest: show_builder_xp ~2 ms (4.95 once under parallel load, 1.9 on its own), show_select 1.4-2.7, show_net 1.1-2.8.
Screenshots: show_hud with --fps has the readout at the top centre, clear of the HUD. My first try top-left overlapped the park card, so I moved it. The plain ./gd shot of show_hud has no readout.
Measurement notes / guesses:
- Not Performance.TIME_PROCESS: it only updates once a second, with that second's max. I time the wall interval between frames instead. Headless, that interval is all CPU (process + draw-command building), because I set OS.low_processor_usage_mode_sleep_usec = 0 (headless otherwise sleeps each frame and caps at 6.9 ms).
- There is no primitive or draw-command budget: headless uses the dummy renderer, so RENDER_TOTAL_* monitors read 0. The ms budget catches the same case (8000 circles = 11 ms).
- In a demo window, 'worst' is the real frame interval including vsync and GPU, so it can be higher than check's CPU number.
Not verified: the readout in a real window on the owner's Mac (I only checked it in an xvfb movie frame, where fps is ~10 from software GL). Not tested against the TREE9 star map, which isn't on this branch.
Frame: n/a (no new show script; the readout is in every demo)
Demo: ./gd demo res://tests/show_hud.gd (readout at the top centre: fps · worst ms over the last 2 s)

> **todo 2026-11-30T11:03:27:** Owner: also limit the worst frame, not only the mean. Notes: add FRAME_WORST_MS (default 16, one 60 fps frame) next to FRAME_BUDGET_MS; ./gd check fails a show script if mean > 4 ms OR worst > 16 ms, with the same solo re-run before failing. Today's highest worst is ~5.5 ms (show_specialty_card), so nothing should fail; the pre-fix TREE9 star map measured mean 13.7 / worst 19.4 and must fail on both. Extend test_frame_budget.gd for the worst limit, update the CLAUDE.md/gd help lines. Readout: owner is fine with it as is (debug only, top centre). Everything else stays.

> **review 2026-11-30T11:10:51:** Added the worst-frame limit the owner asked for. Everything else from the first round is unchanged.
- gd: new FRAME_WORST_MS (default 16) next to FRAME_BUDGET_MS. ./gd check fails a show script if mean > 4 ms OR worst > 16 ms (or nothing was measured). It gets the same solo re-run before it fails. New FAIL line: 'FAIL tests/show_x.gd frame mean M ms, worst W ms (budget: mean 4, worst 16)'. Help text updated.
- tests/spike_frame.gd (new, outside the show_* glob): a still scene that stalls 30 ms once, on measured frame 60. ./gd frame gives mean 0.26, worst 30.19. So it fails on worst alone.
- tests/test_frame_budget.gd: now returns (mean, worst). Checks: heavy mean > 4; spike mean < 4 and worst > 16; show_park mean < 1 and worst < 16.
- CLAUDE.md check line and reviewer.md (flag worst over 16 ms) updated.
Check: ./gd check gives only ok lines. Highest worst on this run: show_goals 6.78 ms, show_got_away 5.27, show_builder_xp 4.71. Nothing fails today. I copied heavy_frame.gd and spike_frame.gd in as show_heavy.gd and show_spike.gd, then removed them again. Result: 'FAIL tests/show_heavy.gd frame mean 10.95 ms, worst 11.18 ms' and 'FAIL tests/show_spike.gd frame mean 0.26 ms, worst 30.20 ms', rc=1.
Not verified: the pre-fix TREE9 star map, which isn't on this branch. At its measured mean 13.7 / worst 19.4 it is over both limits.
Guess: heavy_frame's worst is ~11-25 ms depending on load, so the test asserts the worst limit with the spike fixture, not with heavy.
Frame: n/a (no new show script)
Demo: logic only
