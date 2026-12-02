extends SceneTree
# First-start goals as chapter 1 of the park tree (docs/design/game.md → First start, Pins): each node pins itself in
# turn under the park name, its quest completes from map/sim state, claiming it from the pin's card pays the tree's
# reward once and moves the goal on; progress survives a save.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	var sim: ParkSim = main.sim
	var map: ParkMap = main.zoo.map
	var g: Goals = main.goals
	var screen: TreeScreen = main.tree_screen
	var gate: Vector2i = main.SEED[0][1]
	ok(g.step == 0 and sim.tree.pins == ["start_gate"] and not main.walkers.keeper.is_empty(),
		"a new park starts at goal 1: its node pinned, the caretaker out (%s)" % [sim.tree.pins])
	ok(main.hud.pin_bar.get_child_count() == 1, "one pin under the park name")
	ok(not main.identity.is_open(), "no identity card on the first launch")

	# claim the current goal from its pin's card: pays the node's gets once, the next node pins itself
	var claim := func(what: String, id: String, money: int) -> void:
		sim.tree.update(map, sim)
		var m := sim.money
		var at := g.step
		ok(g.line(map, sim) == Goals.CLAIM_LINE, "%s: met, so the caretaker says to claim it" % what)
		screen.open_pin(id)
		ok(screen.card.visible and screen.pin_mode and screen.card_id == id, "%s: the pin opens its card" % what)
		ok(sim.tree.state_of(id) == "claimable", "%s: claimable (%s)" % [what, sim.tree.state_of(id)])
		screen.claim(id)
		main._tick_goals(0.0)
		ok(g.step == at + 1 and sim.money == m + money, "%s claimed, paid $%d (step %d, $%d)" % [what, money, g.step, sim.money - m])
		ok(not screen.card.visible and not screen.is_open() and screen.queue.back()["id"] == id, "%s: its fuse waits for the tree" % what)
		ok(not id in sim.tree.pins, "%s: unpinned" % what)
		main._tick_goals(0.0)
		ok(g.step == at + 1, "%s moves on once" % what)
		if not g.finished():
			ok(g.line(map, sim) == Goals.LIST[g.step]["line"], "%s: the caretaker moves on to the next goal's line" % what)

	sim.tree.update(map, sim)
	ok(sim.tree.state_of("start_gate") == "open", "goal 1 waits for the repair")
	ok(g.line(map, sim) == Goals.LIST[0]["line"], "before the repair the caretaker talks about the gate")
	var spare := Vector2i(2, 2)  # a second, new gate doesn't repair the broken one
	map.buildings[spare] = "park_gate"  # straight in: placing would need money, land and the tree
	sim.load_map(map)
	sim.tree.update(map, sim)
	ok(sim.tree.state_of("start_gate") == "open" and g.line(map, sim) == Goals.LIST[0]["line"],
		"a second gate doesn't finish 'Repair the gate' (%s)" % sim.tree.state_of("start_gate"))
	map.buildings.erase(spare)
	sim.load_map(map)
	sim.repair(gate)
	claim.call("repair", "start_gate", 100)
	ok(main.identity.is_open() and main.identity._head.text == "Name your park", "then the identity card asks for the park's name")
	ok(sim.tree.pins == ["start_path"], "the next goal pins itself")

	# 2: connect the gate to the path
	for x: int in main.SEED_GAPS:
		map.place("park_path", Vector2i(x, 11))
	sim.load_map(map)
	claim.call("connect", "start_path", 100)

	# 3: a snack stand beside the path
	map.place("park_cart", Vector2i(10, 12))
	sim.load_map(map)
	claim.call("snack stand", "start_snack", 150)

	# 4: open the gate, from the pin's card
	screen.open_pin("start_open")
	var go: Button = screen.card.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Open the gate").front()
	ok(go != null and not sim.open, "goal 4's card has Open the gate")
	var row: Node = screen.card.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Close").front().get_parent()
	ok((row.get_child(-1) as Button).text == "Open in tree", "Open in tree is last in the row, so Close stays put when it goes")
	go.pressed.emit()
	ok(sim.open, "the gate opens")
	screen.back()
	claim.call("open", "start_open", 0)

	# 5: a tree beside a path (the seeded trees aren't)
	map.place("park_tree", Vector2i(11, 10))
	sim.load_map(map)
	claim.call("tree", "start_tree", 0)

	# 6: open the park book: the tree opens on A fresh start and plays the queued claims, one by one
	screen.open()
	ok(screen.chapter == "start" and screen._dots["start_gate"].state == "claimable", "the tree shows ch. 1 as before the claims")
	screen.scroll.step(5.0)
	var played := 0
	for i in 2000:
		screen._process(1.0 / 30.0)
		if not screen._anim.is_empty() and screen._anim["t"] == 0.0:
			played += 1
		if screen.queue.is_empty() and screen._anim.is_empty():
			break
	ok(played == 5 and screen._dots["start_tree"].state == "claimed", "all five fuses played (%d)" % played)
	screen.close()
	screen.scroll.step(5.0)
	claim.call("book", "start_book", 0)
	ok(g.finished() and main.hud.visit.visible and sim.tree.pins == ["park_theme"], "all done: Visit shows, Choose a theme pinned")
	ok(Buildings.active == "park", "still the neutral pack: no theme switch")

	# save round trip
	var mid := Goals.new()
	mid.step = 3
	var d := SaveGame.pack(map, sim, 1, [])
	d["goals"] = mid.state()
	var back := Goals.of(SaveGame.from_text(SaveGame.to_text(d))["goals"])
	ok(back.step == 3, "progress survives a save round trip")
	ok(Goals.of({}).finished(), "a save from before the goals has them done")
	Buildings.use("zoo")
	done()
