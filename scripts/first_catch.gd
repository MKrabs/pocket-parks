class_name FirstCatch
extends Node2D
# The first catch in your park (docs/design/game.md → The park tree, First catch): the game eases down to SLOW×, the
# camera eases onto the guard (or the spot) and the actor, who holds up its crime's prop, then everything eases back.
# Once per park (sim.first_caught, saved). A click during it skips to the ease back; the click does nothing else.

const SLOW := 0.1      # game speed at the bottom of the curve (× the player's own speed, which is never touched)
const EASE_IN := 1.0   # s real time, down to SLOW
const HOLD := 2.5      # s real time at SLOW
const EASE_OUT := 1.0  # s real time, back to 1×
const ZOOM := 1.8      # camera zoom while it frames the catch
const PROP_SIZE := 3.0
const BODY := Palette.BUTTER  # the actor's bean (the sim drops it on arrest; this node draws it until it puffs)

var sim: ParkSim
var cam: Camera2D
var active := false
var t := 0.0  # s real time since it started
var _seen := 0  # sim.arrests already looked at
var _catch: Dictionary = {}
var _focus := Vector2.ZERO  # world px
var _from_pos := Vector2.ZERO
var _from_zoom := Vector2.ONE

## Game speed factor `s` s into the moment: 1 → SLOW over EASE_IN, SLOW for HOLD, SLOW → 1 over EASE_OUT. Pure.
static func scale_at(s: float) -> float:
	if s < EASE_IN:
		return lerpf(1.0, SLOW, smoothstep(0.0, EASE_IN, s))
	if s < EASE_IN + HOLD:
		return SLOW
	return lerpf(SLOW, 1.0, smoothstep(EASE_IN + HOLD, EASE_IN + HOLD + EASE_OUT, s))

## How far the camera is moved onto the catch (0 = where the player had it, 1 = framed). Follows the speed curve.
static func weight_at(s: float) -> float:
	return (1.0 - scale_at(s)) / (1.0 - SLOW)

## The factor main multiplies the game speed by right now.
func scale() -> float:
	return scale_at(t) if active else 1.0

func _ready() -> void:
	z_index = 1390  # above walkers, below Feedback's coins and puffs

func _process(delta: float) -> void:
	step(delta)

## Look for the first real catch (once per park), then run the moment `delta` s of real time on.
func step(delta: float) -> void:
	if not visible:  # main hides it while away visiting: catches at home don't play, and one under way just ends
		_seen = sim.arrests.size()
		active = false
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
	var w := weight_at(t)
	cam.position = _from_pos.lerp(_focus, w)
	cam.zoom = _from_zoom.lerp(Vector2.ONE * ZOOM, w)
	if t >= EASE_IN + HOLD and not _catch.is_empty():
		Motion.puff_at(get_parent(), _actor_at(), Motion.ARREST_PUFF)
		_catch = {}
	if t >= EASE_IN + HOLD + EASE_OUT:
		active = false
	queue_redraw()

func _start(a: Dictionary) -> void:
	active = true
	sim.first_caught = true
	t = 0.0
	_catch = a
	a["held"] = true  # Feedback leaves the puff to us
	var spot := IsoGrid.project(a["pos"])
	var g: int = a["guard"]
	_focus = (spot + IsoGrid.project(sim.staff[g]["pos"])) * 0.5 if g >= 0 and g < sim.staff.size() else spot
	_focus.y -= 14.0  # people stand up from the ground: centre on their middle, the prop above in view
	_from_pos = cam.position
	_from_zoom = cam.zoom

func _actor_at() -> Vector2:
	return IsoGrid.project(_catch["pos"]) - Vector2(0, WalkerView.LIFT + 5)

## A click while it runs: skip to the ease back, and nothing under the mouse gets it.
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if active and mb and mb.pressed:
		t = maxf(t, EASE_IN + HOLD)
		if is_inside_tree():
			get_viewport().set_input_as_handled()

func _draw() -> void:
	if not active or _catch.is_empty():
		return
	var foot := IsoGrid.project(_catch["pos"]) - Vector2(0, WalkerView.LIFT)
	var half := Vector2(4.5, 6.0)
	draw_colored_polygon(Squircle.points(foot, Vector2(half.x, half.x * 0.5), 4.0, 16), Color(Palette.INK, 0.15))
	var body := Squircle.points(foot - Vector2(0, half.y), half, 4.0, 20)
	draw_colored_polygon(body, BODY)
	body.append(body[0])
	draw_polyline(body, Color(Palette.INK, 0.3), 1.0, true)
	var pop := minf(t / 0.35, 1.0)  # the prop pops up over the head
	var bob := sin(t * 3.0) * 1.0
	draw_prop(self, str(_catch.get("kind", "")), foot - Vector2(0, half.y * 2.0 + 12.0 + bob), PROP_SIZE * (1.0 - pow(1.0 - pop, 3.0)))

## The crime's prop centred on `c`, about 10×`s` px: spray can (hooligan), money bag (thief), notepad (spy),
## crumpled wrapper (litterbug). Anything else draws nothing.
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
		"litterbug":  # a crumpled wrapper: a lumpy ball with creases and a twisted end
			ci.draw_set_transform(c, 0.3, Vector2.ONE * s)
			var ball := PackedVector2Array()
			for i in 14:
				var a := i * TAU / 14.0
				var r := 4.2 + (0.8 if i % 3 == 0 else -0.3 if i % 2 == 0 else 0.3)
				ball.append(Vector2(cos(a), sin(a)) * Vector2(r, r * 0.9))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(3.4, -0.6), Vector2(6.6, -2.4), Vector2(6.2, 1.8), Vector2(3.4, 0.8)]), Palette.shade(Palette.BUTTER, 0.12))
			ci.draw_colored_polygon(ball, Palette.BUTTER)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-3.8, 0.2), Vector2(-1.0, 1.0), Vector2(1.6, 3.6), Vector2(-1.4, 3.8)]), Palette.CORAL)
			ball.append(ball[0])
			ci.draw_polyline(ball, line, 0.5, true)
			ci.draw_polyline(PackedVector2Array([Vector2(-2.4, -2.2), Vector2(-0.4, -0.6), Vector2(1.8, -2.4)]), Palette.shade(Palette.BUTTER, 0.22), 0.5, true)
			ci.draw_polyline(PackedVector2Array([Vector2(0.4, 0.4), Vector2(2.2, 1.4)]), Palette.shade(Palette.BUTTER, 0.22), 0.5, true)
	ci.draw_set_transform(Vector2.ZERO)
