extends SceneTree
# Showcase: autotiled habitat fences. An L wall habitat (inner corner, a tree item by it), an aviary between trees and
# shops in front of and behind it, a glass habitat with rocks on its front edge and a pool on its back edge.
# SHOT=wall|aviary|glass picks the close-up (default: all three).
# SHOT=aviary ./gd shot shots/TILE1-aviary.png 1 res://tests/show_fences.gd

func _init() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var zoo := ZooView.new()
	var m := zoo.map
	m.money = 1 << 20
	m.xp = ParkLevel.THRESHOLDS[-1]  # every fence style unlocked
	m.paint("habitat_wall", Rect2i(1, 1, 4, 2))
	m.paint("habitat_wall", Rect2i(1, 3, 2, 2))  # an L: inner corner at (3, 5)
	m.place_item(Vector2i(1, 1), "tree", Vector2i(2, 3))
	m.paint("habitat_net", Rect2i(9, 2, 3, 3))
	m.place_item(Vector2i(9, 2), "tree", Vector2i(10, 3))
	for t: Vector2i in [Vector2i(10, 1), Vector2i(9, 5), Vector2i(12, 3), Vector2i(8, 3)]:
		m.place("tree", t)
	m.place("burger_diner", Vector2i(12, 0))  # behind
	m.place("snack_stand", Vector2i(11, 5))  # in front
	m.place("hotdog_stand", Vector2i(12, 4))  # in front, right
	m.paint("habitat_glass", Rect2i(3, 9, 3, 2))
	m.place_item(Vector2i(3, 9), "rocks", Vector2i(5, 10))  # front corner
	m.place_item(Vector2i(3, 9), "rocks_long", Vector2i(3, 10))  # front edge
	m.place_item(Vector2i(3, 9), "tree", Vector2i(4, 9))  # back edge
	var cam := Camera2D.new()
	var at := {"wall": [Vector2(3, 3), 2.2], "aviary": [Vector2(10.5, 3), 2.0], "glass": [Vector2(4.5, 10), 2.4]}
	var pick: Array = at.get(OS.get_environment("SHOT"), [Vector2(7, 6), 1.2])
	cam.position = IsoGrid.project(pick[0]) + Vector2(0, -16)
	cam.zoom = Vector2.ONE * pick[1]
	root.add_child.call_deferred(zoo)
	root.add_child.call_deferred(cam)
