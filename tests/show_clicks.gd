extends SceneTree
# Showcase: clicking outside a popup closes it, and that click doesn't touch the park. Opens on the first goal's pin
# card: click the map to close it (nothing under it lifts or opens). Then click a building: its card isn't modal, so a
# click on another building switches to it. The park name and the level-up card are modal like the pin card.
# ./gd demo res://tests/show_clicks.gd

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
	main.tree_screen.open_pin("start_gate")
	return false
