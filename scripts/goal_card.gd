class_name GoalCard
extends PanelContainer
# The small goal card under the park name (docs/design/game.md → First start): the current goal, its reward, a Skip
# link, the Open button at goal 4, and at goal 6 the direction picker in the middle of the screen.

signal open_pressed
signal skip_pressed
signal picked(theme: String)

const PICK_SIZE := Vector2(122, 128)

var _count := Hud._label(13)
var _goal := Hud._label(16)
var _reward := Hud._label(14)
var _open: Button
var picker := PanelContainer.new()

func _ready() -> void:
	var st := BuildBar.box(Palette.STONE, 20)
	st.set_content_margin_all(10)
	add_theme_stylebox_override("panel", st)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	_count.modulate.a = 0.7
	var top := HBoxContainer.new()
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_count)
	var skip := Hud._button("Skip", skip_pressed.emit)
	skip.flat = true
	skip.modulate.a = 0.6
	skip.add_theme_font_size_override("font_size", 13)
	skip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for k in ["normal", "hover", "pressed", "hover_pressed"]:
		skip.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	top.add_child(skip)
	col.add_child(top)
	_goal.add_theme_font_override("font", Palette.FONT_BOLD)
	col.add_child(_goal)
	var chip := Hud._chip_of(Palette.BUTTER, [_reward])
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(chip)
	_open = Hud._button("Open the gate", open_pressed.emit)
	for k in ["normal", "hover"]:
		_open.add_theme_stylebox_override(k, BuildBar.box(Palette.shade(Palette.MOSS, 0.04) if k == "hover" else Palette.MOSS))
	col.add_child(_open)
	add_child(col)
	_build_picker()

## Show `g`'s current goal; hidden for good once they're all done.
func show_goal(g: Goals) -> void:
	visible = not g.finished()
	if (g.step == 5) != picker.visible:
		picker.visible = g.step == 5
		picker.reset_size()
		picker.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
		picker.position.y += PICK_SIZE.y * 0.6  # below the caretaker's bubble at the gate
		picker.pivot_offset = picker.size * 0.5
		if picker.visible:
			Motion.pop(picker)
	if g.finished():
		return
	_count.text = "Goal %d of %d" % [g.step + 1, Goals.LIST.size()]
	_goal.text = Goals.LIST[g.step]["text"]
	_reward.text = "Reward  " + g.reward_text(g.step)
	_open.visible = g.step == 3

## Goal 6: the five theme packs, each a name and one of its buildings drawn.
func _build_picker() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var box := BuildBar.box(Palette.CREAM, 20)
	box.set_content_margin_all(22)
	picker.add_theme_stylebox_override("panel", box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	var head := Hud._label(20)
	head.add_theme_font_override("font", Palette.FONT_BOLD)
	head.text = "Choose your direction"
	col.add_child(head)
	var hint := Hud._label(14)
	hint.text = "Your build bar becomes this park's. What you built stays."
	hint.modulate.a = 0.7
	col.add_child(hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	for t: String in Goals.DIRECTIONS:
		row.add_child(_pick_button(t))
	col.add_child(row)
	picker.add_child(col)
	layer.add_child(picker)
	picker.hide()

func _pick_button(theme: String) -> Button:
	var b := Hud._button("", picked.emit.bind(theme))
	b.custom_minimum_size = PICK_SIZE
	var id: String = Goals.DIRECTIONS[theme][1]
	var fp: Vector2i = Buildings.get_def(id)["footprint"]
	var v := BuildingView.new(id)
	var s := 64.0 / (IsoGrid.TILE.x * (fp.x + fp.y) * 0.5) * 1.25
	v.scale = Vector2.ONE * s
	v.position = Vector2(PICK_SIZE.x * 0.5, PICK_SIZE.y * 0.62) - IsoGrid.project(Vector2(fp - Vector2i.ONE) * 0.5) * s
	b.add_child(v)
	var l := Hud._label(14)
	l.text = Goals.DIRECTIONS[theme][0]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_top = -26
	l.offset_bottom = -6
	b.add_child(l)
	return b
