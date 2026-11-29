class_name FirstCatch
extends CanvasLayer
# The first catch in your park, as a comic cut-in (docs/design/game.md → The park tree, First catch). The camera stays;
# the whole park eases down to SLOW×. A short reaction at the spot, then a comic InsetPanel slides in from the screen
# edge away from it with a close-up of the guard and the actor holding its crime's prop, holds, slides out, and the
# park speeds up again.
# Once per park (sim.first_caught, saved). A click skips to the slide out and does nothing else; the wheel doesn't.

const SLOW := 0.1      # game speed at the bottom of the curve (× the player's own speed, which is never touched)
const EASE_IN := 1.0   # s real time, down to SLOW
const REACT := 0.5     # s: the reaction at the spot, before the panel comes in
const SLIDE := 0.3     # s: the panel sliding in, and out again
const PANEL := 2.0     # s the panel holds
const OUT := REACT + SLIDE + PANEL + SLIDE  # the panel is gone; the actor puffs; the park eases back
const HOLD := OUT - EASE_IN                 # s real time at SLOW
const EASE_OUT := 1.0  # s real time, back to 1×
const SIZE := Vector2(300, 200)  # panel px
const SAFE := Rect2(24, 96, 48, 150)  # screen inset kept clear for the HUD: left, top, right+left, bottom+top
## Reaction per crime kind: hooligan and litterbug get a bystander's shout, a thief's bills fly off, a spy gets a "!".
const SHOUTS := {"hooligan": "Hey!", "litterbug": "Bin it!"}
const GUARD := Palette.SKY
const ACTOR := Palette.BUTTER

var sim: ParkSim
var active := false
var t := 0.0  # s real time since it started
var panel := InsetPanel.new()
var _seen := 0  # sim.arrests already looked at
var _catch: Dictionary = {}
var _spot := Node2D.new()  # draws the reaction, in screen px

## Game speed factor `s` s into the moment: 1 → SLOW over EASE_IN, SLOW for HOLD, SLOW → 1 over EASE_OUT. Pure.
static func scale_at(s: float) -> float:
	if s < EASE_IN:
		return lerpf(1.0, SLOW, smoothstep(0.0, EASE_IN, s))
	if s < EASE_IN + HOLD:
		return SLOW
	return lerpf(SLOW, 1.0, smoothstep(EASE_IN + HOLD, EASE_IN + HOLD + EASE_OUT, s))

## How far the panel is in (0 = off screen, 1 = in place) `s` s into the moment. Pure.
static func slide_at(s: float) -> float:
	return clampf(minf((s - REACT) / SLIDE, (OUT - s) / SLIDE), 0.0, 1.0)

## The factor main multiplies the game speed by right now.
func scale() -> float:
	return scale_at(t) if active else 1.0

func _ready() -> void:
	layer = 30  # over the HUD, under the goal card and dialogs
	add_child(_spot)
	_spot.draw.connect(_draw_reaction)
	panel.content = _draw_closeup
	add_child(panel)

func _process(delta: float) -> void:
	step(delta)

## Look for the first real catch (once per park), then run the moment `delta` s of real time on.
func step(delta: float) -> void:
	if not visible:  # main hides it while away visiting: catches at home don't play, and one under way just ends
		_seen = sim.arrests.size()
		_stop()
		return
	if not active and not sim.first_caught:
		for a: Dictionary in sim.arrests.slice(_seen):
			if not a["wrongful"]:
				_start(a)
				break
	_seen = sim.arrests.size()
	if not active:
		return
	t += delta
	panel.slide = slide_at(t)
	panel.queue_redraw()
	_spot.queue_redraw()
	if t >= OUT and not _catch.is_empty():
		Motion.puff_at(get_parent(), IsoGrid.project(_catch["pos"]) - Vector2(0, WalkerView.LIFT + 5), Motion.ARREST_PUFF)  # in the world
		_catch = {}
	if t >= EASE_IN + HOLD + EASE_OUT:
		_stop()

func _start(a: Dictionary) -> void:
	active = true
	sim.first_caught = true
	t = 0.0
	_catch = a
	a["held"] = true  # Feedback leaves the puff to us
	var screen := Rect2(Vector2.ZERO, Vector2(1280, 720))
	if is_inside_tree():
		screen = get_viewport().get_visible_rect()
	var safe := Rect2(screen.position + SAFE.position, screen.size - SAFE.size)
	panel.open(_screen_spot(), SIZE, safe, screen, randi())

func _stop() -> void:
	active = false
	panel.slide = 0.0
	panel.queue_redraw()
	_spot.queue_redraw()

## The catch on screen (the actor's middle), with the camera where the player has it.
func _screen_spot() -> Vector2:
	var w := IsoGrid.project(_catch["pos"]) - Vector2(0, WalkerView.LIFT + 6)
	return get_viewport().get_canvas_transform() * w if is_inside_tree() else w

## A click while it runs: skip to the slide out, and nothing under the mouse gets it. The wheel still zooms.
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if active and mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		t = maxf(t, OUT - SLIDE)
		if is_inside_tree():
			get_viewport().set_input_as_handled()

## The beat at the spot: pops in over REACT, stays until the panel has landed, then fades.
func _draw_reaction() -> void:
	if not active or _catch.is_empty() or t > OUT:
		return
	var at := _screen_spot()
	var pop := clampf(t / (REACT * 0.6), 0.0, 1.0)
	var grow := 1.0 + 0.25 * sin(pop * PI)  # a little overshoot
	var fade := clampf((OUT - SLIDE - t) / 0.3, 0.0, 1.0)
	var kind := str(_catch.get("kind", ""))
	if kind == "thief":  # bills flutter off the spot
		for i in 4:
			var dir := Vector2.from_angle(-PI * (0.2 + 0.2 * i))
			var p := at + dir * (14.0 + 70.0 * (1.0 - pow(1.0 - clampf(t / 1.2, 0.0, 1.0), 2.0))) + Vector2(0, 10.0 * t * t)
			_spot.draw_set_transform(p, sin(t * 6.0 + i * 1.7) * 0.6 + dir.angle(), Vector2.ONE * pop)
			var bill := Squircle.points(Vector2.ZERO, Vector2(10, 6), 4.0, 16)
			_spot.draw_colored_polygon(bill, Color(Palette.BUTTER, fade))
			_spot.draw_colored_polygon(Squircle.points(Vector2.ZERO, Vector2(2.6, 2.6), 4.0, 12), Color(Palette.shade(Palette.BUTTER, 0.22), fade))
			bill.append(bill[0])
			_spot.draw_polyline(bill, Color(Palette.INK, 0.2 * fade), 1.0, true)
	elif SHOUTS.has(kind):  # a bystander shouts: a bubble up and to the side, its tail on the spot
		var text: String = SHOUTS[kind]
		var f := Palette.FONT_BOLD
		var size := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
		var tip := at + Vector2(-10, -16)
		_spot.draw_set_transform(tip, 0.0, Vector2.ONE * pop * grow)
		var c := Vector2(-size.x * 0.5 - 10.0, -30.0)
		var half := size * 0.5 + Vector2(12, 6)
		_spot.draw_colored_polygon(PackedVector2Array([Vector2(-6, -24), Vector2.ZERO, Vector2(-18, -24)]), Color(Palette.CLOUD, fade))
		var body := Squircle.points(c, half, 4.0, 32)
		_spot.draw_colored_polygon(body, Color(Palette.CLOUD, fade))
		body.append(body[0])
		_spot.draw_polyline(body, Color(Palette.INK, 0.2 * fade), 1.5, true)
		_spot.draw_string(f, c + Vector2(-size.x * 0.5, f.get_ascent(18) * 0.5 - 1.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(Palette.INK, fade))
	else:  # "!" pops over the action
		_spot.draw_set_transform(at + Vector2(0, -26), 0.0, Vector2.ONE * pop * grow)
		var mark := Color(Palette.shade(Palette.CORAL, 0.15), fade)
		_spot.draw_colored_polygon(Squircle.points(Vector2(0, -12), Vector2(10, 12) * 1.25, 4.0, 24), Color(Palette.CLOUD, fade))
		_spot.draw_colored_polygon(Squircle.points(Vector2(0, -15), Vector2(3.2, 7.5), 4.0, 16), mark)
		_spot.draw_colored_polygon(Squircle.points(Vector2(0, -1), Vector2(3.2, 3.2), 4.0, 12), mark)
	_spot.draw_set_transform(Vector2.ZERO)

func _draw_closeup(ci: CanvasItem, inner: PackedVector2Array) -> void:
	draw_closeup(ci, inner, str(_catch.get("kind", "")), t)

## The panel's picture: the guard (left) has the actor (right) by the shoulder; the actor holds up its prop. Static so
## tests/show_props.gd can draw all four.
static func draw_closeup(ci: CanvasItem, shape: PackedVector2Array, kind: String, s: float) -> void:
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		box = box.expand(p)
	var c := box.get_center()
	var half := box.size * 0.5
	ci.draw_colored_polygon(shape, Palette.SKY.lerp(Palette.CLOUD, 0.55))  # sky
	for band: Array in [[0.24, 2.0, Palette.GRASS], [0.38, 0.5, Palette.SAND]]:  # the ground, and a path across it
		var y0: float = c.y + half.y * band[0]
		var strip := PackedVector2Array([Vector2(box.position.x - 1, y0), Vector2(box.end.x + 1, y0),
			Vector2(box.end.x + 1, y0 + half.y * band[1] * 0.5), Vector2(box.position.x - 1, y0 + half.y * band[1] * 0.5)])
		for part in Geometry2D.intersect_polygons(shape, strip):
			ci.draw_colored_polygon(part, band[2])
	var floor := c.y + half.y * 0.48
	var bob := sin(s * 5.0) * 1.5
	var g := Vector2(c.x - half.x * 0.36, floor)
	var a := Vector2(c.x + half.x * 0.16, floor)
	_bean(ci, g, Vector2(30, 38), Palette.shade(GUARD, 0.3), GUARD, 1.0)
	_bean(ci, a + Vector2(0, -bob * 0.5), Vector2(26, 32), ACTOR, Color(Palette.INK, 0.0), -1.0, true)
	# the guard's hand on the actor's shoulder
	ci.draw_colored_polygon(Squircle.points(a + Vector2(-20, -52), Vector2(8, 7), 4.0, 16), Palette.shade(GUARD, 0.3))
	# the actor's arm up, holding the prop over its shoulder
	ci.draw_line(a + Vector2(18, -40), a + Vector2(30, -68 + bob), Palette.shade(ACTOR, 0.12), 7.0, true)
	draw_prop(ci, kind, a + Vector2(40, -84 + bob), 3.6)

## A face-forward bean for the close-up: shadow, body, cap, two eyes looking `look` (−1 left, 1 right).
static func _bean(ci: CanvasItem, foot: Vector2, half: Vector2, col: Color, cap: Color, look: float, caught := false) -> void:
	ci.draw_colored_polygon(Squircle.points(foot, Vector2(half.x, half.x * 0.3), 4.0, 24), Color(Palette.INK, 0.12))
	var mid := foot - Vector2(0, half.y)
	var body := Squircle.points(mid, half, 4.0, 32)
	ci.draw_colored_polygon(body, col)
	ci.draw_colored_polygon(Squircle.points(mid + Vector2(half.x * 0.35, 2), half * Vector2(0.55, 0.9), 4.0, 24), Palette.shade(col, 0.08))
	body.append(body[0])
	ci.draw_polyline(body, Color(Palette.INK, 0.3), 1.5, true)
	if cap.a > 0.0:
		ci.draw_colored_polygon(Squircle.points(foot - Vector2(0, half.y * 2.0 - 3.0), Vector2(half.x * 0.92, half.y * 0.32), 4.0, 24), cap)
	var eyes := mid + Vector2(look * half.x * 0.25, -half.y * 0.25)
	for dx: float in [-0.3, 0.3]:
		ci.draw_colored_polygon(Squircle.points(eyes + Vector2(dx * half.x, 0), Vector2(2.6, 3.4), 4.0, 12), Palette.INK)
	if caught:  # a small "o" of surprise
		ci.draw_arc(eyes + Vector2(0, half.y * 0.42), 3.5, 0.0, TAU, 16, Palette.INK, 1.5, true)
	else:  # a firm little line
		ci.draw_line(eyes + Vector2(-5, half.y * 0.42), eyes + Vector2(5, half.y * 0.42), Palette.INK, 1.5, true)

## The crime's prop centred on `c`, about 10×`s` px: spray can (hooligan), money bag (thief), notepad (spy),
## candy wrapper (litterbug). Anything else draws nothing.
static func draw_prop(ci: CanvasItem, kind: String, c: Vector2, s: float) -> void:
	var line := Color(Palette.INK, 0.25)
	match kind:
		"hooligan":  # a can, tilted, with its nozzle and a little cloud of spray
			ci.draw_set_transform(c, -0.35, Vector2.ONE * s)
			var can := Squircle.points(Vector2(0, 1), Vector2(3.2, 5.0), 4.0, 24)
			ci.draw_colored_polygon(can, Palette.CORAL)
			ci.draw_colored_polygon(Squircle.points(Vector2(1.4, 1), Vector2(1.6, 4.6), 4.0, 16), Palette.shade(Palette.CORAL, 0.12))
			ci.draw_colored_polygon(Squircle.points(Vector2(0, 0.5), Vector2(3.25, 1.2), 4.0, 16), Palette.CLOUD)  # label band
			ci.draw_colored_polygon(Squircle.points(Vector2(0, -4.6), Vector2(2.4, 1.4), 2.5, 16), Palette.STONE)  # cap
			ci.draw_colored_polygon(Squircle.points(Vector2(0.4, -6.4), Vector2(0.9, 0.8), 4.0, 12), Palette.shade(Palette.STONE, 0.22))
			can.append(can[0])
			ci.draw_polyline(can, line, 0.5, true)
			for p: Vector3 in [Vector3(-2.6, -7.6, 1.2), Vector3(-4.4, -8.6, 0.9), Vector3(-3.0, -9.8, 0.7)]:
				ci.draw_colored_polygon(Squircle.points(Vector2(p.x, p.y), Vector2(p.z, p.z), 2.0, 12), Palette.SKY)
		"thief":  # a round sack, tied at the neck, with a $
			ci.draw_set_transform(c, 0.0, Vector2.ONE * s)
			var bag := Squircle.points(Vector2(0, 1.5), Vector2(5.0, 4.2), 2.6, 32)
			ci.draw_colored_polygon(bag, Palette.WOOD)
			ci.draw_colored_polygon(Squircle.points(Vector2(0, 2.4), Vector2(4.2, 3.2), 2.6, 28), Palette.WOOD.lightened(0.12))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-1.6, -2.6), Vector2(1.6, -2.6), Vector2(2.8, -5.2), Vector2(-2.8, -5.2)]), Palette.WOOD)
			ci.draw_colored_polygon(Squircle.points(Vector2(0, -2.6), Vector2(2.2, 0.8), 4.0, 16), Palette.shade(Palette.WOOD, 0.22))  # tie
			bag.append(bag[0])
			ci.draw_polyline(bag, line, 0.5, true)
			ci.draw_set_transform(c, 0.0, Vector2.ONE * s * 0.1)
			var f := Palette.FONT_BOLD
			var w := f.get_string_size("$", HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x
			ci.draw_string(f, Vector2(-w * 0.5, 44), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 60, Palette.BUTTER)
		"spy":  # a notepad with written lines and a spiral on top, a pencil across
			ci.draw_set_transform(c, 0.12, Vector2.ONE * s)
			var pad := Squircle.points(Vector2.ZERO, Vector2(4.0, 5.0), 4.0, 24)
			ci.draw_colored_polygon(Squircle.points(Vector2(0.5, 0.6), Vector2(4.0, 5.0), 4.0, 24), Palette.CLOUD_SHADOW)
			ci.draw_colored_polygon(pad, Palette.CLOUD)
			pad.append(pad[0])
			ci.draw_polyline(pad, line, 0.5, true)
			for y: float in [-1.6, 0.4, 2.4]:
				ci.draw_line(Vector2(-2.6, y), Vector2(2.4 if y < 2.0 else 0.6, y), Palette.WATER, 0.6, true)
			for x: float in [-2.4, -0.8, 0.8, 2.4]:
				ci.draw_colored_polygon(Squircle.points(Vector2(x, -4.9), Vector2(0.55, 0.9), 2.0, 12), Palette.SKY)
			ci.draw_set_transform(c, -0.7, Vector2.ONE * s)
			ci.draw_colored_polygon(Squircle.points(Vector2(2.0, 3.6), Vector2(3.6, 0.7), 4.0, 16), Palette.BUTTER)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(5.4, 3.0), Vector2(5.4, 4.2), Vector2(6.8, 3.6)]), Palette.CLAY)
		"litterbug":  # a candy wrapper: a striped middle with a twisted, fanned end on each side
			ci.draw_set_transform(c, -0.25, Vector2.ONE * s)
			var wrap := Palette.CORAL
			for sx: float in [-1.0, 1.0]:
				var fan := PackedVector2Array([Vector2(3.0 * sx, -0.7), Vector2(7.0 * sx, -3.4), Vector2(7.6 * sx, -1.2),
					Vector2(6.6 * sx, 0.4), Vector2(7.4 * sx, 2.6), Vector2(3.0 * sx, 0.7)])
				ci.draw_colored_polygon(fan, Palette.shade(wrap, 0.12))
				fan.append(fan[0])
				ci.draw_polyline(fan, line, 0.4, true)
				ci.draw_colored_polygon(Squircle.points(Vector2(3.2 * sx, 0), Vector2(0.8, 1.1), 4.0, 12), Palette.shade(wrap, 0.22))  # twist
			var mid := Squircle.points(Vector2.ZERO, Vector2(3.4, 2.8), 3.0, 28)
			ci.draw_colored_polygon(mid, wrap)
			for x: float in [-1.4, 0.4, 2.2]:
				ci.draw_line(Vector2(x - 0.6, -2.4), Vector2(x + 0.6, 2.4), Palette.CLOUD, 0.7, true)
			mid.append(mid[0])
			ci.draw_polyline(mid, line, 0.4, true)
	ci.draw_set_transform(Vector2.ZERO)
