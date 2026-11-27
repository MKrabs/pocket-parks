extends SceneTree
# Showcase: placing a 2×2 pond, the ghost centred on the hovered (lit) tile.
# ./gd shot shots/FIX1.png 1 res://tests/show_ghost_anchor.gd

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
	main.bar.pick("pond")
	main.grid.hovered = Vector2i(12, 14)
	main.grid.queue_redraw()
	main.zoo.on_hover(Vector2i(12, 14))
	return false
