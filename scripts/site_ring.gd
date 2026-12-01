class_name SiteRing
extends Node2D
# A build site's progress ring on a CREAM badge. Stalled (nobody can build it): inside the ring a small
# CORAL sign loops back and forth from a dot to a soft warning triangle with an exclamation mark.
# Its own node so only it redraws.

const R := 7.5  # ring radius
const SIGN := 5.0  # the sign's reach from its centre (circle radius = rounded triangle's apex)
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

## The sign's outline: an apex-up triangle with corners rounded by a circle (triangle + circle, Minkowski).
## At m=0 the triangle is a point, so it's a circle; corners never get sharper than 40% of SIGN.
static func sign_points(m: float) -> PackedVector2Array:
	var s := SIGN * 0.6 * m  # triangle circumradius
	var r := SIGN - s  # corner rounding
	var down := Vector2(0, s * 0.25)  # keep the triangle centred in the ring
	var pts := PackedVector2Array()
	for k in 3:
		var a := -PI / 2 + TAU * k / 3
		var v := Vector2(cos(a), sin(a)) * s + down
		for i in 9:
			var b := a - PI / 3 + (TAU / 3) * i / 8.0
			pts.append(v + Vector2(cos(b), sin(b)) * r)
	return pts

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
	var m := morph(_t)
	draw_colored_polygon(sign_points(m), Palette.CORAL)
	if m > 0.01:
		var c := Color(Palette.CREAM, m)
		draw_line(Vector2(0, -2.0), Vector2(0, 0.9), c, 1.8, true)
		draw_circle(Vector2(0, 2.6), 0.95, c, true, -1.0, true)
