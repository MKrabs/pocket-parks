class_name FirstCatch
extends CanvasLayer
# The first catch in your park as a guided slow-motion scene (docs/design/game.md → First catch, second pass).
# near:  a guard is closing in on a wanted actor (within NEAR_TILES): the park eases down to NEAR× and the camera
#        zooms and pans so the action sits centred in its own half of the screen (an accusation skips this).
# catch: the arrest lands. The park slows to a freeze while the reaction (Effect) plays to its peak and holds; the
#        rest of the park fades towards grey (FocusView) except the guard, the actor and the building; the picture
#        (InsetPanel: the guard and the actor holding its crime's prop) slides into the other half; a bubble says what
#        happened. Clicks step through the bubbles (Steps); the wheel never does.
# out:   after the last click everything animates out, then speed and camera ease back to what the player had.
# Once per park (sim.first_caught, saved). Wrongful arrests don't count. Hidden while visiting: one under way ends.

const NEAR := 0.35      # game speed while the guard closes in (× the player's own speed, which is never touched)
const NEAR_TILES := 3.0 # a guard this close to a wanted actor starts it
const NEAR_MAX := 5.0   # s real time: no catch by then (it got away) → ease back
const AFTER_HOLD := 1.0 # s real time back in the park after the tree closes before a catch can start
const EASE_IN := 1.0    # s: down to NEAR, camera in
const REACT := 0.5      # s: the reaction plays to its peak while the park freezes
const SLIDE := 0.3      # s: the picture slides in
const TALK := REACT + SLIDE  # the first bubble pops; clicks advance from here
const OUT := 0.4        # s: everything animates out
const EASE_OUT := 1.0   # s: then speed and camera back
const ZOOM := 1.8
const SAFE := Rect2(24, 96, 48, 246)  # screen inset kept clear for the HUD: left, top, then right+left, bottom (150)+top
const GUARD := Palette.SKY
const ACTOR := Palette.BUTTER
const HEADLINES := {"hooligan": "Graffiti on the %s!", "thief": "The %s was robbed!",
	"litterbug": "Litter all over the %s!", "spy": "A spy was snooping on the %s!"}
const GUARD_LINE := "Guards catch anyone they see up to no good. The fine is yours, and stolen money comes back."
const ACCUSE_LINE := "You can accuse anyone you suspect. Accuse an innocent guest, though, and you pay."
const SENT_LINE := "Troublemakers are sent by other parks and hide among your guests. More guards, fewer surprises."

var sim: ParkSim
var map: ParkMap   # building names for the bubble, footprints for the colour focus
var cam: Camera2D  # null in tests: nothing moves
var phase := ""    # "" | near | catch | out
var hold := false  # main sets it while the park tree is up: a catch then waits until it closes
var t := 0.0       # s real time in this phase
var _hold_left := 0.0  # s real time still to wait after hold ends
var steps := Steps.new()
var panel := InsetPanel.new()
var _from_speed := 1.0  # speed and camera weight when this phase began
var _from_cam := 0.0
var _home := {}         # the player's camera: pos, zoom
var _right := false     # the action is in the right half
var _near := {}         # {id (guest, -1 = none), guard}
var _catch := {}
var _seen := 0          # sim.arrests already looked at
var _focus := FocusView.new()
var _spot := Node2D.new()  # the stand-in actor and the reaction, in screen px
var _talk := Node2D.new()  # the bubble, over the panel

## lerp from → to while `s` goes start → start + dur, smoothly. Pure.
static func glide(from: float, to: float, s: float, dur: float, start := 0.0) -> float:
	return lerpf(from, to, smoothstep(start, start + dur, s))

## Game speed factor `s` s into `phase`, which began at `from`. Pure.
static func speed_at(ph: String, s: float, from := 1.0) -> float:
	match ph:
		"near": return glide(1.0, NEAR, s, EASE_IN)
		"catch": return glide(from, 0.0, s, REACT)
		"out": return glide(from, 1.0, s, EASE_OUT, OUT)
	return 1.0

## How far the camera is from the player's (0) to the framed action (1) `s` s into `phase`. Pure.
static func cam_at(ph: String, s: float, from := 0.0) -> float:
	match ph:
		"near": return glide(0.0, 1.0, s, EASE_IN)
		"catch": return glide(from, 1.0, s, EASE_IN)
		"out": return glide(from, 0.0, s, EASE_OUT, OUT)
	return 0.0

## Camera position that puts world point `w` at `at` on a `view`-sized screen at `zoom`. Pure.
static func frame(w: Vector2, at: Vector2, view: Vector2, zoom: float) -> Vector2:
	return w - (at - view * 0.5) / zoom

## The bubble's first line. Pure.
static func headline(kind: String, place: String) -> String:
	return HEADLINES.get(kind, "Trouble at the %s!") % place

## The factor main multiplies the game speed by right now.
func scale() -> float:
	return speed_at(phase, t, _from_speed)

func _ready() -> void:
	layer = 30  # over the HUD, under the goal card and dialogs
	for n: Node in [_focus, _spot, panel, _talk]:
		add_child(n)
	_spot.draw.connect(_draw_spot)
	_talk.draw.connect(_draw_talk)
	panel.content = _draw_closeup

func _process(delta: float) -> void:
	step(delta)

## Look for the first real catch (once per park), then run the scene `delta` s of real time on.
func step(delta: float) -> void:
	if not visible:  # main hides it while away visiting: catches at home don't play, and one under way just ends
		_seen = sim.arrests.size()
		if phase != "":
			_end()
		return
	if hold:
		_hold_left = AFTER_HOLD
	elif phase in ["", "near"]:
		_hold_left = maxf(_hold_left - delta, 0.0)
	if _hold_left > 0.0 and phase in ["", "near"]:  # arrests stay unseen: the first one plays a moment after the tree closes
		if phase == "near":
			_end()
		return
	if phase in ["", "near"] and not sim.first_caught:
		for a: Dictionary in sim.arrests.slice(_seen):
			if not a["wrongful"]:
				_start_catch(a)
				break
	_seen = sim.arrests.size()
	if phase == "" and not sim.first_caught:
		_look_near()
	if phase == "":
		return
	t += delta
	if phase == "near" and (t > NEAR_MAX or _near_gone()):
		_enter("out")
	if phase == "out" and t >= OUT and not _catch.is_empty():
		Motion.puff_at(get_parent(), _actor_world(), Motion.ARREST_PUFF)  # in the world
		_catch = {}
	if phase == "out" and t >= OUT + EASE_OUT:
		_end()
		return
	_apply_cam()
	var gone := clampf(t / OUT, 0.0, 1.0) if phase == "out" else 0.0
	panel.slide = 0.0 if phase == "near" else (1.0 - gone if phase == "out" else clampf((t - REACT) / SLIDE, 0.0, 1.0))
	_focus.amount = 0.0 if phase == "near" else (1.0 - gone if phase == "out" else smoothstep(0.0, REACT, t))
	_focus.spots = _focus_spots() if _focus.amount > 0.0 else []
	panel.queue_redraw()
	_spot.queue_redraw()
	_talk.queue_redraw()

## A guard closing in on a wanted actor: start easing in on them.
func _look_near() -> void:
	for g: Dictionary in sim.guests:
		if not g["wanted"]:
			continue
		for i in sim.staff.size():
			var s: Dictionary = sim.staff[i]
			if s["kind"] == "guard" and s["pos"].distance_to(g["pos"]) <= NEAR_TILES:
				expect(g["id"], i)
				return

## Start the approach on guest `id` (−1: none, it just times out) and guard `guard`. Also used by the demo.
func expect(id: int, guard: int, at := Vector2.ZERO) -> void:
	_near = {"id": id, "guard": guard, "pos": at}
	_begin()
	_enter("near")

func _near_gone() -> bool:
	return _near["id"] >= 0 and sim.guests.all(func(g: Dictionary) -> bool: return g["id"] != _near["id"])

func _start_catch(a: Dictionary) -> void:
	sim.first_caught = true
	a["held"] = true  # Feedback leaves the puff to us
	_catch = a
	if phase == "":
		_begin()
	_enter("catch")
	var screen := Rect2(Vector2.ZERO, Vector2(1280, 720))
	if is_inside_tree():
		screen = get_viewport().get_visible_rect()
	var p := InsetPanel.place(_right, _safe(screen))
	panel.open(p["rect"], p["from"], screen, randi())
	var origin: Variant = a.get("origin")
	var lines: Array[String] = [headline(str(a.get("kind", "")), _place_name(origin)) + "\n" +
		("Your guard caught the %s: +$%d." if a["guard"] >= 0 else "You caught the %s: +$%d.") % [a.get("kind", "troublemaker"), a["amount"]],
		GUARD_LINE if a["guard"] >= 0 else ACCUSE_LINE, SENT_LINE]
	steps = Steps.new(lines)

## Remember the player's camera and pick the half the action sits in.
func _begin() -> void:
	var view := Vector2(1280, 720)
	if cam:
		_home = {"pos": cam.position, "zoom": cam.zoom}
		cam.set_process(false)  # no keys, wheel or drag while we hold the camera
		cam.set_process_unhandled_input(false)
	if is_inside_tree():
		view = get_viewport().get_visible_rect().size
	_right = _screen(_action_world()).x > view.x * 0.5

func _enter(p: String) -> void:
	_from_speed = scale()
	_from_cam = cam_at(phase, t, _from_cam)
	phase = p
	t = 0.0

func _end() -> void:
	phase = ""
	_catch = {}
	_focus.amount = 0.0
	panel.slide = 0.0
	if cam:
		cam.set_process(true)
		cam.set_process_unhandled_input(true)
	panel.queue_redraw()
	_spot.queue_redraw()
	_talk.queue_redraw()

func _safe(screen: Rect2) -> Rect2:
	return Rect2(screen.position + SAFE.position, screen.size - SAFE.size)

func _apply_cam() -> void:
	if not cam or _home.is_empty() or not is_inside_tree():
		return
	var w := cam_at(phase, t, _from_cam)
	var screen := get_viewport().get_visible_rect()
	var safe := _safe(screen)
	var at := Vector2(safe.position.x + safe.size.x * (0.75 if _right else 0.25), safe.get_center().y)
	var target := frame(_action_world(), at, screen.size, ZOOM)
	cam.position = _home["pos"].lerp(target, w)
	cam.zoom = _home["zoom"].lerp(Vector2.ONE * ZOOM, w)

## Where the camera frames: between the guard and the actor (just the actor for an accusation), in world px.
func _action_world() -> Vector2:
	var a := _actor_world()
	var gi: int = (_catch if not _catch.is_empty() else _near).get("guard", -1)
	if gi >= 0 and gi < sim.staff.size():
		var g := IsoGrid.project(sim.staff[gi]["pos"]) - Vector2(0, 10)
		if g.distance_to(a) < 120.0:
			return (a + g) * 0.5
	return a

func _actor_world() -> Vector2:
	var cell: Vector2 = Vector2.ZERO
	if not _catch.is_empty():
		cell = _catch["pos"]
	elif not _near.is_empty():
		cell = _near["pos"]
		for g: Dictionary in sim.guests:
			if g["id"] == _near["id"]:
				cell = g["pos"]
	return IsoGrid.project(cell) - Vector2(0, WalkerView.LIFT + 6)

func _screen(w: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * w if is_inside_tree() else w

func _zoom() -> float:
	return get_viewport().get_canvas_transform().get_scale().x if is_inside_tree() else 1.0

func _place_name(origin: Variant) -> String:
	if map and origin is Vector2i and map.buildings.has(origin):
		var n: String = Buildings.get_def(map.buildings[origin])["name"]
		return n.get_slice(" · ", n.get_slice_count(" · ") - 1).to_lower()  # "Habitat · Fence" → "fence"
	if map and origin is Vector2i and map.habitats.has(origin):
		return "habitat"
	return "park"

## Stays in colour: the actor, the guard and the building, as soft round spots in screen px.
func _focus_spots() -> Array[Vector3]:
	var z := _zoom()
	var a := _screen(_actor_world())
	var out: Array[Vector3] = [Vector3(a.x, a.y, 30.0 * z)]
	var gi: int = _catch.get("guard", -1)
	if gi >= 0 and gi < sim.staff.size():
		var g := _screen(IsoGrid.project(sim.staff[gi]["pos"]) - Vector2(0, 10))
		out.append(Vector3(g.x, g.y, 24.0 * z))
	var origin: Variant = _catch.get("origin")
	if map and origin is Vector2i and (map.buildings.has(origin) or map.habitats.has(origin)):
		var cs := map.cells(origin)
		var mid := Vector2.ZERO
		for c in cs:
			mid += IsoGrid.to_screen(c)
		var b := _screen(mid / maxf(cs.size(), 1) - Vector2(0, 14))
		out.append(Vector3(b.x, b.y, (26.0 + 18.0 * sqrt(cs.size())) * z))
	return out

## A click once the bubble is up: the next bubble, or close after the last. Every click in the scene is ours;
## the wheel isn't.
func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if phase == "catch" and mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		advance()
		if is_inside_tree():
			get_viewport().set_input_as_handled()

## The next bubble (also the demo's auto-click). Does nothing before the first bubble is up.
func advance() -> void:
	if phase == "catch" and t >= TALK and steps.next():
		_enter("out")

## Ready for a click: the bubble is up.
func waiting() -> bool:
	return phase == "catch" and t >= TALK + SpeechBubble.POP

func _fade() -> float:
	return 1.0 - clampf(t / OUT, 0.0, 1.0) if phase == "out" else 1.0

## The actor, still standing where it was caught (the sim has taken it already), and the reaction at its peak.
func _draw_spot() -> void:
	if _catch.is_empty() or phase == "near":
		return
	var z := _zoom()
	var foot := _screen(_actor_world() + Vector2(0, 6))
	var alpha := _fade()
	_spot.draw_colored_polygon(Squircle.points(foot, Vector2(4.0, 2.0) * z, 4.0, 16), Color(Palette.INK, 0.15 * alpha))
	var body := Squircle.points(foot - Vector2(0, 4.8 * z), Vector2(4.0, 4.8) * z, 4.0, 20)
	_spot.draw_colored_polygon(body, Color(ACTOR, alpha))
	body.append(body[0])
	_spot.draw_polyline(body, Color(Palette.INK, 0.3 * alpha), 1.0, true)
	var p := Effect.progress(t, REACT) if phase == "catch" else Effect.PEAK
	Effect.draw(_spot, str(_catch.get("kind", "")), _screen(_actor_world()), p, alpha, 1.3)

## What happened, then the explanations, under the picture.
func _draw_talk() -> void:
	if phase == "near" or phase == "" or panel.rect.size == Vector2.ZERO:
		return
	var s := t - TALK if phase == "catch" else 1.0
	var c := Vector2(panel.rect.get_center().x, panel.rect.end.y - 40.0) + panel.offset()
	SpeechBubble.draw(_talk, c, steps.current(), minf(panel.rect.size.x - 60.0, 440.0), 17, SpeechBubble.pop_at(s),
		_fade(), "Click to close" if steps.last() else "Click to continue")

func _draw_closeup(ci: CanvasItem, inner: PackedVector2Array) -> void:
	draw_closeup(ci, inner, str(_catch.get("kind", "")), t)

## The panel's picture: the guard (left) has the actor (right) by the shoulder; the actor holds up its prop. Sized to
## the panel. Static so tests/show_props.gd can draw all four.
static func draw_closeup(ci: CanvasItem, shape: PackedVector2Array, kind: String, s: float) -> void:
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		box = box.expand(p)
	var c := box.get_center()
	var half := box.size * 0.5
	var k := minf(box.size.x / 300.0, box.size.y / 200.0)
	ci.draw_colored_polygon(shape, Palette.SKY.lerp(Palette.CLOUD, 0.55))  # sky
	for band: Array in [[0.24, 2.0, Palette.GRASS], [0.38, 0.5, Palette.SAND]]:  # the ground, and a path across it
		var y0: float = c.y + half.y * band[0]
		var strip := PackedVector2Array([Vector2(box.position.x - 1, y0), Vector2(box.end.x + 1, y0),
			Vector2(box.end.x + 1, y0 + half.y * band[1] * 0.5), Vector2(box.position.x - 1, y0 + half.y * band[1] * 0.5)])
		for part in Geometry2D.intersect_polygons(shape, strip):
			ci.draw_colored_polygon(part, band[2])
	var floor := c.y + half.y * 0.48
	var bob := sin(s * 5.0) * 1.5 * k
	var g := Vector2(c.x - 50.0 * k, floor)
	var a := Vector2(c.x + 24.0 * k, floor)
	_bean(ci, g, Vector2(30, 38) * k, Palette.shade(GUARD, 0.3), GUARD, 1.0, false, k)
	_bean(ci, a + Vector2(0, -bob * 0.5), Vector2(26, 32) * k, ACTOR, Color(Palette.INK, 0.0), -1.0, true, k)
	# the guard's hand on the actor's shoulder
	ci.draw_colored_polygon(Squircle.points(a + Vector2(-20, -52) * k, Vector2(8, 7) * k, 4.0, 16), Palette.shade(GUARD, 0.3))
	# the actor's arm up, holding the prop over its shoulder
	ci.draw_line(a + Vector2(18, -40) * k, a + Vector2(30 * k, -68 * k + bob), Palette.shade(ACTOR, 0.12), 7.0 * k, true)
	draw_prop(ci, kind, a + Vector2(40 * k, -84 * k + bob), 3.6 * k)

## A face-forward bean for the close-up: shadow, body, cap, two eyes looking `look` (−1 left, 1 right).
static func _bean(ci: CanvasItem, foot: Vector2, half: Vector2, col: Color, cap: Color, look: float, caught := false, k := 1.0) -> void:
	ci.draw_colored_polygon(Squircle.points(foot, Vector2(half.x, half.x * 0.3), 4.0, 24), Color(Palette.INK, 0.12))
	var mid := foot - Vector2(0, half.y)
	var body := Squircle.points(mid, half, 4.0, 32)
	ci.draw_colored_polygon(body, col)
	ci.draw_colored_polygon(Squircle.points(mid + Vector2(half.x * 0.35, 2 * k), half * Vector2(0.55, 0.9), 4.0, 24), Palette.shade(col, 0.08))
	body.append(body[0])
	ci.draw_polyline(body, Color(Palette.INK, 0.3), 1.5 * k, true)
	if cap.a > 0.0:
		ci.draw_colored_polygon(Squircle.points(foot - Vector2(0, half.y * 2.0 - 3.0 * k), Vector2(half.x * 0.92, half.y * 0.32), 4.0, 24), cap)
	var eyes := mid + Vector2(look * half.x * 0.25, -half.y * 0.25)
	for dx: float in [-0.3, 0.3]:
		ci.draw_colored_polygon(Squircle.points(eyes + Vector2(dx * half.x, 0), Vector2(2.6, 3.4) * k, 4.0, 12), Palette.INK)
	if caught:  # a small "o" of surprise
		ci.draw_arc(eyes + Vector2(0, half.y * 0.42), 3.5 * k, 0.0, TAU, 16, Palette.INK, 1.5 * k, true)
	else:  # a firm little line
		ci.draw_line(eyes + Vector2(-5 * k, half.y * 0.42), eyes + Vector2(5 * k, half.y * 0.42), Palette.INK, 1.5 * k, true)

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
