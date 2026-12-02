---
id: TF2
title: Claim effects off screen: the tree map zooms out to follow them, then settles back
status: doing
deps: 
area: ui
parent: tree
human: false
owner: worker-TF2
since: 2026-12-03T00:25:13
---
## Goal
From GATE7 → Tree feel: when a claim's fuse sparks and newly opened nodes land outside the view, the camera should zoom
out to follow them, like the map unlock in a platformer world map, then return.
1. On claim, work out the rect of everything the animation touches (the claimed node, the fuses, the children that open
   or appear). If it doesn't fit the view, zoom out and pan just enough to show it (respect the 0.5× zoom floor), play
   the animation, then ease back to the previous view.
2. If it all fits, the camera doesn't move.
3. Queued claims (made outside the tree, played when it opens) follow the same rule.

## Acceptance
- The "does it fit / what view shows it" maths is a pure function with a test.
- A show script that claims a node whose children sit off screen. Screenshot before, at the widest point, and after.
- `./gd check` passes.

## Guesses allowed
Margins, the timing of the zoom against the fuse, whether a node card closes first.
