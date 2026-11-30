extends SceneTree
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	var R := ScrollReveal.RISE
	var END := R + ScrollReveal.PART
	var a := ScrollReveal.at(0.0, true)
	ok(is_zero_approx(a.y) and a.gap == 0.0, "starts at the bottom, closed")
	var peak := ScrollReveal.at(R, true)
	ok(peak.y > 1.0 and peak.gap == 0.0, "overshoots the centre, still closed at the peak")
	var top := 0.0
	for i in 101:
		var s := ScrollReveal.at(END * i / 100.0, true)
		top = maxf(top, s.y)
		if END * i / 100.0 < R:
			ok(s.gap == 0.0, "gap 0 before the peak")
	ok(is_equal_approx(top, peak.y), "highest point is the overshoot peak")
	ok(ScrollReveal.at(R + 0.1, true).gap > 0.0, "rollers part right after the peak")
	var e := ScrollReveal.at(END, true)
	ok(is_equal_approx(e.y, 1.0) and is_equal_approx(e.gap, 1.0), "settles at the centre, fully open")
	ok(ScrollReveal.at(END + 5.0, true) == e, "holds after the end")
	for t in [0.0, 0.2, R, 0.7, END]:
		ok(ScrollReveal.at(t, false) == ScrollReveal.at(END - t, true), "close mirrors open at %s" % t)

	var s := ScrollReveal.new(Control.new())
	s.size = Vector2(1280, 720)
	root.add_child(s)
	s.set_tabs(["A", "B", "C"], [false, true, false], 0)
	s.open()
	s.step(0.0)
	var low := s._centre().y + 720 * ScrollReveal.SHEET_H / 2.0 - 40.0 - ScrollReveal.RIB_H / 2.0
	ok(s.tab_at(Vector2(s.inner_edges().x + 5.0, low)) == -1, "closed: ribbons still rolled in")
	s.step(ScrollReveal.RISE + ScrollReveal.PART * 0.5)
	var half := s._ribbon(0)
	ok(half.size.x > 0.0 and half.size.x < ScrollReveal.RIB_LEN, "half open: ribbon partly unrolled")
	ok(s.tab_at(Vector2(half.end.x + 2.0, half.get_center().y)) == -1, "half open: only the unrolled part hits")
	ok(s.tab_at(Vector2(half.end.x - 2.0, half.get_center().y)) == 0, "half open: the unrolled part hits")
	s.step(10.0)
	var edges := s.inner_edges()
	ok(is_equal_approx(edges.y - edges.x, 1280 * ScrollReveal.SHEET_W), "open: rollers a sheet apart")
	var x := edges.x + 20.0
	var y0 := 360.0 + 720 * ScrollReveal.SHEET_H / 2.0 - 40.0 - ScrollReveal.RIB_H / 2.0
	ok(s.tab_at(Vector2(x, y0)) == 0, "bottom ribbon is tab 0")
	ok(s.tab_at(Vector2(x, y0 - ScrollReveal.RIB_H - ScrollReveal.RIB_GAP)) == 1, "next one up is tab 1")
	ok(s.tab_at(Vector2(edges.x + ScrollReveal.RIB_LEN + ScrollReveal.RIB_CURRENT + 5.0, y0)) == -1, "past the ribbon end is no tab")
	ok(s.tab_at(Vector2(640, 360)) == -1, "the sheet is no tab")
	var got := [-1]
	s.tab_pressed.connect(func(i: int) -> void: got[0] = i)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(x, y0)
	s._gui_input(click)
	ok(got[0] == 0, "clicking a ribbon emits tab_pressed")
	var closed := [false]
	s.closed.connect(func() -> void: closed[0] = true)
	s.close()
	s.step(10.0)
	ok(closed[0] and not s.visible, "close ends hidden with closed")
	done()
