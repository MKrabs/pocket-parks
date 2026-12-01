extends SceneTree
# Missions count only what's built after their node opened (NEW2): on the start map the snack cart and tree goals wait
# for a new one, through a save; the tree's build quests do the same; a claimed mission stays claimed.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func put(map: ParkMap, id: String, cell: Vector2i) -> void:
	map.money = 1 << 30
	var tree := map.tree
	map.tree = null  # no tree limits: kiosk and café are bigger-stand variants
	ok(map.place(id, cell), "placed %s at %s" % [id, cell])
	map.tree = tree

## Save and load the park: the restored map and sim.
func reload(map: ParkMap, sim: ParkSim) -> Array:
	var m := ParkMap.new()
	var s := SaveGame.restore(SaveGame.from_text(SaveGame.to_text(SaveGame.pack(map, sim, 1, []))), m)
	return [m, s]

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	var map: ParkMap = main.zoo.map
	var sim: ParkSim = main.sim
	var t := sim.tree
	# The start map, with a shop already by the path and a tree beside it (as an older park had them).
	put(map, "park_cart", Vector2i(13, 12))
	put(map, "park_tree", Vector2i(12, 10))
	for x: int in main.SEED_GAPS:
		put(map, "park_path", Vector2i(x, 11))
	sim.load_map(map)
	sim.repair(main.SEED[0][1])
	t.update(map, sim)
	ok(t.claim("start_gate", sim) and t.claim("start_path", sim), "gate and path: these use what's there")
	t.update(map, sim)
	ok(t.state_of("start_snack") == "open", "the cart that was already there doesn't count")

	var r := reload(map, sim)  # a save in between
	map = r[0]
	sim = r[1]
	t = sim.tree
	t.update(map, sim)
	ok(t.state_of("start_snack") == "open", "still not met after a save")
	put(map, "park_kiosk", Vector2i(10, 12))
	sim.load_map(map)
	t.update(map, sim)
	ok(t.state_of("start_snack") == "claimable", "a new shop by the path does it")
	ok(t.claim("start_snack", sim), "snack cart claimed")
	sim.open_park()
	t.update(map, sim)
	ok(t.claim("start_open", sim), "gate opened")
	t.update(map, sim)
	ok(t.state_of("start_tree") == "open", "the tree that was already by the path doesn't count")
	r = reload(map, sim)
	map = r[0]
	sim = r[1]
	t = sim.tree
	t.update(map, sim)
	ok(t.state_of("start_tree") == "open", "nor after a save")
	put(map, "park_tree", Vector2i(14, 12))
	sim.load_map(map)
	t.update(map, sim)
	ok(t.state_of("start_tree") == "claimable", "a new tree beside the path does it")
	ok(t.claim("start_tree", sim) and not t.before.has("start_tree"), "claimed: its note goes")

	# The tree's build quests: 6 different types, only the ones built after Your park opened.
	t.note("book", 1)
	ok(t.claim("start_book", sim) and t.before.has("park_types"), "Your park opens: Variety notes what's there")
	var types := {}
	for o: Vector2i in map.buildings:
		if Buildings.get_def(map.buildings[o])["role"] in ["attraction", "shop", "decor"]:
			types[map.buildings[o]] = true
	ok(types.size() >= 4, "the park already has %d types" % types.size())
	t.update(map, sim)
	ok(t.state_of("park_types") == "open", "they don't count")
	var spots := {"park_pond": Vector2i(4, 13), "park_cart": Vector2i(7, 13), "park_bench": Vector2i(8, 13),
		"park_tree": Vector2i(9, 13), "park_kiosk": Vector2i(12, 13)}
	for id: String in spots:
		put(map, id, spots[id])
	t.update(map, sim)
	ok(t.state_of("park_types") == "open", "5 new types aren't 6")
	r = reload(map, sim)
	map = r[0]
	sim = r[1]
	t = sim.tree
	put(map, "park_cafe", Vector2i(5, 5))
	t.update(map, sim)
	ok(t.state_of("park_types") == "claimable", "the 6th new one after a save does it")

	# A claimed mission stays claimed: an old save's tree with nothing noted.
	var d := t.state()
	d.erase("before")
	var old := ParkTree.of(d)
	old.claimed.append("park_types")
	old.update(map, sim)
	ok(old.state_of("park_types") == "claimed", "a claimed mission stays claimed")
	ok(old.state_of("start_snack") == "claimed", "ch. 1 too")
	done()
