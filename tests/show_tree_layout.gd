extends SceneTree
# Debug view of TreeLayout: the 30-node test graph as plain circles and lines on CREAM, ring guides faint.
# ./gd shot shots/TREE8.png 1 res://tests/show_tree_layout.gd

class View extends Node2D:
	var g: Dictionary = preload("res://tests/test_tree_layout.gd").graph()
	var pos: Dictionary = TreeLayout.place(g)
	func _draw() -> void:
		var rings := TreeLayout.rings(g)
		for r in 6:
			draw_arc(Vector2.ZERO, (r + 1) * 140.0, 0, TAU, 128, Palette.shade(Palette.CREAM, 0.06), 2.5, true)
		for id in g:
			for p in g[id]["parents"]:
				if pos.has(p):
					var col := Palette.CLAY if g[id]["parents"].size() > 1 else Palette.shade(Palette.GRASS, 0.22)
					draw_line(pos[p], pos[id], col, 5.0, true)
		draw_circle(Vector2.ZERO, 32.0, Palette.SAND)
		for id in g:
			var root: bool = rings[id] == 1
			draw_circle(pos[id], 22.0, Palette.WATER if root else Palette.GRASS)
			draw_string(Palette.FONT, pos[id] + Vector2(26, 9), id, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Palette.shade(Palette.CREAM, 0.6))

func _init() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var v := View.new()
	v.position = Vector2(640, 360)
	v.scale = Vector2.ONE * 0.42
	root.add_child.call_deferred(v)
