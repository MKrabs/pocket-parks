extends SceneTree
# The park tree fed by the sim: day end notes the mood, a sent thief's loot getting home sets got_away (on the
# sender's side through sent_by), a catch by guard or accusation sets caught, and the tree survives a save.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func quiet(seed_value: int, guards := 0) -> ParkSim:
	var m := ParkMap.new()
	m.money = 1 << 30
	m.place("zoo_gate", Vector2i(0, 7))
	for x in range(1, 14):
		m.place("path", Vector2i(x, 7))
	m.place("pond", Vector2i(9, 5))
	m.place("snack_stand", Vector2i(6, 8))
	m.money = 500
	var sim := ParkSim.new(m, seed_value)
	sim._appeal = 0.0
	for i in guards:
		sim.hire("guard")
	return sim

func find(sim: ParkSim, kind: String) -> Dictionary:
	for g in sim.guests:
		if g["kind"] == kind:
			return g
	return {}

func _init() -> void:
	# Day end: the average mood goes to note_day.
	var sim := quiet(1)
	sim.send("guest", "g")
	while sim.tick < ParkSim.DAY_TICKS:
		sim.step()
	ok(sim.tree.good_day == (sim.day_report()["happiness"] >= ParkTree.MOOD), "day end notes the mood")
	sim = quiet(1)
	sim.tree.note_day(0.0)
	sim._gone = 1
	sim._gone_mood = 90.0
	sim.tick = ParkSim.DAY_TICKS - 1
	sim.step()
	ok(sim.tree.good_day, "a 90-mood day opens gate 3")

	# A thief that leaves with loot: the host's sent_by tells its sender, the host's own tree isn't touched.
	var got := false
	for s in 20:
		sim = quiet(2 + s)
		sim.send("thief", "a")
		while sim.tick < ParkSim.DAY_TICKS and not sim.sent_by("a")["got_away"]:
			sim.step()
		sim.new_day()  # a thief still inside at closing goes home with its loot too
		if sim.ledger.get("a", 0) > 0:
			got = sim.sent_by("a")["got_away"] and not sim.sent_by("b")["got_away"] and not sim.tree.got_away
			break
	ok(got, "a thief home with loot sets got_away for its sender")
	sim = quiet(3)
	sim.send("guest", "a")
	while sim.tick < ParkSim.DAY_TICKS:
		sim.step()
	ok(not sim.sent_by("a")["got_away"], "a guest never counts")

	# Accusing an actor with a crime sets caught; a wrongful one doesn't.
	sim = quiet(6)
	sim.send("guest", "a")
	while find(sim, "guest").is_empty():
		sim.step()
	sim.accuse(find(sim, "guest")["id"])
	ok(not sim.tree.caught, "a wrongful arrest isn't a catch")
	var accused := false
	for s in 40:
		sim = quiet(700 + s)
		sim.send("thief", "a")
		while sim.tick < ParkSim.DAY_TICKS and (find(sim, "thief").is_empty() or find(sim, "thief")["crimes"] == 0):
			sim.step()
		if not find(sim, "thief").is_empty():
			accused = not sim.accuse(find(sim, "thief")["id"])["wrongful"] and sim.tree.caught
			break
	ok(accused, "accusing a thief after a crime sets caught")

	# A guard catch sets caught.
	var guarded := false
	for s in 30:
		sim = quiet(500 + s, 2)
		for k in ["hooligan", "thief", "spy", "litterbug"]:
			sim.send(k, "a")
		while sim.tick < ParkSim.DAY_TICKS and sim.arrests.is_empty():
			sim.step()
		if not sim.arrests.is_empty():
			guarded = sim.arrests[0]["guard"] >= 0 and sim.tree.caught
			break
	ok(guarded, "a guard catch sets caught")

	# The tree goes into the save and comes back.
	var m := ParkMap.new()
	m.start_small()
	m.money = 1 << 30
	m.place("zoo_gate", Vector2i(4, 11))
	sim = ParkSim.new(m, 1)
	sim.tree.got_away = true
	sim.tree.caught = true
	sim.tree.good_day = true
	sim.tree.opened = true
	sim.tree.start("zoo")
	sim.tree.buy("zoo", "habitat", 3)
	var d := SaveGame.from_text(SaveGame.to_text(SaveGame.pack(m, sim, 2, [])))
	var m2 := ParkMap.new()
	var back := SaveGame.restore(d, m2)
	ok(back.tree.state() == sim.tree.state(), "the tree survives a save and load")
	d.erase("tree")
	ok(not SaveGame.restore(d, ParkMap.new()).tree.opened, "an old save without a tree loads a fresh one")
	done()
