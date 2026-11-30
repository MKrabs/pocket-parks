extends SceneTree
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	var b := Rect2(-500, -300, 1000, 600)
	ok(StarMap.clamp_pan(Vector2(5000, -5000), b, 200) == Vector2(700, -500), "pan clamps to bounds + margin")
	ok(StarMap.clamp_pan(Vector2(10, 20), b, 200) == Vector2(10, 20), "pan inside bounds stays")

	var m := StarMap.new()
	m.zoom = 9.0
	ok(m.zoom == StarMap.ZOOM_MAX, "zoom capped at 2")
	m.zoom = 0.1
	ok(m.zoom == StarMap.ZOOM_MIN, "zoom floored at 0.5")
	m.zoom = 1.0
	m.pan = Vector2(40, -30)
	ok(m.screen_to_map(m.map_to_screen(Vector2(123, 45))).is_equal_approx(Vector2(123, 45)), "screen/map round trip")

	var view := Vector2(1280, 720)
	var cursor := Vector2(1000, 150)
	var p0 := Vector2(40, -30)
	var p1 := StarMap.pan_for_zoom(p0, 1.0, 1.6, cursor, view)
	var before := (cursor - view / 2.0) / 1.0 + p0
	var after := (cursor - view / 2.0) / 1.6 + p1
	ok(before.is_equal_approx(after), "zoom around the cursor keeps the point under it")

	ok(not StarMap.is_drag(Vector2(10, 10), Vector2(13, 14)), "5 px is still a click")
	ok(StarMap.is_drag(Vector2(10, 10), Vector2(20, 10)), "10 px is a drag")

	var area := Rect2(-800, -600, 1600, 1200)
	var s1 := StarMap.make_stars(3, area)
	var s2 := StarMap.make_stars(3, area)
	ok(s1.size() > 100 and s1 == s2, "same seed, same sky")
	ok(StarMap.make_stars(4, area) != s1, "another seed, another sky")
	var pulsing := s1.filter(func(s: Dictionary) -> bool: return s.pulse).size()
	ok(pulsing > s1.size() * 0.05 and pulsing < s1.size() * 0.15, "about 10% pulse (%d of %d)" % [pulsing, s1.size()])

	var mesh := StarMap.star_mesh(s1.slice(0, 2))
	ok(mesh.get_surface_count() == 1 and mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() % 3 == 0, "stars bake into one triangle mesh")

	var keep: Array[Vector2] = [Vector2.ZERO, Vector2(250, 0), Vector2(-250, 120), Vector2(0, -260)]
	var rng := RandomNumberGenerator.new()
	var found := 0
	for i in 30:
		rng.seed = i
		var c := StarMap.make_constellation(s1, area, keep, 90.0, rng)
		if c.is_empty():
			continue
		found += 1
		ok(c.size() >= 4 and c.size() <= 7, "4–7 stars")
		for j in c.size() - 1:
			for k in keep:
				ok(Geometry2D.get_closest_point_to_segment(k, c[j], c[j + 1]).distance_to(k) >= 90.0, "line clear of node %s" % k)
	ok(found > 20, "constellations usually form (%d/30)" % found)
	m.free()
	done()
