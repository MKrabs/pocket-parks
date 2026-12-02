extends SceneTree
# Showcase (NEW2): the "Plant a tree beside a path" goal is open and a tree already stands by the path, yet the pin stays
# open (empty dot). After SHOW_HOLD (10) s a new tree goes up beside the path and the pin turns claimable (glows).
# ./gd shot shots/NEW2.png 12 res://tests/show_built_after.gd

var main: Node2D
var _t := 0.0
var _built := false

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.run_down = true
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	var map: ParkMap = main.zoo.map
	var sim: ParkSim = main.sim
	map.money = 1 << 30
	map.place("park_tree", Vector2i(12, 10))  # the old tree, already by the path
	for x: int in main.SEED_GAPS:
		map.place("park_path", Vector2i(x, 11))
	map.money = 500
	sim.money = 500
	sim.load_map(map)
	sim.repair(main.SEED[0][1])
	sim.tree.update(map, sim)
	sim.tree.claim("start_gate", sim)
	sim.tree.claim("start_path", sim)
	map.place("park_cart", Vector2i(13, 12))  # built after the snack goal opened: it counts
	sim.money = map.money
	sim.load_map(map)
	sim.tree.update(map, sim)
	sim.tree.claim("start_snack", sim)
	sim.open_park()
	sim.tree.update(map, sim)
	sim.tree.claim("start_open", sim)
	main.zoo.rebuild()

func _process(delta: float) -> bool:
	_t += delta
	if _t > main.SHOW_HOLD and not _built:
		_built = true
		main.zoo.selected = "park_tree"
		main.zoo.on_click(Vector2i(14, 12))  # the player plants a new tree beside the path
		main.zoo.selected = ""
	return false
