extends SceneTree
# First catch: the slow-down curve and its restore, the inset's placement, fires once per park on a real catch, saved.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	# the curve: 1 → SLOW → 1, never outside; the panel is in only between the reaction and the ease back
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
	ok(FirstCatch.slide_at(FirstCatch.REACT * 0.5) == 0.0, "the reaction comes first, no panel yet")
	ok(FirstCatch.slide_at(FirstCatch.REACT + FirstCatch.SLIDE + 0.1) == 1.0, "then the panel is in")
	ok(FirstCatch.slide_at(FirstCatch.OUT) == 0.0 and FirstCatch.scale_at(FirstCatch.OUT) == FirstCatch.SLOW,
		"the panel is out before the park speeds up")
	ok(FirstCatch.REACT + FirstCatch.SLIDE + FirstCatch.PANEL <= FirstCatch.OUT, "panel holds its full time")

	# placement: beside the spot on the empty side, enters from that side, inside the safe area, never over the spot
	var safe := Rect2(24, 96, 1232, 474)
	var size := Vector2(300, 200)
	var p := InsetPanel.place(Vector2(300, 360), size, safe)
	ok(p["from"] == Vector2.RIGHT and p["rect"].position.x >= 300.0, "catch on the left → panel on the right, from the right")
	p = InsetPanel.place(Vector2(1000, 360), size, safe)
	ok(p["from"] == Vector2.LEFT and p["rect"].end.x <= 1000.0, "catch on the right → panel on the left, from the left")
	p = InsetPanel.place(Vector2(1260, 110), size, safe)
	ok(p["from"] == Vector2.LEFT and safe.encloses(p["rect"]), "near the top-right corner: on the left, kept on screen")
	p = InsetPanel.place(Vector2(30, 700), size, safe)
	ok(p["from"] == Vector2.RIGHT and safe.encloses(p["rect"]), "near the bottom-left: on the right, kept on screen")
	var small := Rect2(0, 0, 400, 600)  # too narrow to sit beside: goes above or below
	p = InsetPanel.place(Vector2(200, 150), size, small)
	ok(p["from"] == Vector2.DOWN and p["rect"].position.y > 150.0, "no room beside → below, from the bottom")
	var never_over := true
	for x in range(0, 1281, 80):
		for y in range(0, 721, 60):
			var t := Vector2(x, y)
			var r: Rect2 = InsetPanel.place(t, size, safe)["rect"]
			never_over = never_over and not r.has_point(t) and safe.encloses(r)
	ok(never_over, "never over the catch, always inside the safe area")

	# fires on the first real catch, once; the player's speed is never touched, only multiplied
	var m := ParkMap.new()
	m.start_small()
	var sim := ParkSim.new(m, 1)
	var fc := FirstCatch.new()
	fc.sim = sim
	root.add_child(fc)
	sim.arrests.append({"tick": 0, "pos": Vector2(5, 5), "guard": -1, "amount": -10, "wrongful": true})
	fc.step(0.1)
	ok(not fc.active and fc.scale() == 1.0, "a wrongful arrest isn't a catch")
	sim.arrests.append({"tick": 1, "pos": Vector2(5, 5), "guard": -1, "amount": 40, "wrongful": false, "kind": "thief"})
	fc.step(0.1)
	ok(fc.active and sim.first_caught and sim.arrests[-1].get("held", false), "the first real catch starts it")
	for i in 10:
		fc.step(0.1)
	ok(fc.scale() == FirstCatch.SLOW and fc.panel.slide == 1.0, "slow, panel in")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	var at := fc.t
	fc._input(wheel)
	ok(fc.t == at, "the mouse wheel doesn't skip it")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	fc._input(click)
	ok(fc.t >= FirstCatch.OUT - FirstCatch.SLIDE, "a click skips to the slide out")
	for i in 30:
		fc.step(0.1)
	ok(not fc.active and fc.scale() == 1.0 and fc.panel.slide == 0.0, "back to full speed, panel gone")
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
