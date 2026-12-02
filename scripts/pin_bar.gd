class_name PinBar
extends VBoxContainer
# Pinned park-tree nodes under the park name (docs/design/game.md → Pins), where the goal card was: the node as it
# looks in the tree, its name and progress dots. A claimable pin glows. A click emits `pressed` (its card opens).

signal pressed(id: String)

const ICON := 40.0
const DOT := 4.0
# An unpinned row (owner tunes by feel): it slides left and fades, then its gap closes.
const OUT_TIME := 0.22  # s
const OUT_SLIDE := 48.0  # px
const OUT_SCALE := 0.85
const CLOSE_TIME := 0.16  # s, the gap closing

var _drawn: Array = []  # [[id, state, needs]] the rows were built for

class Icon extends Control:  # the node on a patch of night sky; redraws every frame only while claimable
	var d: Dictionary
	var state := ""
	var n := Vector2i.ZERO
	var pts := Vector2i.ZERO
	var t := 0.0
	func _process(delta: float) -> void:
		if state == "claimable":
			t += delta
			queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		draw_colored_polygon(Squircle.points(c, c, 4.0, 32), Palette.DEEP_NIGHT)
		draw_set_transform(c, 0.0, Vector2.ONE * 0.5)
		TreeNodeView.draw_node(self, Vector2.ZERO, d["kind"], state, d["icon"], d["badge"], n.x, n.y, t, false, pts)

func _ready() -> void:
	add_theme_constant_override("separation", 6)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

## Rebuild the rows when a pin, its state or its progress changed (cheap to call every second).
func show_pins(t: ParkTree) -> void:
	var now: Array = t.pinned().map(func(id: String) -> Array: return [id, t.state_of(id), t.needs_done(id), t.points_need(id)])
	if now == _drawn:
		return
	var glowing := _drawn.filter(func(r: Array) -> bool: return r[1] == "claimable").map(func(r: Array) -> String: return r[0])
	var old := _drawn
	_drawn = now
	for c in get_children():  # queue_free: a clicked row may still be emitting
		remove_child(c)
		c.queue_free()
	for r: Array in now:
		var row := _row(r[0], r[1], r[2], r[3])
		add_child(row)
		if r[1] == "claimable" and not r[0] in glowing:
			row.pivot_offset = row.get_combined_minimum_size() * 0.5
			Motion.bounce(row)
	var ids := now.map(func(r: Array) -> String: return r[0])
	for i in old.size():
		var r: Array = old[i]
		if not r[0] in ids:  # unpinned (or claimed): its row leaves instead of vanishing
			var row := _row(r[0], r[1], r[2], r[3])
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(row)
			move_child(row, mini(i, get_child_count() - 1))
			_leave(row)

## Slide `row` out to the left while it shrinks and fades, then close its gap.
func _leave(row: Control) -> void:
	row.pivot_offset = Vector2(0.0, row.get_combined_minimum_size().y * 0.5)
	var t := row.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(row, "position:x", -OUT_SLIDE, OUT_TIME)
	t.tween_property(row, "scale", Vector2.ONE * OUT_SCALE, OUT_TIME)
	t.tween_property(row, "modulate:a", 0.0, OUT_TIME)
	t.chain().tween_callback(func() -> void:
		var gap := Control.new()
		gap.custom_minimum_size.y = row.size.y
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(gap)
		move_child(gap, row.get_index())
		row.queue_free()
		var g := gap.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		g.tween_property(gap, "custom_minimum_size:y", 0.0, CLOSE_TIME)
		g.tween_callback(gap.queue_free))

func _row(id: String, state: String, n: Vector2i, pts: Vector2i) -> PanelContainer:
	var p := PanelContainer.new()
	var st := BuildBar.box(Palette.BUTTER if state == "claimable" else Palette.STONE, 20)
	st.set_content_margin_all(6)
	st.content_margin_right = 14
	p.add_theme_stylebox_override("panel", st)
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.tooltip_text = "Claim it" if state == "claimable" else "Open its card"
	p.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			p.accept_event()
			pressed.emit(id))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := Icon.new()
	icon.d = ParkTree.node(id)
	icon.state = state
	icon.n = n
	icon.pts = pts
	icon.custom_minimum_size = Vector2(ICON, ICON)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 3)
	var name := Hud._label(15)
	name.add_theme_font_override("font", Palette.FONT_BOLD)
	name.text = ParkTree.node(id)["name"]
	col.add_child(name)
	var dots := Control.new()
	dots.custom_minimum_size = Vector2(dots_width(n), DOT * 2.0 + 2.0)
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dots.draw.connect(func() -> void: _draw_dots(dots, n, pts))
	col.add_child(dots)
	row.add_child(col)
	p.add_child(row)
	return p

static func dots_width(n: Vector2i) -> float:
	return 40.0 if not TreeNodeView.uses_dots(n.y) else n.y * DOT * 3.0

## One dot per need, filled once met, the ✦ need a star that fills with the points held; 4 or more needs: a "2/6"
## count instead (as on the node).
static func _draw_dots(c: Control, n: Vector2i, pts := Vector2i.ZERO) -> void:
	var y := c.size.y * 0.5
	if not TreeNodeView.uses_dots(n.y):
		c.draw_string(Palette.FONT_BOLD, Vector2(0, y + 5.0), "%d/%d" % [n.x, n.y], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(Palette.INK, 0.7))
		return
	for i in n.y:
		var at := Vector2(DOT + i * DOT * 3.0, y)
		var f := TreeNodeView.dot_fill(i, n.x, n.y, pts)
		if pts.y > 0 and i == n.y - 1:
			TreeNodeView.draw_point_dot(c, at, f, DOT + 2.0, Color(Palette.INK, 0.45))
		elif f > 0.0:
			c.draw_circle(at, DOT, Palette.MOSS, true, -1.0, true)
		else:
			c.draw_circle(at, DOT - 0.75, Color(Palette.INK, 0.45), false, 1.5, true)
