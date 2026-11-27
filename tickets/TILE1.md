---
id: TILE1
title: Habitat fences as one continuous structure: joined walls, no clipping
status: done
deps: 
area: buildings
parent: 0.7
human: false
owner: worker-TILE1
since: 2026-11-27T18:43:43
---
## Goal
From the owner's GATE6 notes: walls are separate pieces that overshoot and overlap; objects clip halfway through the fence; a
tree outside clips under the aviary dome; z order is wrong in places. The owner asks for autotiling / neighbour-bitmasking:
pieces chosen by their neighbours (edge, outer corner, inner corner, face). Do that for habitat fences (all 4 types): each
outline cell gets its piece from a 4-neighbour mask, wall segments meet exactly at corners (inner corners included) with one cap
line, and the pieces are depth-sorted per cell together with buildings, items, animals and trees, so nothing pokes through. The
dome: per-cell dome pieces sorted the same way, or the dome drawn as the frontmost layer of its own cells only; pick one and
say why. Keep the "one clear silhouette" look (docs/design/game.md → Shape language). Keep the mask/pick logic pure so tests reach
it; it's the base for later tileable structures (coaster track, wide cinema hall), but build only fences now.
## Acceptance
Tests: the mask → piece table for a rectangle, an L and a U. Shots: an L wall habitat with an inner corner; an aviary next to a
tree and a building in front and behind; a glass habitat with an item at the edge. `./gd check` ok. CHANGELOG Fixed line.

> **review 2026-11-27T18:23:32:** Built: scripts/fence_tiles.gd (pure FenceTiles: 4-neighbour mask -> piece table post/end/corridor/edge/outer_corner/face, plus inner_corner from diagonals; per-cell wall footprints cut so pieces meet exactly, no overlap, rounded outer corners; one post per outline corner). habitat_view.gd draws per-cell 'back' (-x/-y sides) and 'front' (+x/+y) pieces from it for fence/glass/wall/net/hedge (wall gets a darker base course; glass keeps one stone cap line); floor corners round under rounded walls. zoo_view.gd: back piece z=2d added before items/animals, front piece and dome piece z=2(d+1) added after, so items/animals sit between their cell's back and front fence. Dome: per-cell shell pieces (front-facing triangles of a superellipse dome per rectangle, opacity up at grazing angles for a silhouette, net arcs along inner cell edges), sorted like everything else. Chose per-cell over 'frontmost layer of its cells' because that needs clipping and still mis-sorts against trees beside it; per-cell sorts exactly at cell granularity. Tests: tests/test_fence_tiles.gd (piece tables for rectangle, L, U; band coverage: no overlap, no gaps, one post per corner; at two thicknesses). ./gd check: 43 ok, no failures. Shots via tests/show_fences.gd (SHOT=wall|aviary|glass): L wall joins cleanly with inner corner and rounded outer corners; aviary with trees behind seen through the dome, tree/snack cart in front drawn over it; glass with rocks on the front edge behind the glass and a tree on the back edge in front of the back pane. Also checked show_shapes, show_construction, main: fine. Not verified: animals walking along edges in motion (moving z), mouse feel, perf with many cells (2-3 nodes per habitat cell now; PERF ticket may care). Guesses: wall thickness 0.18, glass footing 0.1, hedge 0.16; the old per-rect _dome highlight arc and wood ring are gone for habitats (net footing band remains); building wreck dome code untouched.
