extends SceneTree
# ./gd shot shots/CATCH1-props.png 1 res://tests/show_props.gd: the four first-catch props side by side on cream, large,
# and below them each one in its inset panel at the real size.

const KINDS := ["hooligan", "thief", "spy", "litterbug"]

func _init() -> void:
	var bg := Node2D.new()
	bg.draw.connect(func() -> void:
		bg.draw_rect(Rect2(0, 0, 1280, 720), Palette.CREAM)
		for i in 4:
			FirstCatch.draw_prop(bg, KINDS[i], Vector2(170 + i * 313, 170), 12.0))
	root.add_child.call_deferred(bg)
	for i in 4:
		var p := InsetPanel.new()
		var k: String = KINDS[i]
		p.content = func(ci: CanvasItem, inner: Rect2) -> void: FirstCatch.draw_closeup(ci, inner, k, 0.0)
		p.open(Vector2(20 + i * 313, 640), FirstCatch.SIZE, Rect2(20 + i * 313, 380, 300, 200), Rect2(0, 0, 1280, 720))
		p.target = p.rect.get_center()  # no spot here: the tail tucks in under the picture
		p.slide = 1.0
		root.add_child.call_deferred(p)
