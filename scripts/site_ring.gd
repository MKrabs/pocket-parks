class_name SiteRing
extends Node2D
# A build site's progress ring on a CREAM badge. Stalled (nobody can build it): a CORAL dot in the
# middle of the ring pulses gently. Its own node so only it redraws.

const R := 7.5  # ring radius
const SIGN := 5.0  # the dot's full radius
const PERIOD := 1.6  # seconds per pulse
const N := 48

var site := 0.0:
	set(s):
		if s != site:
			site = s
			queue_redraw()
var stalled := false:
	set(s):
		if s != stalled:
			stalled = s
			_t = 0.0
			set_process(s)
			queue_redraw()
var _t := 0.0

func _ready() -> void:
	set_process(stalled)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

## The dot's scale: eases between 0.7 and 1.0 and back once per PERIOD.
static func pulse(t: float) -> float:
	return 0.85 - 0.15 * cos(TAU * t / PERIOD)

func _draw() -> void:
	draw_colored_polygon(Squircle.points(Vector2.ZERO, Vector2(13, 13), 4.0, 32), Palette.CREAM)
	var pts := PackedVector2Array()
	for i in N + 1:
		pts.append(Vector2(sin(TAU * i / N), -cos(TAU * i / N)) * R)
	draw_polyline(pts, Palette.STONE, 3.5, true)
	var n := int(round(N * clampf(site, 0.0, 1.0)))
	if n >= 1:
		draw_polyline(pts.slice(0, n + 1), Palette.MOSS, 3.5, true)
	if not stalled:
		return
	var k := pulse(_t)
	draw_circle(Vector2.ZERO, SIGN * k, Color(Palette.CORAL, 0.55 + 0.45 * (k - 0.7) / 0.3), true, -1.0, true)
