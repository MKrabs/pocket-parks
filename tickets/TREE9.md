---
id: TREE9
title: Star map canvas: night sky, pulsing stars, rare constellations, drag and zoom
status: todo
deps: 
area: ui
parent: 0.8
human: false
owner: 
since: 
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. New scripts/star_map.gd (StarMap, a Node2D-based view): the tree's background and its pan/zoom space. Independent
of the tree logic.
## Contract
- `StarMap.content: Node2D`: anything added there moves and zooms with the sky (the sky is part of the map, no parallax).
- `bounds: Rect2` (set by the caller; the pan is clamped to it plus a margin), `zoom` 0.5–2, `center_on(p: Vector2, animate := true)`,
  `screen_to_map(p) / map_to_screen(p)`.
- Input: left-drag pans; wheel and pinch (InputEventMagnifyGesture) zoom around the cursor; two-finger swipe
  (InputEventPanGesture) pans, same feel as the park camera (see iso_camera.gd, Q1); Home or a double click recentres
  on (0, 0). Drags don't count as clicks (a small threshold), so the tree can use clicks.
- Sky: new Palette colours (night blue, deep night, star white, faint cool line); no Color literals elsewhere. Seeded
  stars of a few sizes; about 10% pulse slowly; every 20–40 s one background constellation (4–7 stars, thin, faint,
  cool lines) fades in for about 4 s and out. Expose `keep_clear: Array[Vector2]` + radius so constellations never
  form near tree nodes.
## Acceptance
Pure funcs tested (tests/test_star_map.gd): the clamp, zoom limits, zoom-around-cursor keeps the point under the cursor,
drag threshold, the seeded star field is deterministic, constellations avoid keep_clear. Demo tests/show_star_map.gd: the
sky with a few placeholder circles in content, auto-panning and zooming so a shot shows it moving. Demo: line in the
handoff. Shot shots/TREE9.png. ./gd check ok. Not verifiable: drag/pinch feel; say so.
