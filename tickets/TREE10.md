---
id: TREE10
title: Tree node look: kinds x states, requirement dots, lock, fuses, knots, icon combos (static)
status: done
deps: TREE9
area: ui
parent: 0.8
human: false
owner: worker-TREE10
since: 2026-11-30T11:50:51
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. → "Look of a node". New scripts/tree_node_view.gd (TreeNodeView, static draw funcs on a CanvasItem). Static drawing
only; the motion is TREE11. Independent of TREE7: take plain values.
## Contract
- `TreeNodeView.draw_node(ci: CanvasItem, at: Vector2, kind: String ("do" round | "buy" squircle), state: String
  ("hidden"|"locked"|"open"|"claimable"|"claimed"), icon: String, badge: String, done: int, total: int, t: float)`.
  `t` = time, for the claimable pulse and sparkle. Rim dots for total ≤ 3, a "done/total" chip for total ≥ 4.
- `draw_edge(ci, a: Vector2, b: Vector2, lit: bool)`: lit = solid warm line, unlit = dotted fuse cord.
- `draw_knot(ci, at, lit: bool)`: the join just before an "all of" node.
- `ICONS`: a glyph per id, drawn with polygons and lines (no image assets): building, level_up, shed, specialty, plot,
  coin, xp, point (✦), paw, ribbon (chapter), hammer, path, heart, shield, footprints, gate, tree, fountain. Badges: up,
  plus, small building, number. Big glyph = what you get, small badge = how.
- Must read on a night sky (TREE9's palette colours; add them to Palette if TREE9 hasn't, same names if you can guess,
  and name the guess). Every state differs by shape/fill/light, not colour alone.
## Acceptance
Demo tests/show_tree_nodes.gd: a grid on the night sky with every kind × state, the dots vs. the chip, edges lit and
unlit, a knot, and every icon with a badge. Shot shots/TREE10.png; check that a hidden node reads as faint but
still there, and that claimable stands out most. Tests: the dot/chip rule and the dot positions on the rim.
./gd check ok. Handoff: one line per state on why it looks that way.

> **review 2026-11-30T01:21:57:** Built scripts/tree_node_view.gd (TreeNodeView): static draw_node / draw_edge / draw_knot / draw_icon, ICONS (18 glyphs from polygons and lines), BADGES (up, plus, building, or any number), uses_dots() and dot_positions(). Also Palette NIGHT, NIGHT_DEEP, STAR, STAR_LINE (TREE9 isn't done yet; I guessed these names from its contract, so TREE9 should reuse them). tests/test_tree_node_view.gd covers the rule (≤3 dots, ≥4 chip) and checks that the dots sit on the rim: exactly on the circle for 'do', on the n=4 superellipse for 'buy', across the bottom, centred and symmetric. ./gd check: every line ok.
Screenshot shots/TREE10.png: kind × state rows, 1/2/3 dots and a 3/6 chip, a lit all-of join (two claimed parents, lit knot, claimable child) and a half-lit one (unlit knot, fuse cord, locked child), and all 18 icons, each with a badge.
Why each state looks the way it does:
- hidden: just a small faint icon at 40% alpha on a barely-there disc. No rim, no badge, no lines. It reads as a star not yet joined.
- locked: a dim filled body with a thin cool outline and a muted icon. The lock sits where the dots would be, so the node reads as 'shut' by shape, not by colour.
- open: hollow (deep-night fill) with a bright lit outline and a soft glow. Empty dots are rings and met dots are filled butter, so progress shows by fill.
- claimable: solid butter fill with a white rim and a breathing 3-ring halo, scaled 5% on a 1.6 s pulse, plus two twinkling sparkles. It is the only animated state and the brightest thing on screen.
- claimed: solid, calm sand fill with a soft outline and one still glint. Warm like claimable, but with no halo or motion.
Guesses: node radius 26 px. Dots sit around the bottom of the rim, the badge at the upper right, the lock at the bottom centre. A claimable node shows all its dots filled; a claimed one shows none. Lit edges are butter with a faint glow; unlit fuses are STAR_LINE dots every 8 px. Edges run centre to centre, so the caller draws nodes over them.
Not verified: how it reads at 0.5× zoom, and on TREE9's real star field, which doesn't exist yet. The fountain and footprints glyphs are the weakest of the icons; the owner should judge them.
Demo: ./gd demo res://tests/show_tree_nodes.gd (the claimable nodes breathe and sparkle; the rest stay still)

> **todo 2026-11-30T10:25:38:** Owner: states look right (claimable vs claimed is fine, keep). Redraw three icons: fountain, shed (the hard hat reads as a bell/cloche), and tree. Palette: TREE9 merges first and owns the night colours. Drop your palette.gd additions, rebase on master, and use TREE9's names and values (DEEP_NIGHT instead of NIGHT_DEEP, plus NIGHT, STAR, STAR_LINE). Re-shoot shots/TREE10.png on the new colours and check that hidden still reads and claimable still stands out. Nit: _badge's default Color(0,0,0,0) is a Color literal outside palette.gd; use Color(Palette.INK, 0) or a bool. deps: TREE9 added so this waits for it.

> **review 2026-11-30T11:06:04:** Rework done. Rebased on master (TREE9). My palette.gd additions are gone and the code uses TREE9's names: NIGHT_DEEP became DEEP_NIGHT, and NIGHT, STAR, STAR_LINE come from TREE9. The diff vs master is only scripts/tree_node_view.gd, tests/show_tree_nodes.gd and tests/test_tree_node_view.gd.
Redrawn icons:
- shed: a garden shed with a one-slope roof overhanging both walls and a darker door. Nothing like a hat or bell now, and different from 'building', which has a gable roof.
- tree: a crown of four soft round lobes on a trunk that flares at the root.
- fountain: a wide basin, a stem, a small upper bowl, a tall jet and two pairs of thrown drops.
Nit fixed: _badge's default ring is now Color(Palette.INK, 0).
The demo now draws the board on TREE9's real StarMap sky (glow and stars), with constellations turned off so they don't cross the board.
./gd check: every line ok.
shots/TREE10.png on the new colours: hidden is still faint but visible as a small icon on a barely-there disc. Claimable (butter fill, halo, sparkles) is still the brightest thing on screen. Locked, open and claimed are unchanged and read as before. I zoomed in on the three new icons and checked them.
States, unchanged since you approved them: hidden = faint small icon, no rim. locked = dim fill, cool outline, lock. open = hollow with a bright outline, dots as rings/filled. claimable = solid butter, breathing halo, sparkles. claimed = calm sand, no motion.
Guesses: the exact proportions of the three new glyphs. The door uses Palette.shade(col, 0.45).
Not verified: how it reads at 0.5x zoom.
Demo: ./gd demo res://tests/show_tree_nodes.gd (bottom right: shed, tree, fountain; the claimable nodes breathe)
