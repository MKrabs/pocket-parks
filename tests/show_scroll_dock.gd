extends SceneTree
# The scroll's ribbons and its close ball: the scroll opens, the mouse hovers each ribbon in turn (it blends from grey
# to its colour, then back), then moves to the × on the right roller's top finial and clicks it; the scroll closes and
# opens again, in a loop. "Zoo" is the current chapter (always in colour); "Neutral" is crowned.
# ./gd demo res://tests/show_scroll_dock.gd
# Still frames: SCROLL_HOVER=<ribbon index, or close> ./gd shot shots/TF4-x.png 1 res://tests/show_scroll_dock.gd

const LABELS := ["Neutral", "Zoo", "Festival"]
const DWELL := 0.7  # s on each ribbon

var scroll: ScrollReveal

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var sky := Control.new()
	sky.mouse_filter = Control.MOUSE_FILTER_PASS
	sky.draw.connect(func() -> void: sky.draw_rect(Rect2(Vector2.ZERO, sky.size), Palette.NIGHT))
	scroll = ScrollReveal.new(sky)
	scroll.set_tabs(LABELS, [true, false, false], 1)
	scroll.opened.connect(_tour)
	scroll.close_pressed.connect(scroll.close)
	scroll.closed.connect(func() -> void: create_timer(0.8).timeout.connect(scroll.open))
	root.add_child.call_deferred(scroll)
	var freeze := OS.get_environment("SCROLL_HOVER")
	if freeze != "":
		scroll.opened.disconnect(_tour)
		(func() -> void:
			scroll.open()
			scroll.step(10.0)
			var p := scroll._close_centre() if freeze == "close" else scroll._ribbon(int(freeze)).get_center()
			scroll.hover_at(p, 1.0)
			scroll.set_process(false)).call_deferred()
	else:
		scroll.open.call_deferred()

func _tour() -> void:
	for i in LABELS.size():
		var r := scroll._ribbon(i)
		root.warp_mouse(Vector2(r.position.x + 40.0, r.get_center().y))
		await create_timer(DWELL).timeout
	var c := scroll._close_centre()
	root.warp_mouse(c)
	await create_timer(DWELL).timeout
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = c
	click.pressed = true
	root.push_input(click)
	click = click.duplicate()
	click.pressed = false
	root.push_input(click)
