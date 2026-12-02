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

func shows(v: Dictionary, r: Rect2) -> bool:
	var a: Vector2 = (r.position - v["pan"]) * v["zoom"] + VIEW / 2.0
	var b: Vector2 = (r.end - v["pan"]) * v["zoom"] + VIEW / 2.0
	return SKY.grow(0.01).has_point(a) and SKY.grow(0.01).has_point(b)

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
	var huge := Rect2(0, 0, 4000, 200)
	v = f.call(Vector2(-300, 0), 1.0, huge, SKY, VIEW)
	ok(v["zoom"] == StarMap.ZOOM_MIN and v["pan"].x == 2000.0, "past the 0.5× floor: centred on it: %s" % v)
	done()
