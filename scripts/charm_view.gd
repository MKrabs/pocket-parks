class_name CharmView
extends CanvasLayer
# C toggles the charm view: ZooView tints every path tile by its charm (STONE dull → GRASS → BUTTER lovely) and fades
# the other buildings. This layer is the legend card shown while it's on; hovering a path shows its breakdown (main.gd).

const FADE := 0.4  # alpha of non-path buildings in charm view
const HINT := "Decor, water, variety and open grass near a path raise its charm.\nThe same building repeated, clutter, litter and wrecks lower it."

var zoo: ZooView

## Tint for a charm value: STONE at or below DULL, GRASS halfway, BUTTER at or above LOVELY.
static func tint(c: float) -> Color:
	var t := clampf(inverse_lerp(ParkSim.DULL, ParkSim.LOVELY, c), 0.0, 1.0)
	return Palette.STONE.lerp(Palette.GRASS, t * 2.0) if t < 0.5 else Palette.GRASS.lerp(Palette.BUTTER, t * 2.0 - 1.0)

## Hover text for a path tile: its word and value, then each term that isn't zero ("+0.20 open space").
static func breakdown(terms: Dictionary, charm: float) -> String:
	var lines: Array[String] = ["Path: %s (%+.2f)" % [ParkSim.charm_word(charm), charm]]
	for k: String in terms:
		if absf(terms[k]) > 0.005:
			lines.append("%s %.2f  %s" % ["+" if terms[k] > 0 else "−", absf(terms[k]), k])
	if lines.size() == 1:
		lines.append("nothing nearby")
	return "\n".join(lines)

func _ready() -> void:
	visible = false
	var keys: Array = []
	for c: float in [ParkSim.DULL, (ParkSim.DULL + ParkSim.LOVELY) * 0.5, ParkSim.LOVELY]:
		var word := Hud._label(14)
		word.text = ParkSim.charm_word(c)
		keys += [Hud.dot(tint(c)), word]
	var title := Hud._label(14)
	title.text = "Charm view · C"
	title.add_theme_font_override("font", Palette.FONT_BOLD)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for k: Control in [title] + keys:
		row.add_child(k)
	var hint := Hud._label(12)
	hint.text = HINT + "\nHover a path to see why."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.add_child(row)
	col.add_child(hint)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", BuildBar.box(Palette.CREAM))
	card.add_child(col)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, Hud.MARGIN)
	add_child(card)

func toggle() -> void:
	visible = not visible
	zoo.charm = visible
