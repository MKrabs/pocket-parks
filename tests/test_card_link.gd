extends SceneTree
# A stalled site's card: a real click (press, then release a frame later) on "Requires [icon] Specialties" opens the
# park tree. The card used to hide the link every frame and show it again, so the press got dropped.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

const FOUNTAIN := Vector2i(12, 13)

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	main.sim.money = 5000
	main.zoo.selected = "fountain"
	main.zoo.on_click(FOUNTAIN)
	main.zoo.selected = ""
	var card: InfoCard = main.card
	card.show_building(FOUNTAIN)
	for i in 3:
		await process_frame
	ok(card.link.visible, "a stalled Fountain's card shows the link")
	var got: Array[String] = []
	card.action.connect(func(a: String) -> void: got.append(a))
	var at := root.get_final_transform() * card.link.get_global_rect().get_center()  # the headless window is scaled down
	for down: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		root.push_input(e)
		await process_frame
	ok(got == ["unlock"], "the click on the link goes through (%s)" % [got])
	ok(main.tree_screen.is_open(), "and opens the park tree")
	done()
