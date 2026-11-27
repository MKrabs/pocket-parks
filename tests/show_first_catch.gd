extends SceneTree
# Mid-intermission of the first catch: a guard has just caught a hooligan; the shot lands in the hold.
# ./gd shot shots/CATCH1.png 8 res://tests/show_first_catch.gd

var main: Node2D
var _t := 0.0
var _fired := false

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	_t += delta
	if _t >= 6.0 and not _fired:
		_fired = true
		var sim: ParkSim = main.sim
		var cell: Vector2 = sim.staff[0]["pos"] + Vector2(1, 0) if not sim.staff.is_empty() else Vector2(8, 8)
		sim.arrests.append({"tick": sim.tick, "pos": cell, "guard": 0 if not sim.staff.is_empty() else -1,
			"amount": 30, "wrongful": false, "kind": "hooligan"})
	return false
