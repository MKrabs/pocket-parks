extends SceneTree
# Showcase: a new park's run-down start (wrecked gate, path gaps, no shops or habitat, closed).
# ./gd shot shots/ONB1.png 2 res://tests/show_first_start.gd

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	root.add_child.call_deferred(main)
