extends SceneTree
# Showcase (NEW5), ~2 s a step:
#  0 s   a new park in chapter 1: the bar starts pinned (pin button lit), Decor has only the Tree, no hires
#  2.5 s chapter 1 done: Decor fills up (the bar stays pinned)
#  5 s   Shops: the Snack Cart stepped to the Park Café, dimmed, with its tooltip
#  7.5 s a click on it opens the park tree on the node that unlocks it
#  10 s  Staff: the shed reads "Sheds (max)" over "unlock in tree" and a tree icon
#  12 s  a click on it opens the tree on the 2nd builder shed node
#  14.5 s tree closed, a Fountain placed with no Water builder: a coral dot pulses inside its ring
#  17 s  the Fountain's details card: "Requires [icon] Specialties"
#  19 s  a click on that link opens the tree on Specialties
# ./gd shot shots/NEW5.png 20 res://tests/show_beginner_bar.gd

const FOUNTAIN := Vector2i(12, 13)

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
	if stage == 0 and t > 0.5:  # the Decor tab: ch. 1 has only the Tree
		stage = 1
		bar.show_tab("Decor")
	elif stage == 1 and t > 2.5:  # chapter 1 done: Decor fills up
		stage = 2
		var tree: ParkTree = main.sim.tree
		tree.claimed.assign(ParkTree.DATA["start"].keys())
		tree.opened.append("park")
		main.goals.step = Goals.LIST.size()
		main._goal_changed()
	elif stage == 2 and t > 5.0:  # the café, locked, with its tooltip
		stage = 3
		bar.pick("park_cart")
		bar.clear()
		_mouse(bar, "park_cart", false, "park_cafe")
	elif stage == 3 and t > 7.5:  # the click into the tree
		stage = 4
		_mouse(bar, "park_cafe", true)
	elif stage == 4 and t > 10.0:  # Staff: the locked shed's label
		stage = 5
		main.tree_screen.close()
		bar.show_tab("Staff")
	elif stage == 5 and t > 12.0:  # a click on it opens the tree on the next shed node
		stage = 6
		_mouse(bar, "park_shed", true)
	elif stage == 6 and t > 14.5:  # a Fountain nobody can build
		stage = 7
		main.tree_screen.close()
		main.sim.money = 5000
		main.zoo.selected = "fountain"
		main.zoo.on_click(FOUNTAIN)
		main.zoo.selected = ""
		main.zoo.on_hover(GridView.NONE)
		main.zoo.highlight(GridView.NONE)
		main.cam.position = IsoGrid.project(Vector2(FOUNTAIN) + Vector2(1.5, 0))
		main.cam.zoom = Vector2.ONE * 2.2
	elif stage == 7 and t > 17.0:
		stage = 8
		main.card.show_building(FOUNTAIN)
	elif stage == 8 and t > 19.0:  # the card's "Requires" link opens the tree on Specialties
		stage = 9
		main.card.link.pressed.emit()
	return false

## Hover (or click) the bar item `id`, first stepping it to `variant` if given.
func _mouse(bar: BuildBar, id: String, click: bool, variant := "") -> void:
	for b: Button in bar.row.get_children():
		if b.get_meta("id") != id:
			continue
		if variant != "":
			bar.set_variant(b, variant)
		var e: InputEventMouse = InputEventMouseButton.new() if click else InputEventMouseMotion.new()
		if click:
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
		e.position = b.get_global_rect().get_center()
		root.push_input(e)
