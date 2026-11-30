---
id: TREE10
title: Tree node look: kinds x states, requirement dots, lock, fuses, knots, icon combos (static)
status: doing
deps: 
area: ui
parent: 0.8
human: false
owner: worker-TREE10
since: 2026-11-30T01:16:13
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
