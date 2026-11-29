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

	# placement: against the edge of the side with more room, enters from there, inside the safe area, clear of the spot
	var safe := Rect2(24, 96, 1232, 474)
	var size := Vector2(300, 200)
	var p := InsetPanel.place(Vector2(300, 360), size, safe)
	ok(p["from"] == Vector2.RIGHT and p["rect"].end.x == safe.end.x, "catch on the left → panel at the right edge, from the right")
	p = InsetPanel.place(Vector2(1000, 360), size, safe)
	ok(p["from"] == Vector2.LEFT and p["rect"].position.x == safe.position.x, "catch on the right → panel at the left edge")
	p = InsetPanel.place(Vector2(735, 358), size, safe)  # the owner's demo: a thief just right of the middle
	ok(p["from"] == Vector2.LEFT and p["rect"].end.x <= 400.0, "a catch just right of the middle → at the left edge, not beside it")
	p = InsetPanel.place(Vector2(400, 300), size, safe)
	ok(is_equal_approx(p["rect"].get_center().y, 300.0), "level with the spot when there's room")
	p = InsetPanel.place(Vector2(1260, 110), size, safe)
	ok(p["from"] == Vector2.LEFT and safe.encloses(p["rect"]), "near the top-right corner: on the left, kept on screen")
	p = InsetPanel.place(Vector2(30, 700), size, safe)
	ok(p["from"] == Vector2.RIGHT and safe.encloses(p["rect"]), "near the bottom-left: on the right, kept on screen")
	var small := Rect2(0, 0, 400, 600)  # too narrow to sit beside: goes to the far top or bottom edge
	p = InsetPanel.place(Vector2(200, 150), size, small)
	ok(p["from"] == Vector2.DOWN and p["rect"].end.y == 600.0, "no room beside → bottom edge, from the bottom")
	var never_over := true
	for sz: Vector2 in [Vector2(1232, 474), Vector2(1500, 600), Vector2(900, 560)]:  # other window sizes
		var sa := Rect2(Vector2(24, 96), sz)
		for x in range(0, int(sz.x) + 49, 40):
			for y in range(96, int(sz.y) + 97, 30):
				var t := Vector2(x, y)
				var r: Rect2 = InsetPanel.place(t, size, sa)["rect"]
				never_over = never_over and not r.grow(InsetPanel.CLEAR * 0.5).has_point(t) and sa.encloses(r)
	ok(never_over, "never over the catch, always inside the safe area, at several screen sizes")

	# the frame: random per seed, a trapezoid/parallelogram (4) or an irregular 6–12-gon, simple, inside its box
	var kinds := {}
	var shapes_ok := true
	for seed in 60:
		var sh := InsetPanel.comic_shape(size, seed)
		kinds[sh.size()] = true
		var box := Rect2(Vector2.ZERO, size).grow(0.5)
		var inside := sh.size() == 4 or (sh.size() >= 6 and sh.size() <= 12)
		for q in sh:
			inside = inside and box.has_point(q)
		var area := 0.0
		for i in sh.size():
			area += sh[i].cross(sh[(i + 1) % sh.size()])
		shapes_ok = shapes_ok and inside and absf(area) * 0.5 > size.x * size.y * 0.75 \
			and Geometry2D.triangulate_polygon(sh).size() > 0 and Geometry2D.is_point_in_polygon(size * 0.5, sh)
	ok(shapes_ok, "every frame is a simple 4- or 6–12-sided polygon covering most of its box")
	ok(kinds.has(4) and kinds.size() >= 4, "seeds give different shapes")
	ok(InsetPanel.comic_shape(size, 7) == InsetPanel.comic_shape(size, 7), "same seed, same shape")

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
