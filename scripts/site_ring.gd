class_name SiteRing
extends Node2D
# A build site's progress ring on a CREAM badge. Stalled (nobody can build it): the ring loops
# back and forth into a CORAL warning triangle with an exclamation mark. Its own node so only it redraws.

const R := 7.5  # ring radius
const TRI := 10.5  # triangle circumradius
const PERIOD := 2.4  # seconds for circle -> triangle -> circle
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

## 0 = circle, 1 = triangle: eases there and back, resting a moment at each end.
static func morph(t: float) -> float:
	var x := fposmod(t / PERIOD, 1.0) * 2.0
	return smoothstep(0.15, 0.85, x if x < 1.0 else 2.0 - x)

## Point at angle `a` (0 = up, clockwise) on the circle blended `m` of the way to the apex-up triangle.
static func point(a: float, m: float) -> Vector2:
	var dir := Vector2(sin(a), -cos(a))
	var d := INF
	for n: float in [PI, PI / 3, -PI / 3]:  # edge normals (0 = up): bottom, lower right, lower left
		var c := cos(a - n)
		if c > 0.01:
			d = minf(d, TRI * 0.5 / c)
	return dir * lerpf(R, d, m * 0.85)  # never all the way: the corners stay soft

func _draw() -> void:
	var m := morph(_t) if stalled else 0.0
	draw_colored_polygon(Squircle.points(Vector2.ZERO, Vector2(13, 13), 4.0, 32), Palette.CREAM)
	var warn := Palette.shade(Palette.CORAL, 0.22)
	var pts := PackedVector2Array()
	for i in N + 1:
		pts.append(point(TAU * i / N, m))
	draw_polyline(pts, Palette.STONE.lerp(Palette.CORAL, m), 3.5, true)
	var n := int(round(N * clampf(site, 0.0, 1.0)))
	if n >= 1:
		draw_polyline(pts.slice(0, n + 1), Palette.MOSS.lerp(warn, m), 3.5, true)
	if m > 0.01:
		var c := Color(warn, m)
		draw_line(Vector2(0, -3.5), Vector2(0, 0.5), c, 2.2, true)
		draw_circle(Vector2(0, 3.2), 1.2, c, true, -1.0, true)
