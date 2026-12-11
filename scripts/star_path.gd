class_name StarPath
# The claim star's flight path (TF7). Pure: a seed, a start, an end and the screen rect give a chain of cubic Béziers
# joined G1 (each join shares one tangent direction, so the path never has a corner), with 0–2 wide S turns and 0–1
# loops on the way. The spin rate is a function of the local curvature. ClaimStar flies it.

# --- Tuning (owner tunes these by feel) ---
const TURN_WIDTH := Vector2(0.10, 0.20)  # an S bend swings this far off the straight line, as a share of the screen's shorter side
const LOOP_R := Vector2(45.0, 70.0)  # px, the loop's radius
const PAD := 24.0  # px the path keeps from the screen's edge
const LEAN := 0.5  # rad, how far the start and end tangents lean off the straight line (a gentle arc)
const HANDLE := 0.39  # Bézier handle length as a share of the segment's chord (0.39 ≈ a circle's quarter)
const SPIN := 5.0  # rad/s on a straight stretch
const SPIN_TURN := 14.0  # rad/s more at full curvature
const SPIN_FULL_K := 1.0 / 50.0  # curvature (1/px) that counts as full: a 50 px radius

## {segs: Array[PackedVector2Array] (p0, c1, c2, p3 each), turns, loops}. turns / loops < 0: picked from the seed.
static func build(seed: int, start: Vector2, end: Vector2, rect: Rect2, turns := -1, loops := -1) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	if turns < 0:
		turns = rng.randi_range(0, 2)
	if loops < 0:
		loops = rng.randi_range(0, 1)
	var inner := rect.grow(-PAD)
	start = start.clamp(inner.position, inner.end)
	end = end.clamp(inner.position, inner.end)
	var chord := end - start
	var dir := chord.normalized() if chord.length() > 1.0 else Vector2.UP
	var perp := dir.orthogonal()
	var side := 1.0 if rng.randf() < 0.5 else -1.0
	var lean := rng.randf_range(0.5, 1.0) * LEAN * side
	var way: Array = [[start, dir.rotated(-lean)]]  # [point, unit tangent]
	var events: Array = []
	for i in turns:
		events.append("turn")
	if loops > 0:
		events.insert(rng.randi_range(0, events.size()), "loop")
	var short := minf(rect.size.x, rect.size.y)
	for i in events.size():
		var at := start + chord * (i + 1.0) / (events.size() + 1.0)
		side = -side  # S bends swing to alternate sides
		if events[i] == "turn":
			var p := at + perp * side * rng.randf_range(TURN_WIDTH.x, TURN_WIDTH.y) * short
			way.append([p.clamp(inner.position, inner.end), dir])
		else:
			var r := minf(rng.randf_range(LOOP_R.x, LOOP_R.y), short / 4.0)
			var n := perp * side
			var box := inner.grow(-r)
			var c := (at + n * r).clamp(box.position, box.end)
			var p := c - n * r
			# around the circle from p back to p, in the direction the path is going (d), bending towards the centre
			way.append([p, dir])
			way.append([c + dir * r, n])
			way.append([c + n * r, -dir])
			way.append([c - dir * r, -n])
			way.append([p, dir])
	way.append([end, dir.rotated(lean)])
	var segs: Array[PackedVector2Array] = []
	for i in way.size() - 1:
		var p0: Vector2 = way[i][0]
		var d0: Vector2 = way[i][1]
		var p3: Vector2 = way[i + 1][0]
		var d3: Vector2 = way[i + 1][1]
		var h := p0.distance_to(p3) * HANDLE
		# each handle stops at the screen edge: the curve stays in its control points' hull, so inside the rect
		segs.append(PackedVector2Array([p0, p0 + d0 * minf(h, _reach(p0, d0, rect)),
			p3 - d3 * minf(h, _reach(p3, -d3, rect)), p3]))
	return {"segs": segs, "turns": turns, "loops": loops}

## How far from p (inside r) along unit d before leaving r.
static func _reach(p: Vector2, d: Vector2, r: Rect2) -> float:
	var t := INF
	for ax in 2:
		if d[ax] > 0.0:
			t = minf(t, (r.end[ax] - p[ax]) / d[ax])
		elif d[ax] < 0.0:
			t = minf(t, (r.position[ax] - p[ax]) / d[ax])
	return maxf(t, 0.0)

static func point(s: PackedVector2Array, t: float) -> Vector2:
	return s[0].bezier_interpolate(s[1], s[2], s[3], t)

static func tangent(s: PackedVector2Array, t: float) -> Vector2:
	return s[0].bezier_derivative(s[1], s[2], s[3], t)

## Curvature (1/px) of segment s at t: |B' × B''| / |B'|³.
static func curvature(s: PackedVector2Array, t: float) -> float:
	var d1 := tangent(s, t)
	var d2 := 6.0 * (1.0 - t) * (s[2] - 2.0 * s[1] + s[0]) + 6.0 * t * (s[3] - 2.0 * s[2] + s[1])
	var l := d1.length()
	return 0.0 if l < 0.001 else absf(d1.cross(d2)) / (l * l * l)

## Spin, rad/s, at curvature k: SPIN on a straight, up to SPIN + SPIN_TURN in tight turns and loops.
static func spin_rate(k: float) -> float:
	return SPIN + SPIN_TURN * clampf(k / SPIN_FULL_K, 0.0, 1.0)

## The path as a polyline, `per` points per segment: {pts, k (curvature at each point), len (arc length so far)}.
static func sample(segs: Array[PackedVector2Array], per := 24) -> Dictionary:
	var pts := PackedVector2Array()
	var ks := PackedFloat32Array()
	var lens := PackedFloat32Array()
	for s in segs:
		for i in per:
			var t := float(i) / per
			var p := point(s, t)
			lens.append(0.0 if pts.is_empty() else lens[-1] + pts[-1].distance_to(p))
			pts.append(p)
			ks.append(curvature(s, t))
	var last: PackedVector2Array = segs[-1]
	lens.append(lens[-1] + pts[-1].distance_to(last[3]))
	pts.append(last[3])
	ks.append(curvature(last, 1.0))
	return {"pts": pts, "k": ks, "len": lens}
