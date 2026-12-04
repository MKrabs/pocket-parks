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
	ok(f.call(Vector2.ZERO, 1.5, fits, SKY, VIEW) == {"pan": Vector2.ZERO, "zoom": 1.5}, "zoomed in and it fits: stays")
	# above the centre at 1.8x (the owner's case): zooms out only as far as needed and centres it, not 0.96x in a corner
	var up := Rect2(-200, -300, 400, 260)  # map y -300..-40: at 1.8x its top is off the sky
	var v: Dictionary = f.call(Vector2.ZERO, 1.8, up, SKY, VIEW)
	ok(is_equal_approx(v["zoom"], 1.8) and screen(v, up.get_center()).is_equal_approx(SKY.get_center()) and shows(v, up),
		"fits at this zoom once centred: pans only: %s" % v)
	var right := Rect2(300, -50, 1500, 100)  # 1500 wide: needs 1080/1500 = 0.72x
	v = f.call(Vector2.ZERO, 1.0, right, SKY, VIEW)
	ok(is_equal_approx(v["zoom"], 0.72) and screen(v, right.get_center()).is_equal_approx(SKY.get_center())
		and shows(v, right), "too wide: zooms out just enough and centres it: %s" % v)
	var huge := Rect2(0, 0, 4000, 200)
	v = f.call(Vector2(-300, 0), 1.0, huge, SKY, VIEW)
	ok(v["zoom"] == StarMap.ZOOM_MIN and screen(v, huge.get_center()).is_equal_approx(SKY.get_center()),
		"past the 0.5x floor: held at the floor, centred: %s" % v)
	# offset sky (the tree's scroll sits below the viewport's centre): the rect still lands on the sky's centre
	v = f.call(Vector2.ZERO, 1.8, up, LOW, VIEW)
	ok(screen(v, up.get_center()).is_equal_approx(LOW.get_center()) and shows(v, up, LOW),
		"offset sky: centred on the sky, not the viewport: %s" % v)
	ok(f.call(Vector2.ZERO, 1.0, Rect2(-100, 0, 200, 150), LOW, VIEW) == {"pan": Vector2.ZERO, "zoom": 1.0},
		"offset sky, fits: no move")
	done()
