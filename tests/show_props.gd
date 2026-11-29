extends SceneTree
# ./gd shot shots/CATCH1-props.png 1 res://tests/show_props.gd: the four first-catch props side by side on cream, large,
# and below them each one in a comic panel (a different frame shape each), with its reaction effect frozen at its peak.

const KINDS := ["hooligan", "thief", "spy", "litterbug"]

func _init() -> void:
	var bg := Node2D.new()
	bg.draw.connect(func() -> void:
		bg.draw_rect(Rect2(0, 0, 1280, 720), Palette.CREAM)
		for i in 4:
			FirstCatch.draw_prop(bg, KINDS[i], Vector2(170 + i * 313, 120), 10.0))
	root.add_child.call_deferred(bg)
	for i in 4:
		var p := InsetPanel.new()
		var k: String = KINDS[i]
		p.content = func(ci: CanvasItem, inner: PackedVector2Array) -> void: FirstCatch.draw_closeup(ci, inner, k, 0.0)
		p.open(Rect2(20 + i * 313, 330, 300, 260), Vector2.DOWN, Rect2(0, 0, 1280, 720), i + 3)
		p.slide = 1.0
		root.add_child.call_deferred(p)
	var fx := Node2D.new()
	fx.draw.connect(func() -> void:
		for i in 4:
			Effect.draw(fx, KINDS[i], Vector2(150 + i * 313, 300), Effect.PEAK, 1.0, 1.0))
	root.add_child.call_deferred(fx)
