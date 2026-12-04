class_name StarMap
extends Node2D
# The park tree's background and pan/zoom space: a night sky with seeded stars, a few pulsing, and now and then a faint
# background constellation. Anything added to `content` moves and zooms with the sky (no parallax).
# Assumes StarMap sits at the screen origin (its local space = viewport space).
# Input: left drag pans, wheel / pinch zoom around the cursor, two-finger swipe pans (IsoCamera.input_action),
# Home or a double click recentres on (0, 0). A press that doesn't move past DRAG_THRESHOLD is a click: `clicked`.

signal clicked(map_pos: Vector2)
signal handled  # the player dragged, scrolled or zoomed the map: any glide running is dropped

const ZOOM_MIN := 0.5
const ZOOM_MAX := 2.0
const MARGIN := 200.0  # map px the centre may go past `bounds`
const DRAG_THRESHOLD := 6.0  # screen px; less movement than this is a click
const SKY_PAD := 1400.0  # ponytail: stars cover bounds + this, enough for 1280 px at zoom 0.5; derive from the view if windows grow
const STAR_DENSITY := 1.0 / 2600.0  # stars per map px²
const PULSE_SHARE := 0.1
const PULSE_GROUPS := 12  # pulsing stars share a few rhythms, so each group is one cached mesh with its own fade
const CONST_EVERY := Vector2(20.0, 40.0)  # s between background constellations
const CONST_FADE := 1.0  # s in and s out
const CONST_LIFE := 4.0  # s from first to last light
const CONST_LINK := Vector2(60.0, 200.0)  # map px a constellation line may span
const CONST_HOP := 110.0  # the line length it prefers

var content := Node2D.new()
var world := Node2D.new()  # sky + content; its transform is the pan and zoom
var sky_seed := 7
var bounds := Rect2(-600, -400, 1200, 800):
	set(v):
		bounds = v
		_stars = make_stars(sky_seed, bounds.grow(MARGIN + SKY_PAD))
		_build_sky()
		pan = pan
var keep_clear: Array[Vector2] = []  # map points (tree nodes) constellations stay away from
var keep_clear_radius := 90.0
var zoom := 1.0:
	set(v):
		zoom = clampf(v, ZOOM_MIN, ZOOM_MAX)
		_apply()
var pan := Vector2.ZERO:  # the map point at the centre of the screen
	set(v):
		pan = clamp_pan(v, bounds, MARGIN)
		_apply()
var next_constellation := 0.0  # s until the next one; set in _ready, a demo may shorten it

var _stars: Array[Dictionary] = []
var _sky := Node2D.new()  # glow + still stars: drawn once per bounds, then only moved by `world`
var _pulse: Array[Node2D] = []  # one node per pulse group; per frame only its modulate changes
var _live := Node2D.new()  # the constellation, redrawn only while it is lit
var _live_lit := false
var _glow_mesh: ArrayMesh
var _still_mesh: ArrayMesh
var _t := 0.0
var _const := PackedVector2Array()
var _const_age := 0.0
var _rng := RandomNumberGenerator.new()
var _press := Vector2.ZERO
var _down := false
var _moved := false
var _tween: Tween

func _ready() -> void:
	_rng.seed = sky_seed
	next_constellation = _rng.randf_range(CONST_EVERY.x, CONST_EVERY.y) if next_constellation <= 0.0 else next_constellation
	_sky.draw.connect(_draw_sky)
	world.add_child(_sky)
	for g in PULSE_GROUPS:
		var n := Node2D.new()
		n.draw.connect(func() -> void: n.draw_mesh(n.get_meta("mesh"), null))
		_pulse.append(n)
		world.add_child(n)
	_live.draw.connect(_draw_live)
	world.add_child(_live)
	bounds = bounds
	world.add_child(content)
	add_child(world)
	get_viewport().size_changed.connect(_apply)
	_apply()

func _view() -> Vector2:
	return get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)

func _apply() -> void:
	world.scale = Vector2.ONE * zoom
	world.position = _view() / 2.0 - pan * zoom
	queue_redraw()

func screen_to_map(p: Vector2) -> Vector2:
	return (p - _view() / 2.0) / zoom + pan

func map_to_screen(p: Vector2) -> Vector2:
	return (p - pan) * zoom + _view() / 2.0

func center_on(p: Vector2, animate := true) -> void:
	if _tween:
		_tween.kill()
	if not animate:
		pan = p
		return
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "pan", clamp_pan(p, bounds, MARGIN), 0.45)

# --- pure ---

static func clamp_pan(p: Vector2, b: Rect2, margin: float) -> Vector2:
	var r := b.grow(margin)
	return p.clamp(r.position, r.end)

## The pan that keeps the map point under `cursor` (screen) still when the zoom goes from z0 to z1 (already clamped).
static func pan_for_zoom(p: Vector2, z0: float, z1: float, cursor: Vector2, view: Vector2) -> Vector2:
	var under := (cursor - view / 2.0) / z0 + p
	return under - (cursor - view / 2.0) / z1

static func is_drag(from: Vector2, to: Vector2) -> bool:
	return from.distance_to(to) > DRAG_THRESHOLD

static func make_stars(s: int, area: Rect2) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	var out: Array[Dictionary] = []
	for i in int(area.get_area() * STAR_DENSITY):
		var roll := rng.randf()
		out.append({
			"pos": Vector2(rng.randf_range(area.position.x, area.end.x), rng.randf_range(area.position.y, area.end.y)),
			"r": 2.4 if roll > 0.95 else (1.6 if roll > 0.75 else 1.0),
			"a": rng.randf_range(0.45, 1.0),
			"pulse": rng.randf() < PULSE_SHARE,
			"group": rng.randi() % PULSE_GROUPS,
		})
	return out

static func _clear_of(a: Vector2, b: Vector2, keep: Array[Vector2], radius: float) -> bool:
	for k in keep:
		if Geometry2D.get_closest_point_to_segment(k, a, b).distance_to(k) < radius:
			return false
	return true

## 4–7 brighter stars in `area`, chained by hops of about CONST_HOP, with every star and line at least `radius` from `keep`.
## Empty when none fits.
static func make_constellation(stars: Array[Dictionary], area: Rect2, keep: Array[Vector2], radius: float,
		rng: RandomNumberGenerator) -> PackedVector2Array:
	var cand: Array[Vector2] = []
	for s in stars:
		if s.r > 1.2 and area.has_point(s.pos) and _clear_of(s.pos, s.pos, keep, radius):
			cand.append(s.pos)
	if cand.size() < 4:
		return PackedVector2Array()
	for attempt in 12:
		var path := PackedVector2Array([cand[rng.randi() % cand.size()]])
		var want := rng.randi_range(4, 7)
		while path.size() < want:
			var last := path[path.size() - 1]
			var best := Vector2.INF
			var best_score := INF
			var dir := (last - path[path.size() - 2]).normalized() if path.size() > 1 else Vector2.ZERO
			for c in cand:
				var d := last.distance_to(c)
				var score := absf(d - CONST_HOP)
				if d >= CONST_LINK.x and d <= CONST_LINK.y and score < best_score and not path.has(c) \
						and dir.dot((c - last) / d) > -0.2 and _clear_of(last, c, keep, radius):  # no sharp doubling back
					best = c
					best_score = score
			if best == Vector2.INF:
				break
			path.append(best)
		if path.size() >= 4:
			return path
	return PackedVector2Array()

# --- sky ---

func _process(delta: float) -> void:
	_t += delta
	if _const.is_empty():
		next_constellation -= delta
		if next_constellation <= 0.0:
			var area := Rect2(screen_to_map(Vector2.ZERO), _view() / zoom).grow(-minf(_view().x, _view().y) * 0.1 / zoom)
			_const = make_constellation(_stars, area, keep_clear, keep_clear_radius, _rng)
			_const_age = 0.0
			# none fits this view (nodes everywhere): try again soon
			next_constellation = _rng.randf_range(CONST_EVERY.x, CONST_EVERY.y) if not _const.is_empty() else 2.0
	else:
		_const_age += delta
		if _const_age > CONST_LIFE:
			_const = PackedVector2Array()
	for g in _pulse.size():
		_pulse[g].modulate.a = 0.55 + 0.45 * sin(_t * pulse_speed(g) + g * 2.4)
	if not _const.is_empty() or _live_lit:
		_live.queue_redraw()

static func pulse_speed(g: int) -> float:
	return 0.8 + 0.8 * fposmod(g * 0.618, 1.0)  # rad/s: a 4–8 s breath

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _view()), Palette.DEEP_NIGHT)

## Triangles for `stars` (small fans; alpha in the vertex colour), one draw call however many there are.
static func star_mesh(stars: Array) -> ArrayMesh:
	var v := PackedVector2Array()
	var col := PackedColorArray()
	var c := Palette.STAR
	for s in stars:
		c.a = s.a
		var n := 6 if s.r < 1.2 else (8 if s.r < 2.0 else 10)  # few sides: these are 2–5 px dots
		for i in n:
			v.append_array([s.pos, s.pos + Vector2.from_angle(TAU * i / n) * s.r, s.pos + Vector2.from_angle(TAU * (i + 1) / n) * s.r])
			col.append_array([c, c, c])
	return _mesh(v, col)

## The soft round glow behind the centre: rings fading out to 1100 px, the same curve as 30 stacked 4.5% discs.
static func glow_mesh() -> ArrayMesh:
	var v := PackedVector2Array()
	var col := PackedColorArray()
	var a := func(r: float) -> Color:
		var c := Palette.NIGHT
		c.a = 1.0 - pow(0.955, clampf((1100.0 - r) / 35.0 + 1.0, 0.0, 30.0)) if r <= 1100.0 else 0.0
		return c
	for ring in 44:
		var r0 := ring * 25.0
		var r1 := r0 + 25.0
		for i in 64:
			var d0 := Vector2.from_angle(TAU * i / 64.0)
			var d1 := Vector2.from_angle(TAU * (i + 1) / 64.0)
			v.append_array([d0 * r0, d0 * r1, d1 * r1, d0 * r0, d1 * r1, d1 * r0])
			col.append_array([a.call(r0), a.call(r1), a.call(r1), a.call(r0), a.call(r1), a.call(r0)])
	return _mesh(v, col)

static func _mesh(v: PackedVector2Array, col: PackedColorArray) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_COLOR] = col
	var m := ArrayMesh.new()
	if not v.is_empty():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func _build_sky() -> void:
	if not _glow_mesh:
		_glow_mesh = glow_mesh()
	_still_mesh = star_mesh(_stars.filter(func(s: Dictionary) -> bool: return not s.pulse))
	_sky.queue_redraw()
	for g in _pulse.size():
		_pulse[g].set_meta("mesh", star_mesh(_stars.filter(func(s: Dictionary) -> bool: return s.pulse and s.group == g)))
		_pulse[g].queue_redraw()

func _draw_sky() -> void:
	_sky.draw_mesh(_glow_mesh, null)
	_sky.draw_mesh(_still_mesh, null)

func _draw_live() -> void:
	var lit := clampf(minf(_const_age, CONST_LIFE - _const_age) / CONST_FADE, 0.0, 1.0) if not _const.is_empty() else 0.0
	_live_lit = lit > 0.0
	if not _live_lit:
		return
	var line := Palette.STAR_LINE
	line.a = 0.4 * lit
	_live.draw_polyline(_const, line, 1.0 / zoom, true)
	var c := Palette.STAR
	c.a = 0.5 * lit
	for p in _const:
		_live.draw_circle(p, 2.6, c)

# --- input ---

func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and k.keycode == KEY_HOME:
		center_on(Vector2.ZERO)
		return
	var mb := event as InputEventMouseButton
	if mb and mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed and mb.double_click:
			center_on(Vector2.ZERO)
			_down = false
		elif mb.pressed:
			_down = true
			_moved = false
			_press = mb.position
		elif _down:
			_down = false
			if not _moved:
				clicked.emit(screen_to_map(mb.position))
		return
	var mm := event as InputEventMouseMotion
	if mm and _down:
		_moved = _moved or is_drag(_press, mm.position)
		if _moved:
			_by_hand()
			pan -= mm.relative / zoom
		return
	var a := IsoCamera.input_action(event, zoom)
	if a.pan != Vector2.ZERO or a.zoom != 1.0:
		_by_hand()
	if a.pan != Vector2.ZERO:
		pan += a.pan
	if a.zoom != 1.0:
		var at: Vector2 = (event as InputEventMouseButton).position if event is InputEventMouseButton \
			else ((event as InputEventGesture).position if event is InputEventGesture else _view() / 2.0)
		var z0 := zoom
		zoom = zoom * a.zoom
		pan = pan_for_zoom(pan, z0, zoom, at, _view())

func _by_hand() -> void:
	if _tween:
		_tween.kill()
	handled.emit()
