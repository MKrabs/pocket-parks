class_name SpeechBubble
# A screen-space text bubble: a CLOUD squircle with a soft outline, wrapped text, an optional small hint line under it
# ("Click to continue") and an optional tail to a point. It pops in with a little overshoot. Used by Effect (the
# shout at a catch) and FirstCatch (what happened, then the explanations).

const POP := 0.25  # s to pop in

## Scale of a bubble `s` s after it starts popping: 0 → overshoot → 1. Pure.
static func pop_at(s: float) -> float:
	return Effect.back(s / POP) if s > 0.0 else 0.0

## Draw it centred on `centre`, text wrapped at `width` px in `size` px, scaled by `pop`, faded by `alpha`.
## `tail` (screen px) draws a tail to that point when it isn't Vector2.ZERO.
static func draw(ci: CanvasItem, centre: Vector2, text: String, width: float, size: int, pop := 1.0, alpha := 1.0,
		hint := "", tail := Vector2.ZERO) -> void:
	if pop <= 0.0 or alpha <= 0.0:
		return
	var f := Palette.FONT_BOLD
	var box := f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, size)
	var hint_size := int(size * 0.7)
	var hint_h := 0.0 if hint == "" else f.get_height(hint_size) + 4.0
	var half := Vector2(box.x, box.y + hint_h) * 0.5 + Vector2(16, 10) * (size / 18.0)
	ci.draw_set_transform(centre, 0.0, Vector2.ONE * pop)
	var fill := Color(Palette.CLOUD, alpha)
	var line := Color(Palette.INK, 0.2 * alpha)
	if tail != Vector2.ZERO:  # a tail from the bubble's edge toward `tail`
		var to := (tail - centre) / pop
		var side := to.normalized().orthogonal() * minf(half.x, half.y) * 0.35
		var root := to.normalized() * minf(half.x, half.y) * 0.6
		var tri := PackedVector2Array([root + side, to, root - side])
		ci.draw_colored_polygon(tri, fill)
		ci.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2]]), line, 1.5, true)
	ci.draw_colored_polygon(Squircle.points(Vector2(3, 4), half, 4.0, 40), Color(Palette.INK, 0.08 * alpha))  # soft shadow
	var body := Squircle.points(Vector2.ZERO, half, 4.0, 40)
	ci.draw_colored_polygon(body, fill)
	body.append(body[0])
	ci.draw_polyline(body, line, 1.5, true)
	var top := -(box.y + hint_h) * 0.5
	ci.draw_multiline_string(f, Vector2(-box.x * 0.5, top + f.get_ascent(size)), text, HORIZONTAL_ALIGNMENT_CENTER,
		box.x, size, -1, Color(Palette.INK, alpha))
	if hint != "":
		var hw := f.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, hint_size).x
		ci.draw_string(f, Vector2(-hw * 0.5, top + box.y + 4.0 + f.get_ascent(hint_size)), hint, HORIZONTAL_ALIGNMENT_LEFT,
			-1, hint_size, Color(Palette.INK, 0.45 * alpha))
	ci.draw_set_transform(Vector2.ZERO)
