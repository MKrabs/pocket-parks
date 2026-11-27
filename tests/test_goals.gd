extends SceneTree
# First-start goals (docs/design/game.md → First start): each completes from map/sim state, rewards pay once,
# goal 6 switches the theme and keeps the park, Skip marks all done, progress survives a save.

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
	var gate: Vector2i = main.SEED[0][1]
	ok(g.step == 0 and main.goal_card.visible and not main.walkers.keeper.is_empty(), "a new park starts at goal 1, card and caretaker out")
	ok(not main.identity.is_open(), "no identity card on the first launch")

	# 1: repair the gate
	var pay := func(what: String, money: int, xp: int) -> void:
		var m := sim.money
		var x := sim.xp
		var at := g.step
		main._tick_goals(0.0)
		ok(g.step == at + 1 and sim.money == m + money and sim.xp == x + xp, "%s done, paid $%d %d XP" % [what, money, xp])
		main._tick_goals(0.0)
		ok(g.step == at + 1 and sim.money == m + money and sim.xp == x + xp, "%s pays once" % what)
	main._tick_goals(0.0)
	ok(g.step == 0, "goal 1 waits for the repair")
	sim.repair(gate)
	pay.call("repair", 50, 0)
	ok(main.identity.is_open() and main.identity._head.text == "Name your park", "then the identity card asks for the park's name")

	# 2: connect the gate to the path
	for x: int in main.SEED_GAPS:
		map.place("park_path", Vector2i(x, 11))
	sim.load_map(map)
	pay.call("connect", 0, 10)

	# 3: a snack stand beside the path
	map.place("park_cart", Vector2i(10, 12))
	sim.load_map(map)
	pay.call("snack stand", 60, 0)
	ok(main.goal_card._open.visible, "goal 4 shows the Open button")

	# 4: open the gate
	ok(not sim.open, "still closed before the button")
	main.goal_card.open_pressed.emit()
	pay.call("open", 0, 20)

	# 5: a tree beside a path (the seeded trees aren't)
	ok(not g.done(4, map, sim), "no tree beside a path yet")
	map.place("park_tree", Vector2i(11, 10))
	sim.load_map(map)
	pay.call("tree", 50, 0)
	ok(main.goal_card.picker.visible, "goal 6 shows the direction picker")

	# 6: choose a direction
	var built := map.buildings.duplicate()
	main.goal_card.picked.emit("festival")
	ok(Buildings.active == "festival" and Buildings.ids().has("fest_truck"), "the build bar is the festival's")
	ok(map.buildings == built and built.values().all(func(id: String) -> bool: return not Buildings.get_def(id).is_empty()), "the built park stays")
	pay.call("direction", 0, 30)
	ok(g.finished() and not main.goal_card.visible and not main.goal_card.picker.visible, "all done: the card hides")

	# save round trip
	var mid := Goals.new()
	mid.step = 3
	mid.direction = "cinema"
	var d := SaveGame.pack(map, sim, 1, [])
	d["goals"] = mid.state()
	var back := Goals.of(SaveGame.from_text(SaveGame.to_text(d))["goals"])
	ok(back.step == 3 and back.direction == "cinema", "progress survives a save round trip")
	ok(Goals.of({}).finished(), "a save from before the goals has them done")

	# skip
	var fresh := ParkSim.new(map, 3)
	fresh.open = false
	var s := Goals.new()
	s.skip(fresh)
	ok(s.finished() and fresh.open, "Skip marks every goal done and opens the park")
	Buildings.use("zoo")
	done()
