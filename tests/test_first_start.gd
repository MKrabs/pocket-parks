extends SceneTree
# First start (docs/design/game.md): the run-down park is closed until it opens; old saves load open.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true  # bots stay on: a closed park gets nothing from them either
	root.add_child.call_deferred(main)
	await main.ready
	var sim: ParkSim = main.sim
	var map: ParkMap = main.zoo.map
	var gate: Vector2i = main.SEED[0][1]
	ok(sim.closed.get(gate, 0) == ParkSim.UNTIL_REPAIRED and "wrecked" in sim.building_status(gate), "the gate is wrecked, with its pin")
	for x: int in main.SEED_GAPS:
		ok(not map.buildings.has(Vector2i(x, 11)), "a gap in the path at x=%d" % x)
	ok(map.buildings.has(Vector2i(5, 11)) and map.buildings.has(Vector2i(9, 11)), "the rest of the path is there")
	ok(map.buildings.values().all(func(id: String) -> bool: return Buildings.get_def(id)["role"] != "shop"), "no shops")
	ok(map.habitats.is_empty(), "no habitat")
	ok("park_shed" in map.buildings.values() and sim.money == ParkMap.START_MONEY, "the shed and $500")
	ok(not sim.open, "closed")
	ok(Buildings.active == "park", "a new start is in the neutral park pack")
	ok(map.buildings.values().all(func(id: String) -> bool: return Buildings.themes()["park"].has(id)), "only park-pack buildings")

	var d := SaveGame.from_text(SaveGame.to_text(SaveGame.pack(map, sim, 1, [])))
	ok(d["theme"] == "park", "the save keeps the park theme")
	Buildings.use("zoo")
	ok(map.buildings.values().all(func(id: String) -> bool: return not Buildings.get_def(id).is_empty()), "park buildings still found after a switch")
	ok(Buildings.ids().has("zoo_gate") and not Buildings.ids().has("park_gate"), "the bar is the zoo's now")
	Buildings.use("park")
	var back := SaveGame.restore(d, ParkMap.new())
	ok(not back.open and back.closed.get(gate, 0) == ParkSim.UNTIL_REPAIRED, "closed and wrecked survive a save")
	d.erase("open")
	d.erase("wrecked")
	ok(SaveGame.restore(d, ParkMap.new()).open, "a save from before the run-down start loads open")

	main.advance(ParkSim.DAY_TICKS)
	ok(sim.spawned == 0 and sim.guests.is_empty(), "no guests over a whole day, bots included")
	sim.new_day()
	ok(sim.closed.has(gate), "the gate stays wrecked overnight")

	ok(sim.repair_cost(gate) == 25 and sim.repair(gate), "repair the gate for a quarter of its cost")
	for i in 50:
		sim.step()
	ok(not sim.open, "repaired but not connected: still closed")
	for x: int in main.SEED_GAPS:
		map.place("park_path", Vector2i(x, 11))
	sim.load_map(map)
	sim.step()
	ok(not sim.open, "repaired and connected: still closed until the Open button")

	var full := ParkSim.new(map, 2)
	full.open = false
	full.closed[gate] = ParkSim.UNTIL_REPAIRED  # so it doesn't open by itself
	full.send("guest", "Mia")
	for i in ParkSim.DAY_TICKS:
		full.step()
	ok(full.spawned == 0, "a closed park gets no guests, sent or walk-in")
	full.new_day()
	full.open_park()
	full.send("guest", "Mia")
	for i in ParkSim.DAY_TICKS:
		full.step()
	ok(full.spawned > 1, "open_park lets them in: %d" % full.spawned)
	done()
