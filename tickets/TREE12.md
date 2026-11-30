---
id: TREE12
title: Scroll reveal: the tree's open/close animation (spring rise, rollers part)
status: doing
deps: 
area: motion
parent: 0.8
human: false
owner: worker-TREE12
since: 2026-11-30T01:16:15
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. → "Opening and closing: a scroll". New scripts/scroll_reveal.gd (ScrollReveal, a CanvasLayer or Control) that opens
and closes over any content (a Callable or a child Control), independent of the tree.
## Contract
- `open()`, `close()`, signals `opened`, `closed`. Inside: a parchment sheet between two vertical rollers (Palette
  colours, squircle ends, soft shading as in the shape language). The content shows only between the rollers (clip).
- Pure timing: `static func at(t: float, opening: bool) -> Dictionary` {y (the scroll centre's height, from the bottom
  centre to the screen centre with a small spring overshoot), gap (0..1, how far the rollers are apart)}. The rollers start
  parting at the top of the overshoot and keep going while it settles. Closing reverses it.
- `inner_edges() -> Vector2` (x of the left roller's inner edge, x of the right one's) for the hero card later (TREE13).
- Ribbons: `set_tabs(labels: Array, crowned: Array, current: int)` draws chapter ribbons hanging off the left roller,
  stacked bottom-up, and `tab_at(p) -> int`. Clicking a ribbon emits `tab_pressed(i)`. Crowned = grey with a small crown.
## Acceptance
Tests: at() starts at the bottom, overshoots then settles at the centre, gap is 0 until the overshoot peak and 1 at the
end, close mirrors open, tab_at hits. Demo tests/show_scroll.gd: it opens over a placeholder night sky, holds, and closes,
in a loop, with 3 ribbons (one crowned). Shots mid-rise, at the overshoot and open (shots/TREE12*.png). ./gd check ok.
Not verifiable: the spring feel; name your timings (Default: rise 0.45 s, part 0.6 s).
