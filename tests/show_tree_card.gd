extends SceneTree
# The node card's motion: soft open, animated close (the map pans back), unpin leaving the pin bar. The finished test
# park with chapter 1 done, Your park open, 2 pins. It loops: the tree opens (at once); a card opens (2 s), closes (3.5 s),
# another opens (4.5 s), Pin (5.5 s: the button bounces to Unpin); the tree closes (7 s); that pin's card opens over
# the park (8 s), Unpin (9 s: its row slides out of the pin bar, the button bounces to Pin), closes (10.5 s).
# ./gd demo res://tests/show_tree_card.gd
# Stills: SLOW=0.25 AT=2 ./gd shot shots/TF1-open.png 3 res://tests/show_tree_card.gd   (AT=<s> runs the loop up to
# that time, SLOW slows the clock: mid-open; AT=3.5 mid-close, AT=9 the pin leaving)

var main: Node2D

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	var t: ParkTree = main.sim.tree
	t.claimed.assign(ParkTree.DATA["start"].keys())
	t.opened.assign(["start", "park"])
	t.points = 1
	t.pins.clear()
	for id: String in ["park_lv2", "park_types"]:
		t.pin(id)
	t.update(main.zoo.map, main.sim)
	main.hud.pin_bar.show_pins(t)
	var screen: TreeScreen = main.tree_screen
	var steps := [[0.0, func() -> void: screen.open("park")],
		[2.0, func() -> void: screen.open_card("park_shed2")],
		[3.5, func() -> void: screen.back()],
		[4.5, func() -> void: screen.open_card("park_guard")],
		[5.5, func() -> void: _press(screen.card, "Pin")],
		[7.0, func() -> void: screen.close()],
		[8.0, func() -> void: screen.open_pin("park_guard")],
		[9.0, func() -> void: _press(screen.card, "Unpin")],
		[10.5, func() -> void: screen.back()]]
	var until := float(OS.get_environment("AT")) if OS.has_environment("AT") else INF
	while true:
		var at := 0.0
		for s: Array in steps:
			if s[0] > until:
				Engine.time_scale = float(OS.get_environment("SLOW")) if OS.has_environment("SLOW") else 1.0
				return
			await create_timer(s[0] - at).timeout
			at = s[0]
			s[1].call()
		await create_timer(1.5).timeout

## Press the card's button labelled `text`, as a click would.
func _press(n: Node, text: String) -> void:
	for c in n.get_children():
		if c is Button and c.text == text:
			c.pressed.emit()
			return
		_press(c, text)
