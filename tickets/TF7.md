---
id: TF7
title: Claiming a node sends a playful star: it grows, then flies a smooth curvy path with turns or a loop, spinning, into the ✦
status: done
deps: TF2
area: ui
parent: tree
human: false
owner: worker-TF7
since: 2026-12-11T15:44:53
---
## Goal
(Owner, 2026-12-03, the GATE7 "claim should show something like a star") When you claim a node, a star pops out of it,
grows a bit, then flies across the screen on a playful path:
- The path is a chain of cubic Béziers joined smoothly: at every join the tangents line up (G1), so there are no corners,
  only curves.
- Each flight picks at random **0–2 turns** (wide S bends) and **0–1 loops** (a full circle in the path).
- The star spins as it flies, and spins **faster** through turns and loops.
- **Default:** it starts at the claimed node, grows to ~1.4× over ~0.25 s with a little overshoot, flies ~1.2–1.8 s,
  and lands in the ✦ hub, which pops when it arrives (the gets ✦ count goes up then, if the node gives ✦). If the node
  gives no ✦, it still lands in the hub as the claim's "done". It flies above the map in screen space, at the same time
  as the fuse sparks. Drawn as a 5-point rounded star in BUTTER with a soft glow and a short fading trail.

## Acceptance
- The path builder is pure (seed, start, end, screen rect → curve segments) with a test: joins are G1 (the tangents are
  parallel and point the same way), it starts and ends at the given points, the turn and loop counts stay in range, and it
  stays inside the screen.
- The spin rate is a pure function of the local curvature (higher in turns and loops), also tested.
- Tuning consts at the top (durations, growth, spin, trail) for the owner.
- The star is its own small node that redraws while flying (not the tree screen).
- A show script that claims three nodes in a row with different seeds (one straight, one with turns, one with a loop),
  slow enough to watch. Screenshot each mid-flight.
- `./gd check` passes, within the frame budget.

## Guesses allowed
Exact sizes, timing and the trail look. Where the star lands if TF2 has the camera zoomed out (follow the hub).

> **review 2026-12-11T15:40:04:** Built: claiming a node now sends a star into the ✦ hub. It grows to 1.4× over 0.25 s with a little overshoot, then flies 1.2–1.8 s along a curvy path. It spins faster in bends and leaves a short warm trail. When it lands, the hub pops and any ✦ the node gives are added. If the node gives no ✦, the star still flies and lands in the hub.
Files:
- scripts/star_path.gd (StarPath, pure). build(seed, start, end, rect[, turns, loops]) returns a chain of cubic Béziers. All segments are built from waypoint + unit tangent pairs, so every join is G1. A loop is 4 quarter-circle segments. A handle is cut short where it would cross the screen edge, so the curve stays inside the screen. Also: curvature(), spin_rate(k) and sample().
- scripts/claim_star.gd (ClaimStar). A small Node2D in screen px that redraws only itself while flying. Tuning consts are at the top: grow, timing, speed, size, glow, trail.
- scripts/tree_screen.gd. The old Glyph is gone; _play spawns a ClaimStar for every claim. The ✦ a claim spends come off the hub count at once; the ✦ it gives arrive with the star. New var star_seed (-1 = random) so the show script can fix paths.
- tests/test_star_path.gd, tests/show_claim_star.gd, CHANGELOG.md.
Test: 200 seeds. Checks: joins are G1 (dot of unit tangents > 0.999), the path starts and ends at the given points, turns stay in 0–2 and loops in 0–1, all 6 mixes occur, and sampled points stay inside the screen rect (including corner-to-corner flights with 2 turns + 1 loop). Spin: base rate on a straight, rises with curvature, capped; the curvature at the middle of a loop quarter is about 1/r; the loop spins faster than a straight flight.
./gd check: only ok lines.
Screenshots (shots/TF7-2/6/10.png, one mid-flight per claim):
- Level 3: a gentle arc.
- Catch a bad actor: an S turn, with the trail curving behind the star.
- Plot 2: halfway round its loop, the trail curling.
Each shows a butter star with soft glow rings.
Could not verify: how the spin feels in motion, and the hub pop timing (stills only). In stills, a trail faded by alpha looked grey-olive over the navy sky, so the trail is solid BUTTER and fades by thinning instead.
Guesses:
- The star follows the hub if the map moves under it (end offset blended in by flight progress).
- The path's start and end are clamped 24 px inside the sky rect.
- The flight's length sets its time (600 px/s, clamped to 1.2–1.8 s).
- The star shrinks to 0.7× as it lands.
- If the tree closes mid-flight, the star finishes over the park.
Frame: mean 1.35 ms, worst 2.56 ms (show_claim_star)
Demo: ./gd demo res://tests/show_claim_star.gd (three claims 4 s apart: straight arc, two S turns (hub count goes up on landing), a loop; spin speeds up in the bends)
