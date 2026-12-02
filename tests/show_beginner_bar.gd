extends SceneTree
# Showcase (NEW5), one step every SHOW_HOLD (10) s:
#  0 s   a new park in chapter 1: the bar starts pinned (pin button lit), Decor has only the Tree, no hires
#  10 s  chapter 1 done: Decor fills up (the bar stays pinned)
#  20 s  Shops: the Snack Cart stepped to the Park Café, dimmed, with its tooltip
#  30 s  a click on it opens the park tree on the node that unlocks it
#  40 s  Staff: the shed reads "Sheds (max)" over "unlock in tree" and a tree icon
#  50 s  a click on it opens the tree on the 2nd builder shed node
#  60 s  tree closed, a Fountain placed with no Water builder: a coral dot pulses inside its ring
#  70 s  the Fountain's details card: "Requires [icon] Specialties"
#  80 s  a click on that link opens the tree on Specialties
# ./gd shot shots/NEW5.png 82 res://tests/show_beginner_bar.gd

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
	if t < (0.5 if stage == 0 else stage * main.SHOW_HOLD):  # stage k's change comes at k holds
		return false
	if stage == 0:  # the Decor tab: ch. 1 has only the Tree
		stage = 1
		bar.show_tab("Decor")
	elif stage == 1:  # chapter 1 done: Decor fills up
		stage = 2
		var tree: ParkTree = main.sim.tree
		tree.claimed.assign(ParkTree.DATA["start"].keys())
		tree.opened.append("park")
		main.goals.step = Goals.LIST.size()
		main._goal_changed()
	elif stage == 2:  # the café, locked, with its tooltip
		stage = 3
		bar.pick("park_cart")
		bar.clear()
		_mouse(bar, "park_cart", false, "park_cafe")
	elif stage == 3:  # the click into the tree
		stage = 4
		_mouse(bar, "park_cafe", true)
	elif stage == 4:  # Staff: the locked shed's label
		stage = 5
		main.tree_screen.close()
		bar.show_tab("Staff")
	elif stage == 5:  # a click on it opens the tree on the next shed node
		stage = 6
		_mouse(bar, "park_shed", true)
	elif stage == 6:  # a Fountain nobody can build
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
	elif stage == 7:
		stage = 8
		main.card.show_building(FOUNTAIN)
	elif stage == 8:  # the card's "Requires" link opens the tree on Specialties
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
