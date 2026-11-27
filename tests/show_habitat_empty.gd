extends SceneTree
# Showcase: the start habitat emptied at park level 2: the picker shows only the unlocked animals for a plain fence.
# ./gd shot shots/ANI2-empty.png 3 res://tests/show_habitat_empty.gd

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
	var o := Vector2i(6, 8)
	main.zoo.map.habitats[o]["count"] = 0
	main.sim.xp = ParkLevel.THRESHOLDS[1]
	main.zoo.rebuild()
	main.card.show_building(o)
	return false
