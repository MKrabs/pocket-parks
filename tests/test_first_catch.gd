extends SceneTree
# First catch: the slow-down curve and its restore, fires once per park on a real catch (not a wrongful one), saved.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	# the curve: 1 → SLOW → 1, never outside, and the camera weight follows it
	var end := FirstCatch.EASE_IN + FirstCatch.HOLD + FirstCatch.EASE_OUT
	ok(FirstCatch.scale_at(0.0) == 1.0, "starts at full speed")
	ok(is_equal_approx(FirstCatch.scale_at(FirstCatch.EASE_IN), FirstCatch.SLOW), "down to 0.1× after the ease in")
	ok(FirstCatch.scale_at(FirstCatch.EASE_IN + FirstCatch.HOLD * 0.5) == FirstCatch.SLOW, "holds at 0.1×")
	ok(FirstCatch.scale_at(end) == 1.0 and FirstCatch.scale_at(end + 5.0) == 1.0, "back to full speed after")
	var prev := 1.0
	var mono := true
	for i in 21:
		var s := FirstCatch.scale_at(FirstCatch.EASE_IN * i / 20.0)
		mono = mono and s <= prev and s >= FirstCatch.SLOW
		prev = s
	ok(mono, "eases down smoothly, no overshoot")
	ok(FirstCatch.weight_at(0.0) == 0.0 and is_equal_approx(FirstCatch.weight_at(FirstCatch.EASE_IN + 0.1), 1.0)
		and FirstCatch.weight_at(end) == 0.0, "camera weight: 0 → 1 → 0")

	# fires on the first real catch, once; the player's speed is never touched, only multiplied
	var m := ParkMap.new()
	m.start_small()
	var sim := ParkSim.new(m, 1)
	var fc := FirstCatch.new()
	fc.sim = sim
	fc.cam = Camera2D.new()
	root.add_child(fc)
	fc.cam.position = Vector2(100, 50)
	sim.arrests.append({"tick": 0, "pos": Vector2(5, 5), "guard": -1, "amount": -10, "wrongful": true})
	fc.step(0.1)
	ok(not fc.active and fc.scale() == 1.0, "a wrongful arrest isn't a catch")
	sim.arrests.append({"tick": 1, "pos": Vector2(5, 5), "guard": -1, "amount": 40, "wrongful": false, "kind": "thief"})
	fc.step(0.1)
	ok(fc.active and sim.first_caught and sim.arrests[-1].get("held", false), "the first real catch starts it")
	for i in 10:
		fc.step(0.1)
	ok(fc.scale() == FirstCatch.SLOW and fc.cam.position.distance_to(IsoGrid.project(Vector2(5, 5))) < 20.0
		and is_equal_approx(fc.cam.zoom.x, FirstCatch.ZOOM), "slow, camera on the catch")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	fc._input(click)
	ok(fc.t >= FirstCatch.EASE_IN + FirstCatch.HOLD, "a click skips to the ease back")
	for i in 20:
		fc.step(0.1)
	ok(not fc.active and fc.scale() == 1.0 and fc.cam.position == Vector2(100, 50) and fc.cam.zoom == Vector2.ONE,
		"back to full speed, camera where the player had it")
	sim.arrests.append({"tick": 2, "pos": Vector2(6, 5), "guard": -1, "amount": 40, "wrongful": false, "kind": "spy"})
	fc.step(0.1)
	ok(not fc.active, "only once per park")

	# saved: a loaded park that had its first catch never plays it again
	m.money = 100
	var d := SaveGame.from_text(SaveGame.to_text(SaveGame.pack(m, sim, 1, [])))
	var sim2 := SaveGame.restore(d, ParkMap.new())
	ok(sim2.first_caught, "first_caught survives save and load")
	var d0 := d.duplicate()
	d0.erase("first_caught")
	ok(not SaveGame.restore(d0, ParkMap.new()).first_caught, "an older save hasn't had it yet")
	done()
