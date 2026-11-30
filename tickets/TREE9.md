---
id: TREE9
title: Star map canvas: night sky, pulsing stars, rare constellations, drag and zoom
status: done
deps: 
area: ui
parent: 0.8
human: false
owner: worker-TREE9
since: 2026-11-30T10:57:27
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

> **review 2026-11-30T01:28:35:** Built scripts/star_map.gd (StarMap, a Node2D): night sky plus pan/zoom space. Contract: content (Node2D, moves and zooms with the sky), bounds (pan clamped to bounds + MARGIN 200), zoom 0.5-2, pan (the map point at the screen centre), center_on(p, animate), screen_to_map/map_to_screen, keep_clear + keep_clear_radius (90), and a clicked(map_pos) signal for presses that moved less than 6 px. Input: left drag pans; wheel, pinch and two-finger swipe reuse IsoCamera.input_action (same feel as the park), and zoom keeps the point under the cursor; Home or a double click recentres on (0,0). Sky: new Palette DEEP_NIGHT, NIGHT (a soft glow around the centre), STAR, STAR_LINE. Seeded stars in 3 sizes, about 10% pulsing over 4-8 s. Every 20-40 s a constellation of 4-7 brighter stars forms in the current view: hops of about 110 px, no sharp turning back, every star and line at least the radius from keep_clear. It is lit for 4 s (1 s fade in, 2 s hold, 1 s fade out). If none fits, it tries again after 2 s. Also tests/test_star_map.gd and tests/show_star_map.gd. ./gd check: all 52 ok. Shot shots/TREE9.png (3 s): night-blue sky, scattered stars, placeholder nodes (butter centre, sky-blue rings), and one faint cool 5-star constellation on the right, clear of the nodes. Not verifiable: drag, pinch and trackpad feel, double click, Home key. Guesses: StarMap assumes it sits at the screen origin (its local space = viewport space). Stars cover bounds + 1400 px (enough at 0.5x on a 1280 px view; a ponytail note says so). No CHANGELOG line, since nothing in the game uses it yet. The demo shortens the constellation wait to 5 s and stops drifting on any press. Demo: ./gd demo res://tests/show_star_map.gd (sky drifts and breathes in zoom; a constellation fades in and out about every 5 s; press anything to take over with drag, wheel, Home)

> **todo 2026-11-30T10:38:50:** Owner: looks and feels good (constellation brightness is right, keep it), but the demo is super laggy - fix the lag. Cause: _process calls _sky.queue_redraw() every frame, which redraws all ~7400 stars (bounds + MARGIN + SKY_PAD at 1/2600 px²) plus 30 stacked glow circles up to r=1100 (heavy overdraw, worse at zoom 2). Fix: split the sky into a static layer drawn once (glow + non-pulsing stars; redraw only when bounds/seed change, never per frame) and a small live layer redrawn per frame with just the ~10% pulsing stars and the constellation. Pan/zoom moves world's transform only, so it needs no redraw. Optionally cut overdraw: fewer glow rings, or one radial gradient. Handoff: report frame time from the demo before/after (Performance TIME_PROCESS mean and worst over ~5 s, at zoom 1 and 2) and the per-frame draw-call/primitive count. No visible change to the look.

> **review 2026-11-30T10:46:42:** Lag fix. The sky is no longer redrawn every frame. scripts/star_map.gd: the glow and the still stars are baked once into two ArrayMeshes (vertex colours, one draw call each) on _sky, which is rebuilt only when bounds or the seed change. Pan and zoom only move world. Pulsing stars are split into 12 groups, each one cached mesh, and per frame only the group's modulate.a changes (same 0.55-1.0 breath, 4-8 s). _live redraws just the constellation, and only while it is lit. Glow: 30 stacked discs replaced by one ring mesh on the same alpha curve (no overdraw). Stars are drawn as 6/8/10-sided fans (2-5 px dots). Measured with the demo at fixed zoom, about 180 frames each. Headless, so pure CPU, which is the lag that was reported: TIME_PROCESS mean/worst at zoom 1 went from 18.4/26.9 ms to 0.15/0.20 ms; at zoom 2 from 18.9/24.0 ms to 2.1/2.8 ms (that window included a constellation being lit and redrawn). Per frame on xvfb/opengl3: draw calls went from 7472 to 26, primitives from 478146 to 55334. Software GL total there went from about 240 ms to about 30-35 ms, but llvmpipe rasterises on the CPU and an empty scene already costs 5 ms, so the real GPU cost is lower and I could not measure it. ./gd check: all ok. I added one check that the stars bake into one triangle mesh. Shot shots/TREE9.png (3 s) looks the same as before: night glow, stars, sky-blue placeholder nodes, and a faint 4-star constellation lower left. Guesses: pulsing stars share 12 rhythms instead of each star having its own. They are scattered, so it should not be noticeable; the per-star phase and speed fields are gone. Not verifiable: smoothness on a real GPU and window, and drag/pinch feel.
Demo: ./gd demo res://tests/show_star_map.gd (should now drift smoothly; zoom in with the wheel to 2x and check it stays smooth; stars still breathe, a constellation about every 5 s)
