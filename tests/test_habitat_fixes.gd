extends SceneTree
# GATE6 habitat fixes: animals walk through their own cells (U shapes too), freeze when paused, and the
# placing ghost centres its footprint on the cursor.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	# A U: two arms x=0 and x=2 (y 0..2), joined along y=2. Tip (0,0) to tip (2,0) must go round the bottom.
	var u: Array = []
	for y in 3:
		u.append(Vector2i(0, y))
		u.append(Vector2i(2, y))
	u.append(Vector2i(1, 2))
	var r := AnimalView.route(u, Vector2i(0, 0), Vector2i(2, 0))
	ok(r.size() == 7 and r[0] == Vector2i(0, 0) and r[-1] == Vector2i(2, 0), "tip to tip round the bend: %s" % [r])
	for i in r.size():
		ok(r[i] in u, "route cell %s inside" % r[i])
		if i > 0:
			ok((r[i] - r[i - 1]).length_squared() == 1, "route steps to a neighbour")

	# A happy animal in the U, walked for a long while: every frame it stands on one of its cells.
	var h := {"cells": u, "fence": "fence", "animal": "capybara", "count": 1, "items": []}
	var v := AnimalView.of("capybara", h, 0)
	v.happy = true
	var outside := 0
	for f in 4000:
		v._process(0.05)
		if not Vector2i(v.pos.round()) in u:
			outside += 1
	ok(outside == 0, "never outside the U (%d frames out)" % outside)

	# Paused: no motion at all. Fast: further than 1×.
	v._rest = 0.0
	v._go(Vector2(2, 0) if Vector2i(v.pos.round()) != Vector2i(2, 0) else Vector2(0, 0))
	var at := v.pos
	AnimalView.speed = 0.0
	for f in 50:
		v._process(0.1)
	ok(v.pos == at, "paused: it stays put")
	AnimalView.speed = 1.0
	v._process(0.1)
	var one := v.pos.distance_to(at)
	v.pos = at
	AnimalView.speed = 3.0
	v._process(0.1)
	ok(one > 0.0 and is_equal_approx(v.pos.distance_to(at), one * 3.0), "×3 walks three times as far")
	AnimalView.speed = 1.0
	v.free()

	# Ghost anchor: the cursor cell sits in the middle of the footprint.
	var c := Vector2i(10, 10)
	var o := ParkMap.anchor("pond", c)  # 2×2
	ok(o == Vector2i(9, 9) and c in ParkMap.footprint("pond", o), "2×2 centred: %s" % o)
	ok(ParkMap.anchor("rocks_long", c, 0) == Vector2i(9, 10), "2×1 shifts along x")
	o = ParkMap.anchor("rocks_long", c, 1)  # turned: 1×2
	ok(o == Vector2i(10, 9) and c in ParkMap.footprint("rocks_long", o, 1), "rotated 2×1 shifts along y: %s" % o)
	ok(ParkMap.anchor("fountain", c) == c, "1×1 stays on the cursor")
	done()
