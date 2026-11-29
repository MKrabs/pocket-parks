class_name InsetPanel
extends Node2D
# A comic-style inset in screen space: a squircle frame with a tail pointing at a spot, placed beside the spot where the
# screen is empty and sliding in from that side. Whoever owns it sets `slide` (0 = off screen, 1 = in place) and
# draws what is inside through `content`. First used by FirstCatch.

const GAP := 64.0         # px between the spot and the panel's near edge (the tail spans it)
const TAIL_WIDTH := 28.0  # px at the panel edge
const TAIL_SHORT := 12.0  # the tip stops this far before the spot
const PAD := 8.0          # frame thickness around the content

var target := Vector2.ZERO  # screen px the tail points at
var rect := Rect2()         # where the panel sits once in place
var from := Vector2.RIGHT   # the side it slides in from (and out to)
var slide := 0.0
var content: Callable      # func(ci: CanvasItem, inner: Rect2) -> void, inner = rect minus the frame
var _screen := Rect2()

## Where a panel of `size` goes for a spot at `target`, inside `safe` (the screen minus the HUD). Pure.
## Beside the spot on the emptier side (spot on the left → panel on the right, entering from the right), clamped into
## `safe`. If clamping would put it over the spot, it goes above or below instead. {rect: Rect2, from: Vector2}.
static func place(target: Vector2, size: Vector2, safe: Rect2) -> Dictionary:
	var right := target.x < safe.get_center().x
	var at := Vector2(target.x + GAP if right else target.x - GAP - size.x, target.y - size.y * 0.5)
	var from := Vector2.RIGHT if right else Vector2.LEFT
	var r := _clamp(Rect2(at, size), safe)
	if r.grow(GAP * 0.5).has_point(target):  # no room beside it: above or below, whichever is emptier
		var below := target.y < safe.get_center().y
		at = Vector2(target.x - size.x * 0.5, target.y + GAP if below else target.y - GAP - size.y)
		from = Vector2.DOWN if below else Vector2.UP
		r = _clamp(Rect2(at, size), safe)
	return {"rect": r, "from": from}

static func _clamp(r: Rect2, safe: Rect2) -> Rect2:
	r.position = r.position.clamp(safe.position, safe.end - r.size)
	return r

## Aim at `at` (screen px) with a panel of `size`, inside `safe` of `screen`; starts off screen.
func open(at: Vector2, size: Vector2, safe: Rect2, screen: Rect2) -> void:
	var p := place(at, size, safe)
	target = at
	rect = p["rect"]
	from = p["from"]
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
	if slide <= 0.0:
		return
	var r := Rect2(rect.position + offset(), rect.size)
	var c := r.get_center()
	var half := r.size * 0.5
	var line := Color(Palette.INK, 0.2)
	# the tail leaves the side facing the spot, its base slid along that edge towards the spot; it grows as it lands
	var side := -from
	var along := Vector2(side.y, side.x).abs()
	var base := c + side * half
	var reach := along.dot(half) - 34.0
	base += along * clampf((target - base).dot(along), -reach, reach)
	var tip := base.lerp(target - (target - base).normalized() * TAIL_SHORT, _ease())
	var w := along * TAIL_WIDTH * 0.5
	draw_colored_polygon(Squircle.points(c + Vector2(3, 5), half, 5.0, 48), Color(Palette.INK, 0.1))  # soft shadow
	var frame := Squircle.points(c, half, 5.0, 48)
	draw_colored_polygon(frame, Palette.CLOUD)
	frame.append(frame[0])
	draw_polyline(frame, line, 1.5, true)
	draw_colored_polygon(PackedVector2Array([base - w - side * 6.0, tip, base + w - side * 6.0]), Palette.CLOUD)
	draw_polyline(PackedVector2Array([base - w, tip, base + w]), line, 1.5, true)
	if content.is_valid():
		content.call(self, r.grow(-PAD))
