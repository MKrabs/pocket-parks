extends SceneTree
# Showcase: tree nodes on the night sky (the real StarMap). Rows = kind (round "do", squircle "buy") x the five states, dots vs. chip,
# edges lit and unlit, an "all of" knot each way, every icon with a badge, and each state plain next to selected (red
# halo + ring, TF8). Claimable pulses.
# ./gd shot shots/TREE10.png 1 res://tests/show_tree_nodes.gd

const STATES := ["hidden", "locked", "open", "claimable", "claimed"]
const SEL_STATES := ["locked", "open", "claimable", "claimed"]
const SEL_X := 580.0  # the selected row: pairs (plain, selected) SEL_PAIR apart, one pair per SEL_STEP
const SEL_Y := 360.0
const SEL_STEP := 170.0
const SEL_PAIR := 78.0

class Pulse extends Node2D:  # the claimable nodes, the only ones that move: redrawn every frame
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		for k in 2:
			TreeNodeView.draw_node(self, Vector2(390, 100 + k * 100), ["do", "buy"][k], "claimable", ["heart", "level_up"][k],
				["", "building"][k], 0, 3, t)
		TreeNodeView.draw_node(self, Vector2(830, 160), "buy", "claimable", "paw", "2", 2, 2, t)
		for s in 2:  # the selected row's claimable pair
			TreeNodeView.draw_node(self, Vector2(SEL_X + 2 * SEL_STEP + s * SEL_PAIR, SEL_Y), "do", "claimable", "heart",
				"", 0, 3, t, true, Vector2i.ZERO, float(s))

class Board extends Node2D:  # everything still, drawn once
	var t := 0.0

	func _ready() -> void:
		add_child(Pulse.new())

	func _draw() -> void:
		_label("hidden · locked · open · claimable · claimed", Vector2(60, 34))
		for k in 2:
			var kind: String = ["do", "buy"][k]
			for i in STATES.size():
				if STATES[i] == "claimable":
					continue
				var at := Vector2(90 + i * 100, 100 + k * 100)
				var done := 1 if STATES[i] == "open" else 0
				TreeNodeView.draw_node(self, at, kind, STATES[i], ["heart", "level_up"][k], ["", "building"][k], done, 3, t)
		# dots 1..3 vs. the chip
		_label("needs: 1 · 2 · 3 dots, then a chip", Vector2(60, 284))
		for i in 4:
			var at := Vector2(90 + i * 100, 340)
			var total: int = [1, 2, 3, 6][i]
			TreeNodeView.draw_node(self, at, ["do", "buy"][i % 2], "open", ["shield", "plot", "path", "footprints"][i],
				["", "plus", "", ""][i], mini(i, total), total, t)
		# selected (the card is open): each state plain, then selected, right next to it
		_label("selected: locked · open · claimable · claimed (plain | selected)", Vector2(SEL_X - 30, SEL_Y - 56))
		for i in SEL_STATES.size():
			if SEL_STATES[i] == "claimable":
				continue
			for s in 2:
				TreeNodeView.draw_node(self, Vector2(SEL_X + i * SEL_STEP + s * SEL_PAIR, SEL_Y), "do", SEL_STATES[i],
					"heart", "", 1 if SEL_STATES[i] == "open" else 0, 3, t, true, Vector2i.ZERO, float(s))
		# edges and knots: two lit parents into a lit knot, one lit + one unlit into an unlit knot
		_label("lines: lit, fuse, knots", Vector2(620, 34))
		var a1 := Vector2(640, 100); var a2 := Vector2(640, 220); var k1 := Vector2(760, 160); var c1 := Vector2(830, 160)
		TreeNodeView.draw_edge(self, a1, k1, true); TreeNodeView.draw_edge(self, a2, k1, true)
		TreeNodeView.draw_edge(self, k1, c1, true)
		TreeNodeView.draw_knot(self, k1, true)
		TreeNodeView.draw_node(self, a1, "do", "claimed", "coin", "", 0, 0, t)
		TreeNodeView.draw_node(self, a2, "buy", "claimed", "building", "up", 0, 0, t)
		var b1 := Vector2(940, 100); var b2 := Vector2(940, 220); var k2 := Vector2(1060, 160); var c2 := Vector2(1130, 160)
		TreeNodeView.draw_edge(self, b1, k2, true); TreeNodeView.draw_edge(self, b2, k2, false)
		TreeNodeView.draw_edge(self, k2, c2, false)
		TreeNodeView.draw_knot(self, k2, false)
		TreeNodeView.draw_node(self, b1, "do", "claimed", "xp", "", 0, 0, t)
		TreeNodeView.draw_node(self, b2, "do", "open", "hammer", "", 1, 2, t)
		TreeNodeView.draw_node(self, c2, "buy", "locked", "tree", "plus", 0, 2, t)
		# every icon, each with a badge
		_label("icons (big = what you get, badge = how)", Vector2(60, 450))
		var badges := TreeNodeView.BADGES + PackedStringArray(["3"])
		for i in TreeNodeView.ICONS.size():
			var at := Vector2(90 + (i % 9) * 125, 510 + (i / 9) * 110)
			TreeNodeView.draw_node(self, at, ["do", "buy"][i % 2], "open", TreeNodeView.ICONS[i], badges[i % badges.size()],
				0, 0, t)
			var w := Palette.FONT.get_string_size(TreeNodeView.ICONS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			draw_string(Palette.FONT, at + Vector2(-w / 2, 48), TreeNodeView.ICONS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
				Color(Palette.STAR, 0.6))

	func _label(text: String, at: Vector2) -> void:
		draw_string(Palette.FONT, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(Palette.STAR, 0.7))

func _initialize() -> void:
	var map := StarMap.new()  # TREE9's real sky behind the board
	map.bounds = Rect2(-640, -360, 1280, 720)
	map.next_constellation = 1e9
	var board := Board.new()
	board.position = Vector2(-640, -360)
	map.content.add_child(board)
	root.add_child.call_deferred(map)
