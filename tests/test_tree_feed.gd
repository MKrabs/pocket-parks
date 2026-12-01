extends SceneTree
# The park tree fed by the sim: day end notes the mood, a sent thief walking out the gate with loot sets got_away
# (on the sender's side through sent_by), a catch by guard or accusation sets caught, and the tree survives a save.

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
	# Day end: the average mood goes to note_day (fails if day end never calls it).
	var sim := quiet(1)
	sim._gone = 1
	sim._gone_mood = 90.0
	sim.tick = ParkSim.DAY_TICKS - 1
	ok(sim.tree.facts.get("mood_day", 0.0) == 0.0, "no good day before the day ends")
	sim.step()
	ok(sim.tree.facts["mood_day"] == 90.0, "a 90-mood day end is noted")
	sim = quiet(1)
	sim._gone = 1
	sim._gone_mood = 10.0
	sim.tick = ParkSim.DAY_TICKS - 1
	sim.step()
	ok(sim.tree.facts["mood_day"] == 10.0, "a 10-mood day end is noted as it is")

	# A sent thief walking out the gate with loot: the host's sent_by tells its sender, the host's own tree isn't touched.
	var got := false
	for s in 20:
		sim = quiet(2 + s)
		sim.send("thief", "a")
		while sim.tick < ParkSim.DAY_TICKS and not sim.sent_by("a")["got_away"]:
			sim.step()
		if sim.sent_by("a")["got_away"]:
			got = sim.ledger.get("a", 0) > 0 and not sim.sent_by("b")["got_away"] and not sim.tree.got_away
			break
	ok(got, "a thief out the gate with loot sets got_away for its sender")

	# A thief still inside with loot when the day ends doesn't count.
	var inside := false
	for s in 40:
		sim = quiet(100 + s)
		sim.send("thief", "a")
		while sim.tick < ParkSim.DAY_TICKS and (find(sim, "thief").is_empty() or find(sim, "thief")["loot"] == 0):
			sim.step()
		if not find(sim, "thief").is_empty() and find(sim, "thief")["loot"] > 0 and not sim.sent_by("a")["got_away"]:
			sim.new_day()
			inside = sim.ledger.get("a", 0) > 0 and not sim.sent_by("a")["got_away"]
			break
	ok(inside, "a thief still inside at day end gets its loot home but doesn't count as got_away")

	# Your own avatar stealing and walking out doesn't count.
	sim = quiet(4)
	sim.join_avatar("me", Palette.CREAM)
	var a := sim.avatar("me")
	a["kind"] = "thief"
	a["loot"] = 30
	a["cell"] = sim._entrance
	sim.step_avatars()
	ok(sim.ledger.get("me", 0) == 30 and not sim.sent_by("me")["got_away"], "an avatar's own theft isn't got_away")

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

	# Only real players count: a bot friend's thief caught leaves caught false.
	var bot_caught := false
	for s in 40:
		sim = quiet(700 + s)
		sim.bots = ["Mia"]
		sim.send("thief", "Mia")
		while sim.tick < ParkSim.DAY_TICKS and (find(sim, "thief").is_empty() or find(sim, "thief")["crimes"] == 0):
			sim.step()
		if not find(sim, "thief").is_empty():
			bot_caught = not sim.accuse(find(sim, "thief")["id"])["wrongful"] and not sim.tree.caught
			break
	ok(bot_caught, "catching a bot friend's thief isn't a catch")

	# A real player's avatar banned with evidence sets caught.
	sim = quiet(5)
	sim.bots = ["Mia"]
	sim.join_avatar("Rae", Palette.CREAM)
	sim.avatar("Rae")["kind"] = "thief"
	sim.avatar("Rae")["crimes"] = 1
	ok(not sim.accuse_avatar("Rae", 1)["wrongful"] and sim.tree.caught, "banning a real player's avatar sets caught")

	# The tree goes into the save and comes back.
	var m := ParkMap.new()
	m.start_small()
	m.money = 1 << 30
	m.place("zoo_gate", Vector2i(4, 11))
	sim = ParkSim.new(m, 1)
	sim.tree.got_away_pending = "Hana"  # a notice not yet seen survives the save too
	sim.tree.caught = true
	sim.tree.note_day(72.0)
	sim.tree.note_level(3)
	sim.tree.opened.append("park")
	ok(sim.tree.claim("park_lv2") and sim.tree.points == 1, "a node bought before the save")
	Buildings.use("park")  # parks save in the neutral pack now; a theme save would be migrated into the tree (TREE3)
	sim.tree.update(m)  # the open missions note what's built (the restore's load_map does too)
	var d :=SaveGame.from_text(SaveGame.to_text(SaveGame.pack(m, sim, 2, [])))
	var m2 := ParkMap.new()
	var back := SaveGame.restore(d, m2)
	ok(back.tree.state() == sim.tree.state(), "the tree survives a save and load")
	d.erase("tree")
	var fresh := ParkTree.new()
	fresh.update(m)
	ok(SaveGame.restore(d, ParkMap.new()).tree.state() == fresh.state(), "an old save without a tree starts it fresh")
	done()
