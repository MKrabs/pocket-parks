extends SceneTree
# Panels own the mouse: no map zoom, cell hover or tooltip through an open card.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

# Canvas point → window point (headless runs a 64×64 window, stretched from 1280×720).
func win(p: Vector2) -> Vector2:
	return root.get_final_transform() * p

func at(p: Vector2) -> void:
	p = win(p)
	var m := InputEventMouseMotion.new()
	m.position = p
	m.global_position = p
	root.push_input(m)
	await process_frame
	await process_frame

func wheel(p: Vector2) -> void:
	p = win(p)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP
		e.factor = 1.0
		e.pressed = down
		e.position = p
		e.global_position = p
		root.push_input(e)
	await process_frame

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	main.hud.speed = 0
	var card: InfoCard = main.card
	var cam: IsoCamera = main.cam
	card.show_building(main.zoo.map.buildings.keys()[0])
	for i in 30:
		await process_frame
	var panel: Rect2 = card._panel.get_global_rect()
	ok(card.is_open() and panel.size.x > 0, "card is open")
	root.notification(Node.NOTIFICATION_VP_MOUSE_ENTER)  # headless: the pointer never "enters" the window by itself
	var over := panel.get_center()
	var mid := IsoGrid.project(Vector2(IsoGrid.SIZE) / 2.0)
	# Headless, pushed events move the GUI hover but not the window's mouse position, which the grid reads:
	# put the island under that fixed point so the grid would report a cell if nothing stopped it.
	cam.position = mid - (root.get_mouse_position() - Vector2(1280, 720) / 2.0) / cam.zoom.x
	await process_frame
	ok(IsoGrid.in_bounds(IsoGrid.to_cell(main.grid.get_local_mouse_position())), "the mouse is over land")
	await at(over)
	ok(root.gui_get_hovered_control() != null, "a control is hovered over the card")
	ok(main.grid.hovered == GridView.NONE, "no hovered cell under the card")
	var z: Vector2 = cam.zoom
	await wheel(over)
	ok(cam.zoom == z, "wheel over the card leaves the zoom alone")
	var off := Vector2(panel.position.x / 2.0, panel.get_center().y)
	await at(off)
	ok(root.gui_get_hovered_control() == null, "nothing hovered off the card")
	await wheel(off)
	ok(cam.zoom != z, "wheel on the map still zooms")
	done()
