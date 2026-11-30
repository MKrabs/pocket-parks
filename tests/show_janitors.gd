extends SceneTree
# Ten janitors in a park with litter on every path: they fan out, each to its own spot, instead of walking as one
# group. Whenever the paths are nearly clean, every path tile gets littered again, so it loops.
# ./gd shot shots/FIX6.png 6 res://tests/show_janitors.gd
# ./gd demo res://tests/show_janitors.gd

var main: Node2D
var _ready := false

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	main.bots = false
	root.add_child.call_deferred(main)

func _process(_delta: float) -> bool:
	if not main.is_node_ready():
		return false
	var sim: ParkSim = main.sim
	if not _ready:
		_ready = true
		var map: ParkMap = main.zoo.map
		var money := sim.money
		map.money = 1 << 20
		for ring in 2:  # widen the start park's paths into a small plaza, so there's room to spread out
			for c: Vector2i in sim._paths.duplicate():
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if map.place("path", c + d):
						sim._paths.append(c + d)
		sim.load_map(map)
		main.zoo.rebuild()
		sim.money = money + 1000
		map.money = sim.money
		main.cam.zoom = Vector2.ONE * 1.6
		main.cam.position = IsoGrid.project(Vector2(sim._paths[sim._paths.size() / 2]))
		for i in 10:
			sim.hire("janitor")
	if sim.litter.size() < 4:
		for c: Vector2i in sim._paths:
			if c != sim._entrance:
				sim.litter[c] = true
	return false
