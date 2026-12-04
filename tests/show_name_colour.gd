extends SceneTree
# TEMP showcase: the park name in the HUD follows your colour, cycling through every player colour.
# ./gd demo res://tests/show_name_colour.gd

const STEP := 1.5  # seconds per colour

var main: Node2D
var _t := 0.0
var _i := -1

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.bots = false
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	if not main.is_node_ready():
		return false
	_t += delta
	var i := int(_t / STEP) % IdentityCard.COLOURS.size()
	if i != _i:
		_i = i
		main.hud.speed = 0
		var id: String = IdentityCard.COLOURS.keys()[i]
		main.hud.set_identity("Otter Bay", IdentityCard.COLOURS[id])
	return false
