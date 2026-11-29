extends SceneTree
# First catch: the speed and camera curves (approach, freeze, restore), the effect freezing at its peak, the bubble pop,
# the split view, the camera framing, the steps, the headline, the trigger, click-through, once per park, saved.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	# speed: 1 → NEAR while the guard closes in, → 0 (a freeze) at the catch, back to 1 after the out
	ok(FirstCatch.speed_at("near", 0.0) == 1.0, "starts at full speed")
	ok(is_equal_approx(FirstCatch.speed_at("near", FirstCatch.EASE_IN), FirstCatch.NEAR), "slows while the guard closes in")
	ok(FirstCatch.speed_at("catch", 0.0, FirstCatch.NEAR) == FirstCatch.NEAR, "the catch picks up where the approach was")
	ok(FirstCatch.speed_at("catch", FirstCatch.REACT) == 0.0 and FirstCatch.speed_at("catch", 60.0) == 0.0, "frozen until the clicks")
	ok(FirstCatch.speed_at("out", FirstCatch.OUT * 0.5, 0.0) == 0.0, "still frozen while everything animates out")
	ok(FirstCatch.speed_at("out", FirstCatch.OUT + FirstCatch.EASE_OUT, 0.0) == 1.0 and FirstCatch.speed_at("", 3.0) == 1.0,
		"then back to the player's speed")
	var prev := 2.0
	var mono := true
	for i in 41:
		var s := FirstCatch.speed_at("out", (FirstCatch.OUT + FirstCatch.EASE_OUT) * (40 - i) / 40.0, 0.0)
		mono = mono and s <= prev and s >= 0.0
		prev = s
	ok(mono, "eases back smoothly, no overshoot")
	ok(FirstCatch.cam_at("near", FirstCatch.EASE_IN) == 1.0 and FirstCatch.cam_at("catch", 0.0, 0.0) == 0.0
		and FirstCatch.cam_at("catch", FirstCatch.EASE_IN, 0.0) == 1.0, "the camera eases in (also for an accusation)")
	ok(FirstCatch.cam_at("out", FirstCatch.OUT, 1.0) == 1.0 and FirstCatch.cam_at("out", FirstCatch.OUT + FirstCatch.EASE_OUT, 1.0) == 0.0,
		"and back to the player's camera after the out")

	# the effect plays to 90% and holds there; the bubble pops with an overshoot
	ok(Effect.progress(0.0, 0.5) == 0.0 and is_equal_approx(Effect.progress(0.5, 0.5), 0.9), "effect reaches its peak at 90%")
	ok(is_equal_approx(Effect.progress(30.0, 0.5), 0.9), "and freezes there")
	ok(Effect.progress(0.25, 0.5) > 0.45 and Effect.progress(0.25, 0.5) < 0.9, "eases out on the way")
	ok(SpeechBubble.pop_at(0.0) == 0.0 and is_equal_approx(SpeechBubble.pop_at(SpeechBubble.POP), 1.0)
		and SpeechBubble.pop_at(SpeechBubble.POP * 0.6) > 1.0, "bubble pops in with a little overshoot")

	# split view: the panel takes the half away from the action, enters from that half's outer edge
	var safe := Rect2(24, 96, 1232, 474)
	var p := InsetPanel.place(true, safe)
	ok(p["from"] == Vector2.LEFT and p["rect"].position.x == safe.position.x and p["rect"].end.x < safe.get_center().x,
		"action on the right → panel in the left half, from the left")
	p = InsetPanel.place(false, safe)
	ok(p["from"] == Vector2.RIGHT and p["rect"].end.x == safe.end.x and p["rect"].position.x > safe.get_center().x,
		"action on the left → panel in the right half, from the right")
	ok(safe.encloses(p["rect"]) and p["rect"].size.y == safe.size.y, "inside the safe area, full height")
	var at := Vector2(safe.position.x + safe.size.x * 0.75, safe.get_center().y)
	ok(not InsetPanel.place(true, safe)["rect"].has_point(at), "never over the action's spot")
	# framing: the world point lands on its half's centre at the zoom
	var w := Vector2(312, -40)
	var view := Vector2(1280, 720)
	var c := FirstCatch.frame(w, at, view, 1.8)
	ok(((w - c) * 1.8 + view * 0.5).distance_to(at) < 0.01, "camera puts the action centred in its half")

	# the frame: random per seed, a trapezoid/parallelogram (4) or an irregular 6–12-gon, simple, inside its box
	var size := Vector2(600, 474)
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

	# steps and the headline
	var st := Steps.new(["a", "b"] as Array[String])
	ok(st.current() == "a" and not st.last() and not st.next() and st.current() == "b" and st.last() and st.next(),
		"steps: one line per click, done after the last")
	ok(FirstCatch.headline("thief", "snack stand") == "The snack stand was robbed!"
		and FirstCatch.headline("hooligan", "fence") == "Graffiti on the fence!", "headline names the building")

	# a guard closing in on a wanted actor starts the approach; it got away → ease back, not marked
	var m := ParkMap.new()
	m.start_small()
	var sim := ParkSim.new(m, 1)
	var fc := FirstCatch.new()
	fc.sim = sim
	fc.map = m
	root.add_child(fc)
	sim.staff.append({"kind": "guard", "pos": Vector2(5, 5), "level": 1, "path": []})
	sim.guests.append({"id": 900, "kind": "thief", "pos": Vector2(7, 5), "wanted": true, "state": "walk"})
	fc.step(0.1)
	ok(fc.phase == "near" and fc.scale() < 1.0, "a guard closing in starts the slowdown")
	sim.guests.pop_back()
	fc.step(0.1)
	ok(fc.phase == "out" and not sim.first_caught, "it got away: eases back, doesn't count")
	for i in 30:
		fc.step(0.1)
	ok(fc.phase == "" and fc.scale() == 1.0, "back to normal")

	sim.arrests.append({"tick": 0, "pos": Vector2(5, 5), "guard": -1, "amount": -10, "wrongful": true})
	fc.step(0.1)
	ok(fc.phase == "", "a wrongful arrest isn't a catch")
	var origin: Vector2i = m.buildings.keys()[0] if not m.buildings.is_empty() else Vector2i(-1, -1)
	sim.arrests.append({"tick": 1, "pos": Vector2(5, 5), "guard": 0, "amount": 40, "wrongful": false, "kind": "thief",
		"origin": origin})
	fc.step(0.1)
	ok(fc.phase == "catch" and sim.first_caught and sim.arrests[-1].get("held", false), "the first real catch starts it")
	ok(fc.steps.lines.size() == 3 and "Your guard caught the thief: +$40." in fc.steps.current(), "says what happened")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	fc._input(click)
	ok(fc.steps.at == 0, "a click before the bubble is up does nothing")
	for i in 10:
		fc.step(0.1)
	ok(fc.scale() == 0.0 and fc.panel.slide == 1.0 and fc.waiting(), "frozen, picture in, waiting for a click")
	for i in 50:
		fc.step(0.1)
	ok(fc.phase == "catch", "it waits for the player, however long")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	fc._input(wheel)
	ok(fc.steps.at == 0, "the mouse wheel doesn't advance")
	fc._input(click)
	fc._input(click)
	ok(fc.steps.at == 2 and fc.phase == "catch", "clicks step through the bubbles")
	fc._input(click)
	ok(fc.phase == "out", "the last click closes")
	for i in 30:
		fc.step(0.1)
	ok(fc.phase == "" and fc.scale() == 1.0 and fc.panel.slide == 0.0, "back to full speed, all gone")
	sim.arrests.append({"tick": 2, "pos": Vector2(6, 5), "guard": -1, "amount": 40, "wrongful": false, "kind": "spy"})
	fc.step(0.1)
	ok(fc.phase == "", "only once per park")

	# saved: a loaded park that had its first catch never plays it again
	m.money = 100
	var d := SaveGame.from_text(SaveGame.to_text(SaveGame.pack(m, sim, 1, [])))
	var sim2 := SaveGame.restore(d, ParkMap.new())
	ok(sim2.first_caught, "first_caught survives save and load")
	var d0 := d.duplicate()
	d0.erase("first_caught")
	ok(not SaveGame.restore(d0, ParkMap.new()).first_caught, "an older save hasn't had it yet")
	done()
