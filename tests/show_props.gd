extends SceneTree
# ./gd shot shots/CATCH1-props.png 1 res://tests/show_props.gd: the four first-catch props side by side on cream.

func _init() -> void:
	var bg := Node2D.new()
	bg.draw.connect(func() -> void:
		bg.draw_rect(Rect2(0, 0, 1280, 720), Palette.CREAM)
		var x := 200.0
		for k: String in ["hooligan", "thief", "spy", "litterbug"]:
			FirstCatch.draw_prop(bg, k, Vector2(x, 330), 14.0)
			FirstCatch.draw_prop(bg, k, Vector2(x, 520), FirstCatch.PROP_SIZE)  # in-game size
			x += 290.0)
	root.add_child.call_deferred(bg)
