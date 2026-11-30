---
id: TREE12
title: Scroll reveal: the tree's open/close animation (spring rise, rollers part)
status: done
deps: 
area: motion
parent: 0.8
human: false
owner: worker-TREE12
since: 2026-11-30T12:21:16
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

> **review 2026-11-30T01:22:31:** Built scripts/scroll_reveal.gd (ScrollReveal, a full-rect Control): ScrollReveal.new(content_control), open()/close() (also reverse from mid-way), signals opened/closed/tab_pressed(i), static at(t, opening) -> {y, gap}, inner_edges() -> Vector2, set_tabs(labels, crowned, current), tab_at(p). Content sits in a clip Control between the rollers' inner edges and stays fixed while the rollers uncover it. Parchment (SAND) with darker curl bands at the rollers, WOOD rollers with squircle knobs, soft drop shadow, swallowtail ribbons off the left roller stacked bottom-up (CLAY/SKY/MOSS/BUTTER; crowned = STONE with a small crown; the current one hangs out 16 px further). Added Palette.NIGHT (soft dusk blue) for the placeholder sky. Merged master first (the spec lives there).
Files: scripts/scroll_reveal.gd, scripts/palette.gd (+NIGHT), tests/test_scroll.gd, tests/show_scroll.gd.
./gd check: all 52 ok (test_scroll: starts at the bottom closed, overshoot peak at 0.45 s with gap 0, gap 0 before the peak, highest point = peak, settles at y=1 gap=1, close mirrors open, ribbons 0 and 1 hit, sheet is not a tab, click emits tab_pressed, close ends hidden + closed).
Shots (SCROLL_T=<s> ./gd shot ... res://tests/show_scroll.gd): shots/TREE12-rise.png (0.2 s, closed scroll on its way up), -peak.png (0.45 s, top of the overshoot, rollers together), -part.png (0.7 s, rollers half apart, night sky between), -open.png (1.05 s, fully open, ribbons Festival/Zoo/crowned Neutral on the left). Everything stays on screen at 1280x720.
Timings (guesses, constants at the top of scroll_reveal.gd): rise 0.45 s (ease-out cubic to 5% past the centre), part 0.6 s (sine ease) while the spring settles with one small undershoot. Overshoot 5% of the rise distance (8% clipped the top knobs at 720p). Sheet 62% x 76% of the screen.
Guesses: content is a child Control (not a Callable); ribbons are always attached to the roller, also while closed; the scroll starts just below the screen. Not verifiable: the spring feel. No CHANGELOG line: nothing in the game opens the scroll yet (TREE wiring will).
Demo: ./gd demo res://tests/show_scroll.gd (the scroll rises, overshoots, parts over a night sky, holds 1.5 s, closes, loops; click a ribbon to make it current)

> **todo 2026-11-30T10:30:50:** Owner: 'Kind of slow, the ribbons could be in the inside rolling out as well, and the margins with the main screen could be tighter. Can you not make everything a squircle xD The bars from the scrolls could have been different.' Notes: (1) Faster: try rise ~0.3 s, part ~0.4 s, keep the overshoot at the peak; name the new numbers. (2) Ribbons start hidden inside the left roller and unroll outwards as the rollers part (their length follows gap), and roll back in on close; tab_at only hits the visible part. (3) Bigger sheet, less screen margin: e.g. ~80% x 86% (check the knobs and the overshoot still fit at 1280x720). (4) Rollers: not squircles. Draw a wooden cylinder: a straight shaft with a lengthwise highlight/shade, and turned end knobs (round/finial caps wider than the shaft), as one clear silhouette per roller (see Shape language: draw the real thing). Fresh shots rise/peak/part/open.

> **review 2026-11-30T10:38:40:** Second pass on the owner's notes (scripts/scroll_reveal.gd, tests/test_scroll.gd):
(1) Faster: rise 0.3 s (was 0.45), part 0.4 s (was 0.6). The overshoot peak is still where the rollers start to part. Overshoot is now 3% of the rise distance (was 5%) so the taller sheet's finials stay on screen at the peak.
(2) Ribbons start rolled up inside the left roller. Their visible length is gap x 96 px (+12 px for the current one), so they unroll as the rollers part and roll back in on close. Labels fade in over the last quarter of the gap. tab_at only hits the visible part. New tests: closed = no hit; half open, left of the visible end = no hit.
(3) Sheet is 76% x 84% (was 62% x 76%). It isn't the suggested 80% wide because the ribbons need about 125 px left of the roller at 1280 px. At 80% they'd run off the left edge.
(4) Rollers are no longer squircles. Each is one wooden silhouette: a straight shaft with a light stripe and a shaded right third, a collar wider than the shaft with a darker underside, a short neck and a ball finial with a glint.
./gd check: all ok.
Shots (SCROLL_T=t ./gd shot ... 1 res://tests/show_scroll.gd): TREE12-rise (0.15 s, rising, top finials ~100 px from the top), -peak (0.3 s, top of the overshoot, finials at ~8 px, still on screen), -part (0.45 s, rollers half apart, ribbons partly out without labels), -open (0.75 s, full sheet from x 115 to 1165, ribbons Festival/Zoo/crowned Neutral fully out, Zoo is current).
Guesses: the 3% overshoot, the label fade, the turned-end proportions. Can't verify: the spring feel at the new speed.
Demo: ./gd demo res://tests/show_scroll.gd (faster rise and part, the ribbons unrolling from the left roller, the turned wooden rollers; it loops, and you can click a ribbon)

> **todo 2026-11-30T10:51:11:** Owner: 'Can you make the ribbons inside the scroll?' Speed (rise 0.3 s, part 0.4 s, 3% overshoot) and the turned wooden rollers are approved, keep them. Notes: (1) Ribbons hang off the INNER (right) side of the left roller, over the sheet/content, stacked bottom-up as now, and unroll rightwards as the rollers part (length follows gap), rolling back in on close. Root stays wound in the roller. Draw them above the content clip. (2) Nothing sticks out left of the roller any more, so widen the sheet to ~80% x 86% (check the finials and overshoot still fit at 1280x720). (3) tab_at hits only the visible part; update the tests. (4) inner_edges() stays the rollers' inner edges; note in the handoff that ribbons cover the left ~110 px of content (relevant for TREE13). Fresh shots rise/peak/part/open.

> **review 2026-11-30T11:01:24:** Third pass: the ribbons are now inside the scroll (scripts/scroll_reveal.gd, tests/test_scroll.gd). The speed (rise 0.3 s, part 0.4 s, 3% overshoot) and the turned wooden rollers are unchanged.
(1) The ribbons hang off the inner (right) side of the left roller, over the content, stacked bottom-up. They unroll to the right as the rollers part: visible length = gap x 96 px, plus 12 px for the current one. They roll back in on close. The root stays wound inside the roller, and the swallowtail notch is now on the right end. Layering: the parchment and the content clip are child layers with show_behind_parent, so the scroll's own _draw paints the ribbons and rollers on top of the content.
(2) Nothing sticks out left of the roller any more, so the sheet is 80% x 85%. I didn't use 86% because it leaves the top finial about 1 px from the screen edge at the overshoot. At 85% the margin is about 5 px (see the peak shot).
(3) tab_at only hits the visible part. Tests: closed = no hit; half open = the ribbon is partly out, a point just past its end misses and a point just inside hits; open = ribbons 0 and 1 hit, a point past the ribbon end misses, the sheet centre misses; a click emits tab_pressed.
(4) inner_edges() is still the rollers' inner edges. For TREE13: when open, the ribbons cover the left ~110 px of the content (96 px, 108 px for the current one) in its lower part (bottom ~40 px up to ~3 x 40 px).
./gd check: 52 ok, nothing else (run twice).
Shots (SCROLL_T=t ./gd shot shots/TREE12-x.png 1 res://tests/show_scroll.gd): rise 0.15 s; peak 0.3 s (rollers together, finials ~5 px from the top); part 0.45 s (rollers half apart, ribbon stubs out to the right of the left roller over the night sky, no labels yet); open 0.75 s (sheet x 128-1152, ribbons Festival / Zoo (current, longer) / crowned Neutral inside on the lower left, all on screen at 1280x720).
Guesses: sheet height 85% instead of 86%, and the notch on the right end. Not verifiable: the feel.
Demo: ./gd demo res://tests/show_scroll.gd (the ribbons unroll rightwards inside the scroll as it parts and roll back in on close; click one to make it current)

> **Owner decision 2026-11-30:** Approved third pass. Open ribbons cover the left ~110 px of content in its lower part (bottom ~40 px up to ~3 x 40 px); that is fine, TREE13 keeps the hero card clear of it.
