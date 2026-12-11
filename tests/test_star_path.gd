extends SceneTree
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	var rect := Rect2(0, 0, 1280, 720)
	var seen := {}
	for seed in 200:
		var a := Vector2(100 + seed * 5 % 1000, 600 - seed * 7 % 400)
		var b := Vector2(640, 360) + Vector2.from_angle(seed) * 80.0
		var f := StarPath.build(seed, a, b, rect)
		var segs: Array[PackedVector2Array] = f["segs"]
		seen[Vector2i(f["turns"], f["loops"])] = true
		ok(f["turns"] >= 0 and f["turns"] <= 2 and f["loops"] >= 0 and f["loops"] <= 1, "counts in range, seed %d" % seed)
		ok(segs[0][0].is_equal_approx(a) and segs[-1][3].is_equal_approx(b), "starts and ends at the points, seed %d" % seed)
		ok(segs.size() == 1 + f["turns"] + 5 * f["loops"], "one segment per waypoint, seed %d" % seed)
		for i in segs.size():
			if i > 0:
				ok(segs[i - 1][3].is_equal_approx(segs[i][0]), "segments join, seed %d" % seed)
				var t_in := StarPath.tangent(segs[i - 1], 1.0).normalized()
				var t_out := StarPath.tangent(segs[i], 0.0).normalized()
				ok(t_in.dot(t_out) > 0.999, "G1 join %d, seed %d: %s vs %s" % [i, seed, t_in, t_out])
			for k in 21:
				ok(rect.has_point(StarPath.point(segs[i], k / 20.0)), "inside the screen, seed %d" % seed)
	ok(seen.size() == 6, "every turns × loops mix shows up: %s" % [seen.keys()])
	# A start near the edge with a lean outward still stays inside (the handles stop at the edge).
	for seed in 50:
		var segs: Array[PackedVector2Array] = StarPath.build(seed, Vector2(30, 30), Vector2(1250, 690), rect, 2, 1)["segs"]
		for s in segs:
			for k in 21:
				ok(rect.has_point(StarPath.point(s, k / 20.0)), "corner to corner stays inside, seed %d" % seed)
	# Forced counts.
	var f := StarPath.build(7, Vector2(200, 600), Vector2(640, 360), rect, 0, 1)
	ok(f["turns"] == 0 and f["loops"] == 1, "counts can be forced")
	# Spin: faster in bends, fastest in the loop, a pure function of curvature.
	ok(StarPath.spin_rate(0.0) == StarPath.SPIN, "straight: base spin")
	ok(StarPath.spin_rate(0.01) > StarPath.spin_rate(0.002), "tighter bend spins faster")
	ok(StarPath.spin_rate(1.0) == StarPath.SPIN + StarPath.SPIN_TURN, "capped at full curvature")
	var line := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(20, 0), Vector2(30, 0)])
	ok(StarPath.curvature(line, 0.5) == 0.0, "a straight segment has no curvature")
	var loop: Array[PackedVector2Array] = f["segs"]
	var loop_k := StarPath.curvature(loop[2], 0.5)  # a quarter of the loop circle
	ok(absf(loop_k - 1.0 / loop[2][0].distance_to(loop[4][0]) * 2.0) < 0.004, "loop quarter is about a circle: k %.4f" % loop_k)
	ok(StarPath.spin_rate(loop_k) > StarPath.spin_rate(StarPath.curvature(StarPath.build(1, Vector2(200, 600), Vector2(640, 360), rect, 0, 0)["segs"][0], 0.5)), "loop spins faster than the straight flight")
	# The sampled polyline measures the path.
	var smp := StarPath.sample(loop)
	ok(smp["pts"][0] == loop[0][0] and smp["pts"][-1] == loop[-1][3], "sample runs end to end")
	ok(smp["len"][-1] > Vector2(200, 600).distance_to(Vector2(640, 360)) + 250.0, "a loop adds its circle to the length")
	done()
