---
id: TF7
title: Claiming a node sends a playful star: it grows, then flies a smooth curvy path with turns or a loop, spinning, into the ✦
status: todo
deps: TF2
area: ui
parent: tree
human: false
owner: 
since: 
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
