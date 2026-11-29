class_name Effect
# Short screen-space effects that can freeze at their peak: an effect runs on a progress p (0 → 1 = the whole
# animation); progress() plays it to `peak` (0.9: "at its height") over `dur` and holds there. First used by FirstCatch
# for the reaction at a catch: a bystander's shout (hooligan "Hey!", litterbug "Bin it!"), a thief's bills flying
# off, or a "!" popping over a spy.

const PEAK := 0.9
const SHOUTS := {"hooligan": "Hey!", "litterbug": "Bin it!"}

## Progress `s` s in: eases out to `peak` at `dur`, then holds there (frozen). Pure.
static func progress(s: float, dur: float, peak := PEAK) -> float:
	var x := clampf(s / dur, 0.0, 1.0)
	return peak * (1.0 - pow(1.0 - x, 3.0))

## Ease out with a little overshoot (easeOutBack): 0 → ~1.1 → 1. Pure.
static func back(x: float) -> float:
	var u := clampf(x, 0.0, 1.0) - 1.0
	return 1.0 + 2.70158 * u * u * u + 1.70158 * u * u

## The reaction for crime `kind` at `at` (screen px), `p` along, faded by `alpha`, `k` × the base size.
static func draw(ci: CanvasItem, kind: String, at: Vector2, p: float, alpha := 1.0, k := 1.0) -> void:
	if p <= 0.0 or alpha <= 0.0:
		return
	if kind == "thief":  # bills flutter up and off the spot
		for i in 4:
			var dir := Vector2.from_angle(-PI * (0.2 + 0.2 * i))
			var pos := at + (dir * (14.0 + 80.0 * p) + Vector2(0, 30.0 * p * p)) * k
			ci.draw_set_transform(pos, p * (2.0 + i * 0.7) + dir.angle(), Vector2.ONE * k * minf(p * 4.0, 1.0))
			var bill := Squircle.points(Vector2.ZERO, Vector2(10, 6), 4.0, 16)
			ci.draw_colored_polygon(bill, Color(Palette.BUTTER, alpha))
			ci.draw_colored_polygon(Squircle.points(Vector2.ZERO, Vector2(2.6, 2.6), 4.0, 12), Color(Palette.shade(Palette.BUTTER, 0.22), alpha))
			bill.append(bill[0])
			ci.draw_polyline(bill, Color(Palette.INK, 0.2 * alpha), 1.0, true)
		ci.draw_set_transform(Vector2.ZERO)
	elif SHOUTS.has(kind):  # a bystander shouts: a bubble up and to the left, its tail on the spot
		var tip := at + Vector2(-10, -16) * k
		SpeechBubble.draw(ci, tip + Vector2(-34, -40) * k, SHOUTS[kind], 200.0, int(20 * k), back(p / PEAK), alpha, "", tip)
	else:  # "!" pops over the action
		ci.draw_set_transform(at + Vector2(0, -30) * k, 0.0, Vector2.ONE * k * back(p / PEAK) * 1.3)
		var mark := Color(Palette.shade(Palette.CORAL, 0.15), alpha)
		ci.draw_colored_polygon(Squircle.points(Vector2(0, -12), Vector2(12.5, 15), 4.0, 24), Color(Palette.CLOUD, alpha))
		ci.draw_colored_polygon(Squircle.points(Vector2(0, -15), Vector2(3.2, 7.5), 4.0, 16), mark)
		ci.draw_colored_polygon(Squircle.points(Vector2(0, -1), Vector2(3.2, 3.2), 4.0, 12), mark)
		ci.draw_set_transform(Vector2.ZERO)
