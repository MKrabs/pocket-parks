extends SceneTree
# Pins under the park name and the hero transition (docs/design/game.md → Pins). The finished test park with chapter 1
# done, Your park open and 3 pins (Building level 2 claimable and glowing). It loops, one step every SHOW_HOLD (10) s:
# a pin's card opens over the park (10 s), Open in tree: the card rides the roller to its place (20 s), the tree closes
# (30 s); then Building level 2's card opens (40 s), Claim (50 s), the tree opens and plays the queued fuse (60 s),
# closes (70 s), and Building level 2 is unclaimed again (80 s).
# ./gd demo res://tests/show_tree_pins.gd
# Stills: ./gd shot shots/TREE13.png 12 res://tests/show_tree_pins.gd   (AT=<s> runs the loop up to that time; FRESH=1:
# a new park, where the gate's pin glows once repaired)

var main: Node2D

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	Engine.time_scale = float(OS.get_environment("SLOW")) if OS.has_environment("SLOW") else 1.0  # SLOW=0.25: stills mid-move
	main = load("res://main.gd").new()
	main.run_down = OS.has_environment("FRESH")
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	var t: ParkTree = main.sim.tree
	if OS.has_environment("FRESH"):
		main.sim.repair(main.SEED[0][1])
		t.update(main.zoo.map, main.sim)
		main.hud.pin_bar.show_pins(t)
		return
	t.claimed.assign(ParkTree.DATA["start"].keys())
	t.opened.assign(["start", "park"])
	t.points = 1
	t.pins.clear()
	for id: String in ["park_lv2", "park_types", "park_guard"]:
		t.pin(id)
	t.update(main.zoo.map, main.sim)
	main.hud.pin_bar.show_pins(t)
	var screen: TreeScreen = main.tree_screen
	var steps := [func() -> void: screen.open_pin("park_types"),
		func() -> void: screen.open_in_tree(),
		func() -> void: screen.close(),
		func() -> void: screen.open_pin("park_lv2"),
		func() -> void: screen.claim("park_lv2"),
		func() -> void: screen.open(),
		func() -> void: screen.close()]
	var until := float(OS.get_environment("AT")) if OS.has_environment("AT") else INF
	while true:
		for i in steps.size():
			if (i + 1) * main.SHOW_HOLD > until:
				return
			await create_timer(main.SHOW_HOLD).timeout
			steps[i].call()
		await create_timer(main.SHOW_HOLD).timeout
		t.claimed.erase("park_lv2")  # again
		t.points = 1
		t.pin("park_lv2")
		main.hud.pin_bar.show_pins(t)
