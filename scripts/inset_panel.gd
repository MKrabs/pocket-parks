class_name InsetPanel
extends Node2D
# A comic panel in screen space: an odd-shaped frame (trapezoid, parallelogram or an irregular 6–12-gon, random per
# open). place() is the split view: the panel takes the screen half away from the action and slides in from its outer
# edge. No tail: whoever owns it marks the spot itself. The owner sets `slide` (0 = off screen, 1 = in place) and draws what is inside
# through `content`. First used by FirstCatch.

const PAD := 7.0     # the white gutter between the frame and the picture

var rect := Rect2()         # where the panel's bounds sit once in place
var from := Vector2.RIGHT   # the side it slides in from (and out to)
var shape := PackedVector2Array()  # the frame, relative to rect.position
var slide := 0.0
var content: Callable      # func(ci: CanvasItem, inner: PackedVector2Array) -> void, the picture's outline in screen px
var _screen := Rect2()

## The split view: the panel fills the half of `safe` (the screen minus the HUD) away from the action, `gap` px off
## the middle line, and slides in from that half's outer edge. Action on the right → panel in the left half, entering
## from the left. {rect: Rect2, from: Vector2}. Pure.
static func place(action_right: bool, safe: Rect2, gap := 16.0) -> Dictionary:
	var w := safe.size.x * 0.5 - gap
	var x := safe.position.x if action_right else safe.position.x + safe.size.x * 0.5 + gap
	return {"rect": Rect2(x, safe.position.y, w, safe.size.y), "from": Vector2.LEFT if action_right else Vector2.RIGHT}

## A comic panel's outline inside Rect2(0, 0, size), from `seed`. Pure. One of: a trapezoid, a parallelogram, or an
## irregular 6–12-gon (corners cut at random). Always a simple polygon that spans most of the box.
static func comic_shape(size: Vector2, seed: int) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var w := size.x
	var h := size.y
	match rng.randi_range(0, 2):
		0:  # trapezoid: one long side narrowed
			var a := rng.randf_range(0.05, 0.13) * w
			var b := rng.randf_range(0.05, 0.13) * w
			if rng.randi() % 2:
				return PackedVector2Array([Vector2(a, 0), Vector2(w - b, 0), Vector2(w, h), Vector2(0, h)])
			return PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w - b, h), Vector2(a, h)])
		1:  # parallelogram, leaning either way
			var s := rng.randf_range(0.06, 0.12) * w
			if rng.randi() % 2:
				return PackedVector2Array([Vector2(s, 0), Vector2(w, 0), Vector2(w - s, h), Vector2(0, h)])
			return PackedVector2Array([Vector2(0, 0), Vector2(w - s, 0), Vector2(w, h), Vector2(s, h)])
	# irregular: the box with some corners cut and every vertex nudged a little
	var pts := PackedVector2Array()
	var corners := [Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)]
	var cuts := rng.randi_range(2, 4)  # 4 corners + one extra vertex per cut corner: 6–8 sides, up to 12 with kinks
	var first := rng.randi_range(0, 3)
	for i in 4:
		var cut := posmod(i - first, 4) < cuts
		var c: Vector2 = corners[i]
		var prev: Vector2 = corners[(i + 3) % 4]
		var next: Vector2 = corners[(i + 1) % 4]
		var j := Vector2(rng.randf_range(0.0, 0.04) * w, rng.randf_range(0.0, 0.05) * h)
		var inward := (Vector2(w, h) * 0.5 - c).sign() * j
		if cut:
			pts.append(c + (prev - c).normalized() * rng.randf_range(0.06, 0.16) * minf(w, h) + inward * 0.5)
			pts.append(c + (next - c).normalized() * rng.randf_range(0.06, 0.16) * minf(w, h) + inward * 0.5)
		else:
			pts.append(c + inward)
		if rng.randf() < 0.35:  # a kink in the middle of the next edge
			var mid := (c + next) * 0.5 + (next - c).normalized() * rng.randf_range(-0.15, 0.15) * (next - c).length()
			pts.append(mid + (Vector2(w, h) * 0.5 - mid).normalized() * rng.randf_range(0.0, 0.03) * minf(w, h))
	return pts

## Rest at `r`, slide in from the `dir` edge of `screen`, frame shape from `seed`; starts off screen.
func open(r: Rect2, dir: Vector2, screen: Rect2, seed := 0) -> void:
	rect = r
	from = dir
	shape = comic_shape(r.size, seed)
	_screen = screen
	slide = 0.0
	queue_redraw()

## How far from its resting place the panel is drawn: just past the screen edge at slide 0.
func offset() -> Vector2:
	var far := 0.0
	match from:
		Vector2.RIGHT: far = _screen.end.x - rect.position.x
		Vector2.LEFT: far = rect.end.x - _screen.position.x
		Vector2.DOWN: far = _screen.end.y - rect.position.y
		_: far = rect.end.y - _screen.position.y
	return from * (far + 20.0) * (1.0 - _ease())

func _ease() -> float:
	return 1.0 - pow(1.0 - clampf(slide, 0.0, 1.0), 3.0)

func _draw() -> void:
	if slide <= 0.0 or shape.size() < 3:
		return
	var at := rect.position + offset()
	var outer := Transform2D(0.0, at) * shape
	draw_colored_polygon(Transform2D(0.0, at + Vector2(4, 6)) * shape, Color(Palette.INK, 0.1))  # soft shadow
	draw_colored_polygon(outer, Palette.CLOUD)
	var inner: PackedVector2Array = Geometry2D.offset_polygon(outer, -PAD, Geometry2D.JOIN_MITER)[0]
	if content.is_valid():
		content.call(self, inner)
	for poly: PackedVector2Array in [outer, inner]:
		var line := poly.duplicate()
		line.append(line[0])
		draw_polyline(line, Color(Palette.INK, 0.22 if poly == outer else 0.14), 1.5, true)
