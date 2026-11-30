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
	ok(root.gui_get_hovered_control() == null, "the building card isn't modal: nothing hovered off it")
	await wheel(off)
	ok(cam.zoom != z, "wheel on the map still zooms")
	card.close()

	# popups are modal: a click outside closes them, and the click doesn't reach the map
	var spy := Spy.new()
	root.add_child(spy)
	main.hud._level_up(2)
	await at(off)
	var back := root.gui_get_hovered_control()
	ok(back != null and back.has_meta("backdrop"), "off the level-up card, its backdrop is hovered")
	ok(main.grid.hovered == GridView.NONE and main.zoo.lifted == GridView.NONE, "no world hover around an open popup")
	await click(off)
	await create_timer(1.0).timeout  # the card vanishes, then hides
	ok(not main.hud.level_card.visible and not back.visible, "a click outside closes the level-up card")
	ok(spy.presses == 0, "and doesn't reach the map (no unhandled press)")
	await click(off)
	ok(spy.presses == 1, "with no popup open, the next click does")
	main.open_identity()
	await click(off)
	ok(not main.identity.is_open(), "a click outside closes the park-name card")
	var screen: TreeScreen = main.tree_screen
	screen.open_pin("start_gate")
	for i in 20:
		await process_frame
	await click(Vector2(20, 700))
	ok(not screen.card.visible, "a click outside closes the pin card")
	screen.open()
	screen.open_card("start_gate")
	ok(screen.card.visible and not screen._back.visible, "the tree's own card isn't modal: a click picks another node")
	screen.close()

	# dead clicks: the pin card refreshed every second rebuilt its buttons, so a press, then a refresh, then the
	# release landed on a freed button. Unchanged, it keeps them.
	screen.open_pin("start_gate")
	var before := screen.card.find_children("*", "Button", true, false)
	screen._refresh_in = 0.0
	await process_frame
	await process_frame
	var kept := before.all(func(b: Variant) -> bool: return is_instance_valid(b) and b.is_inside_tree())
	ok(kept, "a refresh keeps the card's buttons")
	if not kept:
		done()
		return
	main.sim.tree.unpin("start_gate")
	screen._fill_card()
	ok(not before[0].is_inside_tree(), "a real change rebuilds them")
	done()

class Spy extends Node:  # counts the left presses nothing in the GUI took
	var presses := 0
	func _unhandled_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			presses += 1

func click(p: Vector2) -> void:
	p = win(p)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		e.global_position = p
		root.push_input(e)
		await process_frame
	await process_frame
