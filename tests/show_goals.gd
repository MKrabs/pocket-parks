extends SceneTree
# Showcase: the first-start goal card and the caretaker at goal GOAL (env, 1-6; default 1).
# GOAL=4 ./gd shot shots/ONB2-4.png 2 res://tests/show_goals.gd

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	root.add_child.call_deferred(main)
	await main.ready
	main.goals.step = int(OS.get_environment("GOAL")) - 1 if OS.has_environment("GOAL") else 0
	main.goal_card.show_goal(main.goals)
	main._line_in = 0.5
