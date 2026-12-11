extends SceneTree
# TreeScreen.follow_view: the view that shows a claim's nodes (TF2).
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

const VIEW := Vector2(1280, 720)
const SKY := Rect2(100, 40, 1080, 640)  # the sky inside the scroll, screen px

const LOW := Rect2(100, 160, 1080, 520)  # a sky below the viewport's centre (centre 640, 420), like the tree's scroll

func screen(v: Dictionary, p: Vector2) -> Vector2:
	return (p - v["pan"]) * v["zoom"] + VIEW / 2.0

func shows(v: Dictionary, r: Rect2, sky := SKY) -> bool:
	return sky.grow(0.01).has_point(screen(v, r.position)) and sky.grow(0.01).has_point(screen(v, r.end))

func _initialize() -> void:
	var f := TreeScreen.follow_view
	var fits := Rect2(-100, -100, 200, 200)
	ok(f.call(Vector2.ZERO, 1.0, fits, SKY, VIEW) == {"pan": Vector2.ZERO, "zoom": 1.0}, "all in view: the camera stays")
	var right := Rect2(300, -50, 500, 100)  # x 300..800; the sky shows map x -540..540 (540 px right of the centre)
	var v: Dictionary = f.call(Vector2.ZERO, 1.0, right, SKY, VIEW)
	ok(is_equal_approx(v["zoom"], 540.0 / 800.0) and v["pan"] == Vector2.ZERO and shows(v, right),
		"off to the right: zooms out around the same centre just enough: %s" % v)
	var wide := Rect2(-1080, -100, 2160, 200)
	v = f.call(Vector2.ZERO, 1.0, wide, SKY, VIEW)
	ok(is_equal_approx(v["zoom"], 0.5) and shows(v, wide), "both sides: zooms out to fit: %s" % v)
	var off := Rect2(200, 300, 900, 400)  # bottom right, would need 0.46×
	v = f.call(Vector2.ZERO, 1.0, off, SKY, VIEW)
	ok(v["zoom"] == StarMap.ZOOM_MIN and v["pan"] != Vector2.ZERO and shows(v, off), "at the floor: pans the rest: %s" % v)
	v = f.call(Vector2.ZERO, 1.5, fits, SKY, VIEW)
	ok(v["zoom"] == 1.5, "zoomed in and it fits: no zoom change")
	# above the centre at 1.8x (the owner's case): zooms out around the sky centre, doesn't pan to centre the rect
	var up := Rect2(-200, -300, 400, 260)  # map y -300..-40: at 1.8x its top is off the sky
	var z18 := {"pan": Vector2.ZERO, "zoom": 1.8}
	v = f.call(Vector2.ZERO, 1.8, up, SKY, VIEW)
	var c0 := (SKY.get_center() - VIEW / 2.0) / 1.8  # map point under the sky centre before
	ok(v["zoom"] < 1.8 and shows(v, up) and screen(v, c0).is_equal_approx(screen(z18, c0))
		and not screen(v, up.get_center()).is_equal_approx(SKY.get_center()),
		"above at 1.8x: zooms out around the sky centre, rect not centred: %s" % v)
	var huge := Rect2(0, 0, 4000, 200)
	v = f.call(Vector2(-300, 0), 1.0, huge, SKY, VIEW)
	ok(v["zoom"] == StarMap.ZOOM_MIN and v["pan"].x == 2000.0, "past the 0.5× floor: centred on it: %s" % v)
	# offset sky: the zoom pivots on the sky's centre, so the map point there stays put
	var start := {"pan": Vector2.ZERO, "zoom": 1.0}
	var mid := (LOW.get_center() - VIEW / 2.0) / 1.0  # map point at the sky centre: (0, 60)
	var side := Rect2(300, 0, 500, 100)
	v = f.call(Vector2.ZERO, 1.0, side, LOW, VIEW)
	ok(is_equal_approx(v["zoom"], 540.0 / 800.0) and shows(v, side, LOW)
		and screen(v, mid).is_equal_approx(screen(start, mid)),
		"offset sky: zooms around the sky's centre, not the viewport's: %s" % v)
	ok(f.call(Vector2.ZERO, 1.0, Rect2(-100, 0, 200, 150), LOW, VIEW) == start, "offset sky, fits: no move")
	done()
