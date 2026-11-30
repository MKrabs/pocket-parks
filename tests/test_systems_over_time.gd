extends SceneTree
# First start, systems over time (docs/design/game.md → First start): a new park gets honest guests before day 3,
# mixed groups after; the first strike makes the caretaker warn once; Visit shows once the goals are done.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _actors(sim: ParkSim) -> int:
	return sim._gate.filter(func(p: Array) -> bool: return p[0] != "guest").size() \
		+ sim.guests.filter(func(g: Dictionary) -> bool: return g["kind"] != "guest").size()

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	root.add_child.call_deferred(main)
	await main.ready
	var sim: ParkSim = main.sim
	var g: Goals = main.goals
	ok(g.fresh and not main.hud.visit.visible, "a new park hides Visit")
	g.step = Goals.LIST.size()  # as if chapter 1 were claimed
	sim.open_park()
	main._goal_changed()
	ok(main.hud.visit.visible, "Visit shows once the goals are done")

	var seen := 0
	for day in [1, 2]:
		main.hud.day = day
		for i in ParkSim.DAY_TICKS / main.SEND_EVERY:
			main.advance(main.SEND_EVERY)
			seen += _actors(sim)
		sim.new_day()
	ok(seen == 0, "no bad actors on days 1 and 2 (saw %d)" % seen)
	ok(g.warned == false, "no warning without a strike")

	main.hud.day = 3
	for i in ParkSim.DAY_TICKS / main.SEND_EVERY:
		main.advance(main.SEND_EVERY)
		seen += _actors(sim)
	ok(seen > 0, "bad actors from day 3")

	# the first strike: the caretaker comes back and warns, once
	sim.events.append({"kind": "littered", "origin": sim._entrance, "tick": sim.tick})
	main.advance(1)
	var b: Variant = main.walkers._bubbles.get(WalkerView.KEEPER)
	ok(g.warned and b != null and b.text == Goals.WARNING and not main.walkers.keeper.is_empty(), "the caretaker warns")
	sim.events.append({"kind": "littered", "origin": sim._entrance, "tick": sim.tick})
	main.advance(1)
	ok(main.walkers._bubbles.get(WalkerView.KEEPER) == b, "only once")
	ok(Goals.of(g.state()).warned and Goals.of(g.state()).fresh, "fresh and warned survive a save")

	# old saves and the finished park behave as before
	ok(not Goals.of({}).honest_only(1) and not Goals.of({}).fresh, "a save from before the goals gets mixed groups")
	var full: Node2D = load("res://main.gd").new()
	root.add_child(full)
	ok(full.hud.visit.visible and not full.goals.honest_only(1), "the finished park: Visit out, mixed groups")
	full.sim.events.append({"kind": "littered", "origin": full.sim._entrance, "tick": 0})
	full.advance(1)
	ok(full.walkers.keeper.is_empty(), "no caretaker line in an old park")
	done()
