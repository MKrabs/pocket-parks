extends SceneTree
# Showcase (NEW5): a new park's build bar in chapter 1 (only its builds, no hires, stays open); at 2 s chapter 1 is
# done and everything appears; at 3.5 s the Shops tab with the Snack Cart stepped to the Park Café (locked) and its
# tooltip; at 6 s a click on it opens the park tree on "2×2 variants".
# ./gd shot shots/NEW5.png 7 res://tests/show_beginner_bar.gd

var main: Node2D
var t := 0.0
var stage := 0

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.run_down = true
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	t += delta
	var bar: BuildBar = main.bar
	if stage == 0 and t > 2.0:  # chapter 1 done
		stage = 1
		var tree: ParkTree = main.sim.tree
		tree.claimed.assign(ParkTree.DATA["start"].keys())
		tree.opened.append("park")
		main.goals.step = Goals.LIST.size()
		main._goal_changed()
	elif stage == 1 and t > 3.5:  # the café, locked, with its tooltip
		stage = 2
		bar.pick("park_cart")
		bar.clear()
		for b: Button in bar.row.get_children():
			if b.get_meta("id") == "park_cart":
				bar.set_variant(b, "park_cafe")
				var e := InputEventMouseMotion.new()
				e.position = b.get_global_rect().get_center()
				root.push_input(e)
	elif stage == 2 and t > 6.0:  # the click into the tree
		stage = 3
		for b: Button in bar.row.get_children():
			if b.get_meta("id") == "park_cafe":
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_LEFT
				e.pressed = true
				e.position = b.get_global_rect().get_center()
				root.push_input(e)
	return false
