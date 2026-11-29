extends SceneTree
# Back home, a thief we sent got away from Hana's park: the notice slides in and its bubble pops. It closes itself
# every CYCLE s (as if clicked) and comes back, so it loops.
# ./gd shot shots/TREE5.png 2 res://tests/show_got_away.gd

const CYCLE := 4.0
var main: Node2D
var _t := 0.0

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	_t += delta
	var sim: ParkSim = main.sim
	if sim and not main.got_away.is_open():
		sim.tree.got_away = false
		sim.tree.escaped("Hana")
	if _t >= CYCLE:
		_t = 0.0
		main.got_away.close()
	return false
