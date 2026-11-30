class_name GoalCard
extends PanelContainer
# The small goal card under the park name (docs/design/game.md → First start): the current goal, its reward, a Skip
# link and the Open button at goal 4.

signal open_pressed
signal skip_pressed

var _count := Hud._label(13)
var _goal := Hud._label(16)
var _reward := Hud._label(14)
var _open: Button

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

## Show `g`'s current goal; hidden for good once they're all done.
func show_goal(g: Goals) -> void:
	visible = not g.finished()
	if g.finished():
		return
	_count.text = "Goal %d of %d" % [g.step + 1, Goals.LIST.size()]
	_goal.text = Goals.LIST[g.step]["text"]
	_reward.text = "Reward  " + g.reward_text(g.step)
	_open.visible = g.step == 3
