class_name ScrollReveal
extends Control
# A parchment scroll that opens over any content: closed (rollers together) it rises from the bottom centre to the
# screen centre with a small spring overshoot; from the top of the overshoot the rollers part sideways and reveal the
# content, which shows only between them. Close is the same, reversed. Chapter ribbons hang off the left roller.
# Timing is the pure `at()`; everything else reads it.

signal opened
signal closed
signal tab_pressed(i: int)

# --- Tuning (owner tunes these by feel) ---
const RISE := 0.45  # s, bottom → top of the overshoot
const PART := 0.6  # s, rollers part while the spring settles
const OVERSHOOT := 0.05  # of the rise distance
const SHEET_W := 0.62  # open sheet, share of the screen width
const SHEET_H := 0.76  # share of the screen height
const ROLLER_W := 34.0
const CAP := 12.0  # roller knobs stick out this far past the sheet
const MARGIN := 16.0  # parchment band above and below the content
const RIB_LEN := 140.0  # how far a ribbon hangs out left of the roller
const RIB_H := 34.0
const RIB_GAP := 10.0
const RIB_CURRENT := 16.0  # the current chapter's ribbon hangs out this much further
const RIB_COLORS := [Palette.CLAY, Palette.SKY, Palette.MOSS, Palette.BUTTER]

var content: Control
var _clip := Control.new()
var _t := 0.0
var _opening := false
var _running := false
var _labels: Array = []
var _crowned: Array = []
var _current := -1

func _init(c: Control) -> void:
	content = c

## Timing at `t` seconds into an open (or a close): y 0 = closed at the bottom, 1 = at the centre (above 1 during the
## overshoot); gap 0 = rollers together, 1 = fully apart. A close is the open played backwards.
static func at(t: float, opening: bool) -> Dictionary:
	var s := clampf(t if opening else RISE + PART - t, 0.0, RISE + PART)
	if s <= RISE:
		var u := s / RISE
		return {y = (1.0 + OVERSHOOT) * (1.0 - pow(1.0 - u, 3.0)), gap = 0.0}
	var v := (s - RISE) / PART
	# ponytail: a hand-shaped damped wobble (one small undershoot), not a spring integrator
	return {y = 1.0 + OVERSHOOT * pow(1.0 - v, 2.0) * cos(TAU * v), gap = 0.5 - 0.5 * cos(PI * v)}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_layout)
	_clip.clip_contents = true
	_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clip)
	_clip.add_child(content)
	visible = false
	set_process(false)

func open() -> void:
	_start(true)

func close() -> void:
	_start(false)

func _start(opening: bool) -> void:
	if _running and opening != _opening:
		_t = RISE + PART - _t  # turn around mid-way, from where it is
	elif not _running:
		_t = 0.0
	_opening = opening
	_running = true
	visible = true
	set_process(true)
	step(0.0)

## Advance the animation by `dt` seconds (the demo calls it directly to freeze a frame).
func step(dt: float) -> void:
	_t = minf(_t + dt, RISE + PART)
	if _t >= RISE + PART and _running:
		_running = false
		set_process(false)
		if _opening:
			opened.emit()
		else:
			visible = false
			closed.emit()
	_layout()

func _process(dt: float) -> void:
	step(dt)

func _state() -> Dictionary:
	return at(_t, _opening)

func _sheet() -> Vector2:
	return Vector2(size.x * SHEET_W, size.y * SHEET_H)

func _centre() -> Vector2:
	var h := _sheet().y
	var bottom := size.y + h / 2.0 + CAP + 8.0  # just below the screen
	return Vector2(size.x / 2.0, lerpf(bottom, size.y / 2.0, _state().y))

## x of the left roller's inner edge and of the right one's, in this control's coordinates.
func inner_edges() -> Vector2:
	var half := float(_state().gap) * _sheet().x / 2.0
	var cx := size.x / 2.0
	return Vector2(cx - half, cx + half)

func _layout() -> void:
	var c := _centre()
	var s := _sheet()
	var e := inner_edges()
	_clip.position = Vector2(e.x, c.y - s.y / 2.0 + MARGIN)
	_clip.size = Vector2(e.y - e.x, s.y - 2.0 * MARGIN)
	content.size = Vector2(s.x, s.y - 2.0 * MARGIN)
	content.position = Vector2(c.x - s.x / 2.0 - e.x, 0.0)  # content stays put; the rollers uncover it
	queue_redraw()

func set_tabs(labels: Array, crowned: Array, current: int) -> void:
	_labels = labels
	_crowned = crowned
	_current = current
	queue_redraw()

## Ribbon `i`, stacked bottom-up; its right end tucks under the left roller.
func _ribbon(i: int) -> Rect2:
	var c := _centre()
	var right := inner_edges().x - ROLLER_W / 2.0
	var w := RIB_LEN + ROLLER_W / 2.0 + (RIB_CURRENT if i == _current else 0.0)
	var bottom := c.y + _sheet().y / 2.0 - 40.0 - i * (RIB_H + RIB_GAP)
	return Rect2(right - w, bottom - RIB_H, w, RIB_H)

func tab_at(p: Vector2) -> int:
	for i in _labels.size():
		if _ribbon(i).has_point(p):
			return i
	return -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var i := tab_at(event.position)
		if i >= 0:
			tab_pressed.emit(i)
			accept_event()

func _draw() -> void:
	var c := _centre()
	var s := _sheet()
	var e := inner_edges()
	var top := c.y - s.y / 2.0
	var shadow := Palette.INK
	shadow.a = 0.14
	# parchment (behind the content), curling darker into each roller
	if e.y > e.x:
		draw_rect(Rect2(e.x, top + 8.0, e.y - e.x, s.y), shadow)
		draw_rect(Rect2(e.x, top, e.y - e.x, s.y), Palette.SAND)
		var curl := minf(12.0, (e.y - e.x) / 2.0)
		draw_rect(Rect2(e.x, top, curl, s.y), Palette.shade(Palette.SAND, 0.12))
		draw_rect(Rect2(e.y - curl, top, curl, s.y), Palette.shade(Palette.SAND, 0.12))
	for i in _labels.size():
		_draw_ribbon(i)
	_draw_roller(e.x - ROLLER_W / 2.0, c.y, s.y, shadow)
	_draw_roller(e.y + ROLLER_W / 2.0, c.y, s.y, shadow)

func _draw_roller(x: float, y: float, h: float, shadow: Color) -> void:
	var half := Vector2(ROLLER_W / 2.0, h / 2.0 + 4.0)
	draw_colored_polygon(Squircle.points(Vector2(x, y + 8.0), half, 10.0, 64), shadow)
	draw_colored_polygon(Squircle.points(Vector2(x, y), half, 10.0, 64), Palette.shade(Palette.WOOD, 0.12))
	draw_colored_polygon(Squircle.points(Vector2(x - 3.0, y), half - Vector2(7.0, 6.0), 10.0, 64), Palette.WOOD)
	var shine := Palette.CLOUD
	shine.a = 0.35
	draw_colored_polygon(Squircle.points(Vector2(x - 7.0, y), Vector2(2.5, h / 2.0 - 16.0), 10.0, 32), shine)
	for k in [-1.0, 1.0]:  # knobs
		var kc := Vector2(x, y + k * (h / 2.0 + CAP))
		draw_colored_polygon(Squircle.points(kc, Vector2(ROLLER_W * 0.42, CAP), 4.0, 32), Palette.shade(Palette.WOOD, 0.22))
		draw_colored_polygon(Squircle.points(kc - Vector2(2.0, 2.0), Vector2(ROLLER_W * 0.3, CAP * 0.6), 4.0, 32), Palette.shade(Palette.WOOD, 0.08))

func _draw_ribbon(i: int) -> void:
	var r := _ribbon(i)
	var crowned: bool = i < _crowned.size() and _crowned[i]
	var col: Color = Palette.STONE if crowned else RIB_COLORS[i % RIB_COLORS.size()]
	var l := r.position.x
	var mid := r.position.y + RIB_H / 2.0
	var tail := PackedVector2Array([Vector2(l, r.position.y), r.position + Vector2(r.size.x, 0), r.end,
		Vector2(l, r.end.y), Vector2(l + 12.0, mid)])
	draw_colored_polygon(tail, col)
	draw_rect(Rect2(l + 12.0, r.end.y - 5.0, r.size.x - 12.0, 5.0), Palette.shade(col, 0.12))  # soft underside
	var x := l + 22.0
	if crowned:
		var b := Vector2(x, mid + 6.0)
		draw_colored_polygon(PackedVector2Array([b, b + Vector2(0, -11), b + Vector2(4, -6), b + Vector2(7, -13),
			b + Vector2(10, -6), b + Vector2(14, -11), b + Vector2(14, 0)]), Palette.shade(Palette.STONE, 0.35))
		x += 20.0
	if i < _labels.size():
		draw_string(Palette.FONT_BOLD, Vector2(x, mid + 6.0), str(_labels[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Palette.INK)
