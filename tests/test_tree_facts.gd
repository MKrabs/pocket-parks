extends SceneTree
# The six fact missions fed by the real game paths (never note() by hand): hiring a guard, a day's lovely strolls
# and guests, fines from a catch, visiting a bot park and sending people into it. Each ends claimable.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

## The node's chapter open and its parents claimed, so only its quest decides.
func claimable(tree: ParkTree, id: String) -> bool:
	if not "park" in tree.opened:
		tree.opened.append("park")
	for p: String in ParkTree.node(id)["parents"]:
		if not p in tree.claimed:
			tree.claimed.append(p)
	return tree.state_of(id) == "claimable"

## Gate, a 12-tile path lined with trees to a stand at (13,7): every walk to it is a lovely stroll.
func leafy() -> ParkMap:
	var m := ParkMap.new()
	m.money = 1 << 30
	m.place("zoo_gate", Vector2i(0, 7))
	for x in range(1, 13):
		m.place("path", Vector2i(x, 7))
		m.place("tree", Vector2i(x, 5))
		m.place("tree", Vector2i(x, 9))
	m.place("snack_stand", Vector2i(13, 7))
	m.money = 500
	return m

func _init() -> void:
	# hired: a janitor isn't a guard; hiring a guard is.
	var sim := ParkSim.new(leafy(), 1)
	ok(sim.hire("janitor") and not claimable(sim.tree, "park_guard"), "a janitor doesn't do 'Hire a guard'")
	ok(sim.hire("guard") and claimable(sim.tree, "park_guard"), "hiring a guard makes 'Hire a guard' claimable")

	# strolls + guests_day: a busy leafy day, noted at the day's end only.
	sim = ParkSim.new(leafy(), 3)
	sim._appeal = 1000.0  # a crowd at the gate every tick
	for i in ParkSim.DAY_TICKS - 1:
		sim.step()
	ok(not sim.tree.facts.has("strolls") and not sim.tree.facts.has("guests_day"), "nothing noted before the day ends")
	sim.step()
	print("day: %d lovely strolls, %d guests" % [sim.lovely_today, sim.spawned])
	ok(sim.tree.facts.get("strolls", 0.0) == sim.lovely_today, "the day's lovely strolls are noted")
	ok(sim.tree.facts.get("guests_day", 0.0) == sim.spawned, "the day's guests are noted")
	ok(claimable(sim.tree, "park_strolls"), "10 lovely strolls in a day: claimable")
	ok(claimable(sim.tree, "park_guests"), "200 guests in a day: claimable")
	sim.new_day()
	ok(sim.lovely_today == 0, "a new morning counts strolls from zero")

	# fines: an accused thief with crimes pays BASE_FINE × crimes, added up across catches.
	sim = ParkSim.new(leafy(), 1)
	var total := 0
	while total < 500:
		sim.send("thief", "Rival")
		var thieves: Array[Dictionary] = []
		while thieves.is_empty():  # through the gate queue
			sim.step()
			thieves = sim.guests.filter(func(x: Dictionary) -> bool: return x["kind"] == "thief")
		var g: Dictionary = thieves[0]
		g["crimes"] = 1
		total += int(sim.accuse(g["id"])["fine"])
	ok(sim.tree.facts.get("fines", 0.0) == total, "fines add up: %d" % total)
	ok(claimable(sim.tree, "park_fines"), "$500 in fines: claimable")

	# visited + sent: through main, into a bot park.
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(main)
	await process_frame
	main.bots = false
	var tree: ParkTree = main.sim.tree
	main.sim.money = 1000
	main.visit({"name": "Test Park", "theme": "zoo", "seed": 11, "size": "small", "guards": 0})
	ok(claimable(tree, "park_visit"), "visiting a bot park makes 'Visit a park' claimable")
	var sent := 0
	var refused := 0
	for i in ParkSim.DAY_TICKS:  # the send limit (4 inside at level 1) frees up as guests leave
		if sent == 5:
			break
		if main.send("guest"):
			sent += 1
			ok(claimable(tree, "park_send") == (sent == 5), "%d sent: claimable only at 5" % sent)
		else:
			refused += 1
		main.step_world()
	ok(sent == 5 and tree.facts["sent"] == 5.0, "5 sends counted, %d refused ones not" % refused)
	main.queue_free()
	done()
