extends SceneTree
# The park tree's scroll opening over a placeholder night sky, holding, closing, in a loop. Click a ribbon to make it current.
# ./gd demo res://tests/show_scroll.gd
# Still frames: SCROLL_T=<seconds into the open> ./gd shot shots/TREE12-x.png 1 res://tests/show_scroll.gd

const HOLD := 1.5
const REST := 0.8

var scroll: ScrollReveal

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var sky := Control.new()
	sky.draw.connect(func() -> void:
		sky.draw_rect(Rect2(Vector2.ZERO, sky.size), Palette.NIGHT)
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in 70:
			var star := Palette.CLOUD
			star.a = rng.randf_range(0.4, 0.9)
			sky.draw_circle(Vector2(rng.randf() * sky.size.x, rng.randf() * sky.size.y), rng.randf_range(1.0, 2.6), star)
		sky.draw_circle(sky.size * Vector2(0.78, 0.22), 26.0, Palette.BUTTER))
	scroll = ScrollReveal.new(sky)
	scroll.set_tabs(["Neutral", "Zoo", "Festival"], [true, false, false], 1)
	scroll.tab_pressed.connect(func(i: int) -> void: scroll.set_tabs(["Neutral", "Zoo", "Festival"], [true, false, false], i))
	scroll.opened.connect(func() -> void: create_timer(HOLD).timeout.connect(scroll.close))
	scroll.closed.connect(func() -> void: create_timer(REST).timeout.connect(scroll.open))
	root.add_child.call_deferred(scroll)
	var freeze := OS.get_environment("SCROLL_T")
	if freeze != "":
		(func() -> void:
			scroll.open()
			scroll.step(float(freeze))
			scroll.set_process(false)).call_deferred()
	else:
		scroll.open.call_deferred()
