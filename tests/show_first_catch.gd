extends SceneTree
# The first catch, repeatable: SHOW_HOLD (10) s after a scene ends first_caught is reset, the camera eases in on a guard
# closing in, then the catch lands next to it, cycling the four crime kinds (hooligan, thief, spy, litterbug). The
# bubbles click themselves every SHOW_HOLD s, so it loops on its own. The first approach starts at 10 s, its catch at 11.2 s.
# ./gd shot shots/CATCH1.png 14 res://tests/show_first_catch.gd   (frozen: picture and first bubble, hooligan)
# ./gd demo res://tests/show_first_catch.gd                       (watch it loop)

const NEAR := 1.2  # s from the approach to the catch
const KINDS := ["hooligan", "thief", "spy", "litterbug"]
var main: Node2D
var _t := 0.0
var _next := 0.0
var _catch_at := INF
var _click := 0.0
var _n := 0

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	main = load("res://main.gd").new()
	_next = main.SHOW_HOLD
	root.add_child.call_deferred(main)

func _process(delta: float) -> bool:
	_t += delta
	var first: FirstCatch = main.first
	var sim: ParkSim = main.sim
	if first.waiting():
		_click += delta
		if _click >= main.SHOW_HOLD:
			_click = 0.0
			first.advance()
	if _guard() < 0:
		sim.money += 200
		sim.hire("guard")  # the start park has none: a guard makes it a catch, not an accusation
	if first.phase != "" or _catch_at < INF:  # a scene is on: the next one comes a hold after it ends
		_next = _t + main.SHOW_HOLD
	elif _t >= _next:
		sim.first_caught = false
		first.expect(-1, _guard(), _cell())
		_catch_at = _t + NEAR
	if _t >= _catch_at:
		_catch_at = INF
		var cell := _cell()
		var near := Vector2i(-1, -1)
		for o: Vector2i in main.zoo.map.buildings:
			if "path" in str(main.zoo.map.buildings[o]):
				continue
			if near.x < 0 or Vector2(o).distance_to(cell) < Vector2(near).distance_to(cell):
				near = o
		sim.arrests.append({"tick": sim.tick, "pos": cell, "guard": _guard(), "amount": 30, "wrongful": false,
			"kind": KINDS[_n % KINDS.size()], "origin": near})
		_n += 1
	return false

func _guard() -> int:
	var sim: ParkSim = main.sim
	for i in sim.staff.size():
		if sim.staff[i]["kind"] == "guard":
			return i
	return -1

func _cell() -> Vector2:
	var g := _guard()
	return main.sim.staff[g]["pos"] + Vector2(1, 0) if g >= 0 else Vector2(8 + _n % 3 * 4, 8)
