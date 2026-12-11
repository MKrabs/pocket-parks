class_name ScrollReveal
extends Control
# A parchment scroll that opens over any content: closed (rollers together) it rises from the bottom centre to the
# screen centre with a small spring overshoot; from the top of the overshoot the rollers part sideways and reveal the
# content, which shows only between them. Close is the same, reversed. Chapter ribbons unroll rightwards off the left roller's inner side, over the content.
# Timing is the pure `at()`; everything else reads it.

signal opened
signal closed
signal tab_pressed(i: int)
signal close_pressed

# --- Tuning (owner tunes these by feel) ---
const RISE := 0.3  # s, bottom → top of the overshoot
const PART := 0.4  # s, rollers part while the spring settles
const OVERSHOOT := 0.03  # of the rise distance
const SHEET_W := 0.80  # open sheet, share of the screen width
const SHEET_H := 0.85  # 0.86 leaves the top finial ~1 px from the edge at the overshoot (720p)  # share of the screen height
const ROLLER_W := 30.0
const CAP := 28.0  # turned end (collar, neck, ball) sticks out this far past the sheet
const MARGIN := 16.0  # parchment band above and below the content
const RIB_LEN := 96.0  # how far a ribbon reaches over the sheet from the left roller when fully unrolled
const RIB_H := 32.0
const RIB_GAP := 8.0
const HOVER_T := 0.14  # s, a hovered ribbon blends from grey to its colour (and back) over this long
const RIB_ACCENT_INSET := 4.0  # the accent line runs this far inside the ribbon's edge
const RIB_ACCENT_W := 2.0
const CLOSE_R := 14.0  # the close ball on the right roller's top finial
const CLOSE_HOVER := 2.0  # it swells this much under the mouse
const RIB_COLORS := [[Palette.RIBBON_RED, Palette.RIBBON_RED_ACCENT], [Palette.RIBBON_BLUE, Palette.RIBBON_BLUE_ACCENT],
	[Palette.RIBBON_GREEN, Palette.RIBBON_GREEN_ACCENT], [Palette.RIBBON_PLUM, Palette.RIBBON_PLUM_ACCENT]]

var content: Control
var _back := Control.new()  # parchment, drawn behind the content
var _clip := Control.new()
var _t := 0.0
var _opening := false
var _running := false
var _labels: Array = []
var _crowned: Array = []
var _current := -1
var _hover: Array[float] = []  # per ribbon, 0..1, eased towards the ribbon under the mouse
var close_hover := false
var crown_at := -1  # the ribbon whose crown pops in; crown_k: its scale (0..1, overshooting)
var crown_k := 1.0:
	set(v):
		crown_k = v
		queue_redraw()
var drain_at := -1  # the ribbon losing its colour, roller end first; drain_k: how far the grey has come (0..1)
var drain_k := 0.0:
	set(v):
		drain_k = v
		queue_redraw()
var new_at := -1  # the ribbon popping in; new_k: how far it has unrolled (0..1, overshooting)
var new_k := 1.0:
	set(v):
		new_k = v
		queue_redraw()
var ribbons := 1.0:  # how far the ribbons are unrolled on top of the rollers' gap (0: rolled in under a card)
	set(v):
		ribbons = v
		queue_redraw()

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
	# both layers sit behind this control's own _draw, so ribbons and rollers paint over the content
	_back.show_behind_parent = true
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.draw.connect(_draw_parchment)
	add_child(_back)
	_clip.show_behind_parent = true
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
		if _opening:
			opened.emit()  # keeps processing while open: the hover
		else:
			set_process(false)
			visible = false
			closed.emit()
	_layout()

func _process(dt: float) -> void:
	if _running:
		step(dt)
	var h := get_viewport().gui_get_hovered_control()
	var over := h != null and (h == self or is_ancestor_of(h))  # not when a card sits over the ribbons
	hover_at(get_local_mouse_position() if over else Vector2(-1e6, -1e6), dt)

## Ease the ribbons towards the one under `p` (and light the close ball) by `dt` seconds.
func hover_at(p: Vector2, dt: float) -> void:
	var target := tab_at(p)
	var changed := false
	_hover.resize(_labels.size())
	for i in _hover.size():
		var a := move_toward(_hover[i], 1.0 if i == target else 0.0, dt / HOVER_T)
		changed = changed or a != _hover[i]
		_hover[i] = a
	var c := p.distance_to(_close_centre()) <= CLOSE_R + CLOSE_HOVER
	if changed or c != close_hover:
		close_hover = c
		queue_redraw()

## How far ribbon `i` shows its colour (0 = grey, 1 = full colour): the current chapter always, others as hovered (0..1).
static func rib_tint(i: int, current: int, hover: float) -> float:
	return 1.0 if i == current else smoothstep(0.0, 1.0, hover)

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
	_back.size = size
	_back.queue_redraw()
	queue_redraw()

func set_tabs(labels: Array, crowned: Array, current: int) -> void:
	_labels = labels
	_crowned = crowned
	_current = current
	queue_redraw()

## The visible part of ribbon `i`, stacked bottom-up: it unrolls rightwards off the left roller as the rollers part.
func _ribbon(i: int) -> Rect2:
	var c := _centre()
	var left := inner_edges().x
	var label := Palette.FONT_BOLD.get_string_size(str(_labels[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x if i < _labels.size() else 0.0
	var fit := label + (18.0 if i < _crowned.size() and _crowned[i] else 0.0) + 34.0  # a long label gets a longer ribbon
	var w := maxf(RIB_LEN, fit) * _unroll(i)
	var bottom := c.y + _sheet().y / 2.0 - 40.0 - i * (RIB_H + RIB_GAP)
	return Rect2(left, bottom - RIB_H, w, RIB_H)

## Where ribbon `i`'s crown sits (its middle), in this control's px.
func crown_spot(i: int) -> Vector2:
	var r := _ribbon(i)
	return Vector2(r.position.x + 17.0, r.get_center().y)

## The crown: three points on a band, around its middle `o`, scaled by `s` (1 = on a ribbon, 14 px wide).
static func crown_points(o: Vector2, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in [Vector2(-7, 6), Vector2(-7, -5), Vector2(-3, 0), Vector2(0, -7), Vector2(3, 0), Vector2(7, -5), Vector2(7, 6)]:
		out.append(o + p * s)
	return out

func _unroll(i: int) -> float:
	return float(_state().gap) * ribbons * (new_k if i == new_at else 1.0)

func _close_centre() -> Vector2:
	return Vector2(inner_edges().y + ROLLER_W / 2.0, _centre().y - _sheet().y / 2.0 - 18.0)

func tab_at(p: Vector2) -> int:
	for i in _labels.size():
		if _ribbon(i).has_point(p):
			return i
	return -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not _running and event.position.distance_to(_close_centre()) <= CLOSE_R + CLOSE_HOVER:
			close_pressed.emit()
			accept_event()
			return
		var i := tab_at(event.position)
		if i >= 0:
			tab_pressed.emit(i)
			accept_event()

## Parchment behind the content, curling darker into each roller.
func _draw_parchment() -> void:
	var s := _sheet()
	var e := inner_edges()
	if e.y <= e.x:
		return
	var top := _centre().y - s.y / 2.0
	var shadow := Palette.INK
	shadow.a = 0.14
	_back.draw_rect(Rect2(e.x, top + 8.0, e.y - e.x, s.y), shadow)
	_back.draw_rect(Rect2(e.x, top, e.y - e.x, s.y), Palette.SAND)
	var curl := minf(12.0, (e.y - e.x) / 2.0)
	_back.draw_rect(Rect2(e.x, top, curl, s.y), Palette.shade(Palette.SAND, 0.12))
	_back.draw_rect(Rect2(e.y - curl, top, curl, s.y), Palette.shade(Palette.SAND, 0.12))

func _draw() -> void:
	var c := _centre()
	var s := _sheet()
	var e := inner_edges()
	var shadow := Palette.INK
	shadow.a = 0.14
	for i in _labels.size():
		_draw_ribbon(i)
	_draw_roller(e.x - ROLLER_W / 2.0, c.y, s.y, shadow)
	_draw_roller(e.y + ROLLER_W / 2.0, c.y, s.y, shadow)
	_draw_close(shadow)

func _draw_roller(x: float, y: float, h: float, shadow: Color) -> void:
	_roller_silhouette(Vector2(x, y + 8.0), h, shadow)
	_roller_silhouette(Vector2(x, y), h, Palette.WOOD)
	var shaft := Rect2(x - ROLLER_W / 2.0, y - h / 2.0, ROLLER_W, h)
	draw_rect(Rect2(shaft.position.x + ROLLER_W * 0.62, shaft.position.y, ROLLER_W * 0.38, h), Palette.shade(Palette.WOOD, 0.12))
	var shine := Palette.CLOUD
	shine.a = 0.35
	draw_rect(Rect2(shaft.position.x + 5.0, shaft.position.y, 4.0, h), shine)
	for k: float in [-1.0, 1.0]:  # turned ends: shade the collar's far side, a glint on the ball
		var e := y + k * h / 2.0
		draw_rect(Rect2(x - ROLLER_W / 2.0 - 5.0, e + k * 3.0 + 1.0, ROLLER_W + 10.0, 3.0), Palette.shade(Palette.WOOD, 0.22))
		draw_circle(Vector2(x - 3.0, e + k * 18.0 - 3.0), 3.0, shine)

## One roller as one shape: straight shaft, a collar wider than the shaft, a short neck, a ball finial.
func _roller_silhouette(c: Vector2, h: float, col: Color) -> void:
	draw_rect(Rect2(c.x - ROLLER_W / 2.0, c.y - h / 2.0, ROLLER_W, h), col)
	for k: float in [-1.0, 1.0]:
		var e := c.y + k * h / 2.0
		var collar := e + k * 3.0
		draw_rect(Rect2(c.x - ROLLER_W / 2.0 - 5.0, collar - 4.0, ROLLER_W + 10.0, 8.0), col)
		draw_circle(Vector2(c.x - ROLLER_W / 2.0 - 5.0, collar), 4.0, col)
		draw_circle(Vector2(c.x + ROLLER_W / 2.0 + 5.0, collar), 4.0, col)
		draw_rect(Rect2(c.x - 5.0, minf(e, e + k * 12.0), 10.0, 12.0), col)
		draw_circle(Vector2(c.x, e + k * 18.0), 10.0, col)

func _draw_ribbon(i: int) -> void:
	var r := _ribbon(i)
	r.position.x -= ROLLER_W / 2.0  # the root stays wound inside the roller
	r.size.x += ROLLER_W / 2.0
	var crowned: bool = i < _crowned.size() and _crowned[i]
	var pair: Array = RIB_COLORS[i % RIB_COLORS.size()]
	var t := rib_tint(i, _current, _hover[i] if i < _hover.size() else 0.0)
	_ribbon_body(r, Palette.RIBBON_GREY.lerp(pair[0], t), Palette.RIBBON_GREY_ACCENT.lerp(pair[1], t), r.position.x)
	var mid := r.position.y + r.size.y / 2.0
	if i == drain_at and drain_k < 1.0:  # draining: the colour stays right of the grey's edge, a bright seam on it
		var edge := r.position.x + r.size.x * drain_k
		_ribbon_body(r, pair[0], pair[1], edge)
		if drain_k > 0.0:
			draw_line(Vector2(edge, r.position.y), Vector2(edge, r.end.y), Color(Palette.CLOUD, 0.8), 2.0, true)
		t = maxf(t, 1.0 - drain_k)
	var ink := Palette.INK.lerp(Palette.CLOUD, t)  # dark on grey, light on colour
	ink.a = clampf((_unroll(i) - 0.75) / 0.25, 0.0, 1.0)  # the label shows once it has unrolled
	if ink.a <= 0.0:
		return
	var x := r.position.x + ROLLER_W / 2.0 + 10.0
	if crowned:
		var cc := Palette.shade(Palette.RIBBON_GREY, 0.35).lerp(pair[1], t)  # the crown takes the accent colour
		cc.a = ink.a
		var s := crown_k if i == crown_at else 1.0  # popping in: grows from its middle
		if s > 0.05:  # too small to triangulate before that
			draw_colored_polygon(crown_points(Vector2(x + 7.0, mid), s), cc)
		x += 18.0
	if i < _labels.size():
		draw_string(Palette.FONT_BOLD, Vector2(x, mid + 5.0), str(_labels[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)

## A ribbon's cloth, underside and accent line in `col` / `accent`, only right of `from` (r.position.x: all of it).
func _ribbon_body(r: Rect2, col: Color, accent: Color, from: float) -> void:
	var rx := r.end.x
	var mid := r.position.y + r.size.y / 2.0
	var notch := minf(10.0, r.size.x)
	var keep := PackedVector2Array([Vector2(from, r.position.y - 9.0), Vector2(rx + 9.0, r.position.y - 9.0),
		Vector2(rx + 9.0, r.end.y + 9.0), Vector2(from, r.end.y + 9.0)])
	var whole := from <= r.position.x
	var tail := PackedVector2Array([r.position, Vector2(rx, r.position.y), Vector2(rx - notch, mid), Vector2(rx, r.end.y),
		Vector2(r.position.x, r.end.y)])
	for p: PackedVector2Array in [tail] if whole else Geometry2D.intersect_polygons(tail, keep):
		draw_colored_polygon(p, col)
	var under := Rect2(maxf(r.position.x, from), r.end.y - 5.0, r.end.x - notch - maxf(r.position.x, from), 5.0)
	if under.size.x > 0.0:
		draw_rect(under, Palette.shade(col, 0.12))  # soft underside
	var k := RIB_ACCENT_INSET
	if r.size.x > ROLLER_W / 2.0 + notch + 2.0 * k:  # the accent line, open at the roller end where the ribbon is wound
		var line := PackedVector2Array([Vector2(r.position.x, r.position.y + k), Vector2(rx - k, r.position.y + k),
			Vector2(rx - notch - k, mid), Vector2(rx - k, r.end.y - k), Vector2(r.position.x, r.end.y - k)])
		for p: PackedVector2Array in [line] if whole else Geometry2D.intersect_polyline_with_polygon(line, keep):
			draw_polyline(p, accent, RIB_ACCENT_W, true)

## The right roller's top finial is a bigger ball with a ×: the way out (Esc and P work too).
func _draw_close(shadow: Color) -> void:
	var c := _close_centre()
	var r := CLOSE_R + (CLOSE_HOVER if close_hover else 0.0)
	var col := Palette.CLAY if close_hover else Palette.WOOD
	draw_circle(c + Vector2(0, 8), r, shadow)
	draw_circle(c, r, col)
	draw_circle(c + Vector2(r * 0.14, r * 0.14), r * 0.8, Palette.shade(col, 0.12))  # the far side, turned
	draw_circle(c - Vector2(r * 0.06, r * 0.06), r * 0.72, col)
	var x := Palette.CLOUD if close_hover else Palette.shade(Palette.WOOD, 0.35)
	var k := r * 0.34
	draw_line(c + Vector2(-k, -k), c + Vector2(k, k), x, 3.5, true)
	draw_line(c + Vector2(-k, k), c + Vector2(k, -k), x, 3.5, true)
