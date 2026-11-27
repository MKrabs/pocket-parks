---
id: TILE1
title: Habitat fences as one continuous structure: joined walls, no clipping
status: todo
deps: 
area: buildings
parent: 0.7
human: false
owner: 
since: 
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
