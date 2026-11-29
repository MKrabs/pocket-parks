class_name GotAwayNotice
extends CanvasLayer
# Back home after a thief we sent got away from a friend's park: a comic panel (InsetPanel) of the thief running off
# with the bag, and a bubble saying so. A click closes it, and only then does the park tree count it (main: `closed`).

signal closed

const SLIDE := 0.35  # s in (and out)
const SIZE := Vector2(380, 230)

var panel := InsetPanel.new()
var host := ""
var t := 0.0
var _closing := false
var _talk := Node2D.new()

static func line(who: String) -> String:
	return "Your thief got away from %s's park!" % who

func _ready() -> void:
	layer = 30  # like FirstCatch: over the HUD, under the goal card and dialogs
	add_child(panel)
	add_child(_talk)
	panel.content = _draw_picture
	_talk.draw.connect(_draw_talk)

func is_open() -> bool:
	return host != ""

func open(who: String) -> void:
	host = who
	t = 0.0
	_closing = false
	var screen := get_viewport().get_visible_rect() if is_inside_tree() else Rect2(0, 0, 1280, 720)
	var r := Rect2(screen.get_center() - SIZE * Vector2(0.5, 0.65), SIZE)
	panel.open(r, Vector2.DOWN, screen, randi())

## Close it (a click, or a test): it slides away and `closed` fires once.
func close() -> void:
	if is_open() and not _closing and t >= SLIDE:
		_closing = true
		t = 0.0
		closed.emit()

func _input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if is_open() and mb and mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		close()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not is_open():
		return
	t += delta
	panel.slide = (1.0 - t / SLIDE) if _closing else t / SLIDE
	if _closing and t >= SLIDE:
		host = ""
		panel.slide = 0.0
	panel.queue_redraw()
	_talk.queue_redraw()

func _draw_talk() -> void:
	if not is_open():
		return
	var pop := SpeechBubble.pop_at(t - SLIDE) if not _closing else 1.0
	var c := Vector2(panel.rect.get_center().x, panel.rect.end.y + 4.0) + panel.offset()
	SpeechBubble.draw(_talk, c, line(host), SIZE.x - 40.0, 18, pop, 1.0 - t / SLIDE if _closing else 1.0, "Click to close")

## The thief, bag over its shoulder, running off along the path, with a few dust puffs behind it.
func _draw_picture(ci: CanvasItem, shape: PackedVector2Array) -> void:
	var box := Rect2(shape[0], Vector2.ZERO)
	for p in shape:
		box = box.expand(p)
	var c := box.get_center()
	var k := box.size.y / 200.0
	ci.draw_colored_polygon(shape, Palette.SKY.lerp(Palette.CLOUD, 0.55))
	var ground := PackedVector2Array([Vector2(box.position.x - 1, c.y + 10 * k), Vector2(box.end.x + 1, c.y + 10 * k),
		box.end + Vector2(1, 1), Vector2(box.position.x - 1, box.end.y + 1)])
	for part in Geometry2D.intersect_polygons(shape, ground):
		ci.draw_colored_polygon(part, Palette.GRASS)
	var bob := absf(sin(t * 9.0)) * 4.0 * k
	var foot := Vector2(c.x + 30 * k, c.y + 40 * k - bob)
	for i in 3:  # dust kicked up behind
		ci.draw_colored_polygon(Squircle.points(foot + Vector2(-46 - i * 22, -4 - i * 3) * k, Vector2(9 - i * 2, 6 - i) * k, 4.0, 16),
			Color(Palette.CLOUD, 0.9 - i * 0.2))
	FirstCatch._bean(ci, foot, Vector2(26, 32) * k, FirstCatch.ACTOR, Color(Palette.INK, 0.0), 1.0, false, k)
	ci.draw_line(foot + Vector2(-16, -40) * k, foot + Vector2(-30, -66) * k, Palette.shade(FirstCatch.ACTOR, 0.12), 7.0 * k, true)
	FirstCatch.draw_prop(ci, "thief", foot + Vector2(-38, -80) * k, 3.6 * k)
