extends SceneTree
# The first catch, repeatable: first_caught is reset and a catch fires next to a guard every CYCLE s, cycling the four
# crime kinds (hooligan, thief, spy, litterbug). The first fires at 4.7 s.
# ./gd shot shots/CATCH1.png 7 res://tests/show_first_catch.gd   (mid-panel, hooligan)
# ./gd demo res://tests/show_first_catch.gd                      (watch it loop)

const CYCLE := 8.0
const KINDS := ["hooligan", "thief", "spy", "litterbug"]
var main: Node2D
var _t := 0.0
var _next := 4.7  # whole-second shots land 0.3 s in (the reaction) or 2.3 s in (the panel)
var _n := 0

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	_t += delta
	if _t < _next:
		return false
	_next += CYCLE
	var sim: ParkSim = main.sim
	sim.first_caught = false
	var g := _n % 2 if sim.staff.size() > 1 else (0 if not sim.staff.is_empty() else -1)
	var cell: Vector2 = sim.staff[g]["pos"] + Vector2(1, 0) if g >= 0 else Vector2(8 + _n % 3 * 4, 8)
	sim.arrests.append({"tick": sim.tick, "pos": cell, "guard": g, "amount": 30, "wrongful": false,
		"kind": KINDS[_n % KINDS.size()]})
	_n += 1
	return false
