extends SceneTree
# Showcase (TREE3): the build bar from the park tree. The zoo was the first theme and got dropped; the park now runs
# the festival and the cinema. The Attractions tab: the neutral pack's plus the owned festival and cinema nodes (no
# zoo). The card of a zoo snack stand: frozen, it keeps selling but offers no Upgrade.
# ./gd demo res://tests/show_tree_bar.gd

var main: Node2D
var _done := false

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.bots = false
	root.add_child.call_deferred(main)

func _process(_delta: float) -> bool:
	if _done or not main.is_node_ready():
		return false
	_done = true
	main.hud.speed = 0
	var t: ParkTree = main.sim.tree
	t.adopt("zoo")  # an old zoo save: tier 1 owned...
	t.drop_theme("zoo")  # ...then given up: its buildings freeze
	for th: String in ["festival", "cinema"]:
		t.opened.append(th)
	t.points = 10
	for id: String in ["festival_arch", "festival_band", "festival_stalls", "cinema_booth", "cinema_room", "cinema_popcorn"]:
		t.claim(id)
	t.opened.append("park")
	t.claim("park_lv2")  # building level 2: without the freeze the stand could upgrade
	Buildings.use("park")
	main.bar.fill()
	main.bar.show_tab("Attractions")
	main.card.show_building(Vector2i(12, 12))
	return false
