extends SceneTree
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	ok(TreeNodeView.uses_dots(0) and TreeNodeView.uses_dots(3), "up to 3 needs: dots")
	ok(not TreeNodeView.uses_dots(4) and not TreeNodeView.uses_dots(6), "4 or more needs: a chip")
	for total in [1, 2, 3]:
		var round_ps := TreeNodeView.dot_positions("do", total)
		ok(round_ps.size() == total, "one dot per need (%d)" % total)
		for p in round_ps:
			ok(absf(p.length() - TreeNodeView.R) < 0.01, "round: dot on the circle")
			ok(p.y > 0, "dots sit on the bottom of the rim")
		for p in TreeNodeView.dot_positions("buy", total):
			var u := p / TreeNodeView.R
			ok(absf(pow(absf(u.x), 4) + pow(absf(u.y), 4) - 1.0) < 0.001, "squircle: dot on the superellipse")
	var three := TreeNodeView.dot_positions("do", 3)
	ok(absf(three[1].x) < 0.01 and absf(three[0].x + three[2].x) < 0.01, "dots centred and symmetric")
	ok(TreeNodeView.dot_positions("do", 1)[0].is_equal_approx(Vector2(0, TreeNodeView.R)), "one dot straight below")
	done()
