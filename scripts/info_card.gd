class_name InfoCard
extends CanvasLayer
# Select mode UI: the right-side card for the clicked building or person (slides in, updates every
# frame) and the small hover tooltip. Buttons emit `action`; main does the work.

signal action(name: String)  # "upgrade", "repair", "demolish", "accuse", "buy"

const WIDTH := 270.0
const BAR := 6.0  # scrollbar width when the body scrolls
const BOTTOM := Hud.MARGIN * 2 + Hud.VISIT_SIZE  # card bottom sits above the Visit button; toasts above it stop at top()

var sim: ParkSim
var map: ParkMap
var origin := GridView.NONE  # building on the card
var person := -1  # guest id on the card
var staff := -1  # staff index on the card
var plot := GridView.NONE  # land plot for sale on the card (plot coords)
var visitor := ""  # another player's character on the card (its name)
var days := ParkSim.BAN_DAYS  # blacklist days an accusation of the visitor asks for (1–7)
var ban_row := HBoxContainer.new()
var _days := Hud._label(15)
var title := Hud._label(22)
var body := Hud._label(16)
var upgrade := _action("upgrade")
var repair := _action("repair")
var demolish := _action("demolish")
var accuse := _action("accuse")
var buy := _action("buy")
var specs := HFlowContainer.new()  # a builder's specialty toggles; only the choosable or chosen ones show
var warning := Hud._label(13)
var link := Button.new()  # a stalled site: "Requires [node icon] <node>", a click opens the park tree on it
var link_node := ""
# Habitat: an empty one shows a picker of the unlocked animals for its fence (ParkMap.offer); a stocked one its species.
# Then the needs checklist, comfort bar, buy (refused while the fence is a site).
var hab := VBoxContainer.new()
var picks := HBoxContainer.new()  # an empty habitat only: the fence's unlocked animals
var portrait := Control.new()  # a stocked habitat: its species
var pick := ""  # the animal the checklist is for (a stocked habitat: its species)
var needs_text := Hud._label(14)
var comfort_bar := Control.new()
var buy_animal := _action("buy_animal")
var decor := HBoxContainer.new()  # decor item buttons ("item_<id>"): click one, then click inside the habitat
var item := -1  # the habitat's decor item that was clicked (index into its items), or -1
var remove_item := _action("remove_item")
var tip := Hud._label(14)
var ceiling := 0.0  # screen y the card may not grow above (main: below the hud's top-right column); the body scrolls
var _panel := PanelContainer.new()
var _scroll := ScrollContainer.new()
var _col := VBoxContainer.new()
var _pad := MarginContainer.new()  # room on the right for the scrollbar, which overlays the content
var _tip := PanelContainer.new()
var _slide: Tween

func _ready() -> void:
	_panel.add_theme_stylebox_override("panel", BuildBar.box(Palette.CREAM, 22))
	_panel.custom_minimum_size = Vector2(WIDTH, 0)
	var col := _col
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning.add_theme_color_override("font_color", Palette.shade(Palette.CORAL, 0.35))
	warning.text = "If they're innocent you pay $%d" % ParkSim.WRONGFUL_FINE
	specs.add_theme_constant_override("h_separation", 6)
	specs.add_theme_constant_override("v_separation", 6)
	for s: String in Specialties.ALL:
		var b := _action("spec_" + s)
		b.text = Specialties.ALL[s]["name"]
		b.toggle_mode = true
		b.set_meta("spec", s)
		b.add_theme_font_size_override("font_size", 13)
		for k in ["pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(k, BuildBar.box(Specialties.ALL[s]["color"]))
		for k in ["normal", "hover", "pressed", "hover_pressed"]:
			(b.get_theme_stylebox(k) as StyleBoxFlat).set_content_margin_all(5)
		for k in ["pressed", "hover_pressed"]:
			(b.get_theme_stylebox(k) as StyleBoxFlat).content_margin_bottom = 11  # room for the XP bar
		b.draw.connect(func() -> void:  # a picked specialty's XP bar along the button's bottom
			if not b.button_pressed:
				return
			var w := b.size.x - 16.0
			var f := Specialties.progress(map.spec_xp.get(origin, {}).get(s, 0))
			b.draw_colored_polygon(Squircle.points(Vector2(b.size.x * 0.5, b.size.y - 7.0), Vector2(w * 0.5, 2.5), 4.0, 32),
				Palette.shade(Specialties.ALL[s]["color"], 0.3))
			if f > 0.0:
				b.draw_colored_polygon(Squircle.points(Vector2(8.0 + w * f * 0.5, b.size.y - 7.0), Vector2(maxf(w * f * 0.5, 2.5), 2.5), 4.0, 32),
					Palette.CREAM))
		specs.add_child(b)
	ban_row.add_theme_constant_override("separation", 8)
	ban_row.add_child(Hud._button("−", func() -> void: days = maxi(days - 1, 1)))
	_days.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_days.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ban_row.add_child(_days)
	ban_row.add_child(Hud._button("+", func() -> void: days = mini(days + 1, ParkSim.BAN_MAX)))
	picks.add_theme_constant_override("separation", 6)
	for a: String in Animals.ALL:
		var b := Hud._button(Animals.ALL[a]["name"], func() -> void: pick = a)
		b.set_meta("animal", a)
		b.custom_minimum_size = Vector2(76, 62)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 12)
		for k in ["normal", "hover", "pressed", "hover_pressed"]:
			(b.get_theme_stylebox(k) as StyleBoxFlat).set_content_margin_all(4)
			(b.get_theme_stylebox(k) as StyleBoxFlat).content_margin_top = 42  # the portrait sits above the name
		b.draw.connect(func() -> void: Animals.draw(b, a, Vector2(b.size.x * 0.5, 39), 1.0, "walk", 0.0, 1.4))
		picks.add_child(b)
	portrait.custom_minimum_size = Vector2(0, 64)
	portrait.draw.connect(func() -> void: Animals.draw(portrait, pick, Vector2(portrait.size.x * 0.5, 54), 1.0, "walk", 0.0, 2.0))
	comfort_bar.custom_minimum_size = Vector2(0, 12)
	comfort_bar.draw.connect(_draw_comfort)
	needs_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hab.add_theme_constant_override("separation", 6)
	decor.add_theme_constant_override("separation", 3)
	for id: String in Animals.ITEMS:  # a small drawing of the item over its price; the name in the tooltip
		var b := _action("item_" + id)
		b.set_meta("item", id)
		b.tooltip_text = Animals.ITEMS[id]["name"]
		b.custom_minimum_size = Vector2(0, 42)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 11)
		for k in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			(b.get_theme_stylebox(k) as StyleBoxFlat).set_content_margin_all(1)
			(b.get_theme_stylebox(k) as StyleBoxFlat).content_margin_top = 25
		var v := BuildingView.new(id)
		var fp: Vector2i = Animals.ITEMS[id]["footprint"]
		v.scale = Vector2.ONE * 0.45 / maxi(fp.x, fp.y)
		b.add_child(v)
		b.resized.connect(func() -> void:
			v.position = Vector2(b.size.x * 0.5, 22) -IsoGrid.project(Vector2(fp - Vector2i.ONE) * 0.5) * v.scale)
		decor.add_child(b)
	for c in [picks, portrait, needs_text, comfort_bar, buy_animal, decor, remove_item]:
		hab.add_child(c)
	_make_link()
	for c in [title, body, link, hab, specs, upgrade, repair, demolish, ban_row, accuse, buy, warning]:
		col.add_child(c)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var bar := _scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = BAR
	for k in ["scroll", "grabber", "grabber_highlight", "grabber_pressed"]:
		var s := BuildBar.box(Color(Palette.STONE, 0.6) if k == "scroll" else Palette.shade(Palette.STONE, 0.12 if k == "grabber" else 0.22), int(BAR / 2))
		s.set_content_margin_all(0)
		s.set_border_width_all(0)
		bar.add_theme_stylebox_override(k, s)
	_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pad.add_child(col)
	_scroll.add_child(_pad)
	_panel.add_child(_scroll)
	_panel.visible = false
	add_child(_panel)
	_tip.add_theme_stylebox_override("panel", BuildBar.box(Palette.CREAM, 12))
	(_tip.get_theme_stylebox("panel") as StyleBoxFlat).set_content_margin_all(6)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.add_child(tip)
	_tip.visible = false
	add_child(_tip)

## The link reads as text: no box, a pointing hand, the node's name underlined. Emits action("unlock").
func _make_link() -> void:
	link.flat = true
	link.focus_mode = Control.FOCUS_NONE
	link.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	link.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	link.pressed.connect(func() -> void: action.emit("unlock"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ink := Palette.shade(Palette.SKY, 0.5)
	var said := Hud._label(14)
	said.text = "Requires"
	var icon := Control.new()  # the node as the tree draws it, small
	icon.custom_minimum_size = Vector2(24, 24)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.draw.connect(func() -> void:
		if link_node == "":
			return
		var d := ParkTree.node(link_node)
		icon.draw_set_transform(Vector2(12, 12), 0.0, Vector2.ONE * 0.42)
		TreeNodeView.draw_node(icon, Vector2.ZERO, d["kind"], "open", d["icon"], d["badge"], 0, 0, 0.0))
	var title_l := Hud._label(14)
	title_l.add_theme_color_override("font_color", ink)
	title_l.draw.connect(func() -> void:
		title_l.draw_line(Vector2(0, title_l.size.y - 3), Vector2(title_l.size.x, title_l.size.y - 3), Color(ink, 0.6), 1.0, true))
	for c in [said, icon, title_l]:
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(c)
	link.add_child(row)
	link.visible = false

func _action(name: String) -> Button:
	var b := Hud._button("", func() -> void: action.emit(name))
	b.add_theme_stylebox_override("disabled", BuildBar.box(Palette.STONE))
	b.add_theme_color_override("font_disabled_color", Color(Palette.INK, 0.55))
	return b

func is_open() -> bool:
	return _panel.visible

## Screen y of the card's top edge.
func top() -> float:
	return _panel.position.y

func show_building(o: Vector2i) -> void:
	origin = o
	item = -1
	person = -1
	staff = -1
	plot = GridView.NONE
	visitor = ""
	_open()

func show_person(guest_id: int) -> void:
	origin = GridView.NONE
	person = guest_id
	staff = -1
	plot = GridView.NONE
	visitor = ""
	_open()

func show_staff(i: int) -> void:
	origin = GridView.NONE
	person = -1
	staff = i
	plot = GridView.NONE
	visitor = ""
	_open()

func show_plot(p: Vector2i) -> void:
	origin = GridView.NONE
	person = -1
	staff = -1
	plot = p
	visitor = ""
	_open()

## Another player's character: accuse it, with the blacklist days to ask for if it did something.
func show_visitor(name: String) -> void:
	origin = GridView.NONE
	person = -1
	staff = -1
	plot = GridView.NONE
	visitor = name
	days = sim.ban_days
	_open()

func close() -> void:
	origin = GridView.NONE
	person = -1
	staff = -1
	plot = GridView.NONE
	visitor = ""
	_panel.visible = false

func _open() -> void:
	_process(0.0)
	var to := _panel.get_viewport_rect().size.x - WIDTH - 16
	if not _panel.visible:
		_panel.visible = true
		_panel.position.x = to + WIDTH + 32
		if _slide:
			_slide.kill()
		_slide = Motion.slide(_panel, to)

## Tooltip near the mouse; "" hides it.
func hover(text: String, at: Vector2) -> void:
	_tip.visible = text != ""
	tip.text = text
	_tip.reset_size()
	_tip.position = at + Vector2(16, -_tip.size.y - 6)

## "Snack Stand · Lv 2" (no level for paths, gates and other buildings that never upgrade).
static func building_name(m: ParkMap, o: Vector2i) -> String:
	var id: String = m.buildings[o]
	var n: String = Buildings.get_def(id)["name"]
	return "%s · Lv %d" % [n, m.level(o)] if Buildings.upgradable(id) else n

static func guest_title(g: Dictionary) -> String:
	return "Wanted guest" if g["wanted"] else "Guest"  # hidden actors look like everyone else

func _process(_delta: float) -> void:
	if origin == GridView.NONE:
		link.visible = false  # only a stalled building site shows it (_building); hiding it each frame drops clicks
	hab.visible = origin != GridView.NONE and map.habitats.has(origin)
	if origin != GridView.NONE:
		if not map.buildings.has(origin):
			close()
			return
		_building()
	elif person >= 0:
		var g := _guest()
		if g.is_empty():
			close()
			return
		title.text = guest_title(g)
		body.text = "Mood: %d / 100\nSpent: $%d" % [roundi(g["mood"]), g["spent"]]
		accuse.text = "Accuse"
		for b in [upgrade, repair, demolish, buy]:
			b.visible = false
		accuse.visible = true
		warning.visible = true
		specs.visible = false
	elif staff >= 0 and staff < sim.staff.size():
		var s: Dictionary = sim.staff[staff]
		title.text = "%s · Lv %d" % [(s["kind"] as String).capitalize(), s["level"]]
		var cost := sim.staff_upgrade_cost(staff)
		var lines := [staff_effect(s), "Wage $%d a day" % ParkSim.stat(s, "wage")]
		if cost >= 0:
			lines.append("Next, Lv %d: %s · $%d a day" % [s["level"] + 1, staff_effect(s, 1), ParkSim.stat({"kind": s["kind"], "level": s["level"] + 1}, "wage")])
		body.text = "\n".join(lines)
		upgrade.visible = true
		upgrade.disabled = cost < 0 or sim.money < cost
		if cost < 0:
			upgrade.text = "Upgrade · max level"
		elif sim.money < cost:
			upgrade.text = "Upgrade $%d · need $%d more" % [cost, cost - sim.money]
		else:
			upgrade.text = "Upgrade to Lv %d · $%d" % [s["level"] + 1, cost]
		for b in [repair, demolish, accuse, buy, warning, specs]:
			b.visible = false
	elif plot != GridView.NONE:
		if not map.buyable(plot):
			close()
			return
		_plot()
	elif visitor != "":
		if sim.avatar(visitor).is_empty():
			close()
			return
		title.text = visitor
		body.text = "Visiting your park in person"
		_days.text = "Ban for %d day%s" % [days, "" if days == 1 else "s"]
		accuse.text = "Accuse"
		for b in [upgrade, repair, demolish, buy, specs]:
			b.visible = false
		accuse.visible = true
		warning.visible = true
	ban_row.visible = visitor != ""
	var room := _panel.get_viewport_rect().size.y - BOTTOM - ceiling - _panel.get_theme_stylebox("panel").get_minimum_size().y
	var need := _col.get_combined_minimum_size()
	var gap := BAR + 4.0 if need.y > room else 0.0
	_pad.add_theme_constant_override("margin_right", int(gap))
	_scroll.custom_minimum_size = Vector2(need.x + gap, minf(need.y, room))
	_panel.reset_size()
	if not (_slide and _slide.is_running()):  # a scrolling card is a bar wider: keep its right edge
		_panel.position.x = _panel.get_viewport_rect().size.x - _panel.size.x - 16
	_panel.position.y = _panel.get_viewport_rect().size.y - _panel.size.y - BOTTOM

## What staff member `s` does at its level (+ `ahead` levels), in words.
static func staff_effect(s: Dictionary, ahead := 0) -> String:
	var n := {"kind": s["kind"], "level": s["level"] + ahead}
	if s["kind"] == "janitor":
		return "Looks for litter %d tiles around, cleans a spot in %.1f s" % [ParkSim.stat(n, "reach"), ParkSim.stat(n, "clean") / float(ParkSim.TPS)]
	var out := "Sees crimes %d tiles away, catches within %.1f tiles" % [ParkSim.stat(n, "sight"), ParkSim.stat(n, "catch")]
	return out + ", spots hidden troublemakers" if ParkSim.stat(n, "spot") > 0.0 else out

func _guest() -> Dictionary:
	for g in sim.guests:
		if g["id"] == person:
			return g
	return {}

func _building() -> void:
	var id: String = map.buildings[origin]
	var d := Buildings.leveled(id, map.level(origin))
	title.text = building_name(map, origin)
	var lines: Array[String] = []
	match d["role"]:
		"shop": lines.append("Shop · sells at $%d" % d["price"])
		"attraction" when hab.visible: lines.append(_habitat())
		"attraction": lines.append("Attraction · appeal %d, holds %d" % [d["appeal"], d["capacity"]])
		"decor": lines.append("Decor · cheers up guests nearby")
		"entrance": lines.append("Entrance · $%d a guest" % ParkSim.ENTRY_FEE)
		"staff": lines.append(_builder_line())
		_: lines.append("Path")
	var j := sim.job_at(origin)
	var req := "" if j.is_empty() else requires(sim, j)
	link.visible = req != ""
	if req != "" and req != link_node:
		link_node = req
		(link.get_child(0).get_child(2) as Label).text = ParkTree.node(req)["name"]
		link.custom_minimum_size = link.get_child(0).get_combined_minimum_size()
	if not j.is_empty():
		lines.append(site_line(sim, j))
	elif d["role"] in ["shop", "attraction", "entrance"]:
		var t: Dictionary = sim.today.get(origin, {"guests": 0, "income": 0})
		lines.append("Today: %d guests · $%d" % [t["guests"], t["income"]])
	if d["role"] != "path":
		var c := sim.path_charm(origin)
		if not is_nan(c):
			lines.append("Paths here: " + ParkSim.charm_word(c))
			if ParkSim.charm_word(c) == "dull":
				lines.append("Add decor or variety nearby")
	if j.is_empty():
		lines.append(_status())
	body.text = "\n".join(lines)
	var builder: bool = d["role"] == "staff" and not sim.builder_of(origin).is_empty()
	specs.visible = builder
	if builder:
		for b: Button in specs.get_children():
			b.visible = b.get_meta("spec") in map.spec_choices(origin)
			var s: String = b.get_meta("spec")
			b.set_pressed_no_signal(s in map.specs(origin))
			b.text = spec_line(map, origin, s) if b.button_pressed else Specialties.ALL[s]["name"]  # one row per specialty
			b.queue_redraw()

	var cost := map.upgrade_cost(origin)
	upgrade.visible = Buildings.upgradable(id) and j.is_empty() and not map.frozen(id)
	upgrade.disabled = not map.can_upgrade(origin)
	if cost < 0:
		upgrade.text = "Upgrade · max level"
	elif map.upgrade_needs(origin) > 0:
		upgrade.text = "Lv %d unlocks in the park tree" % (map.level(origin) + 1)
	elif map.money < cost:
		upgrade.text = "Upgrade $%d · need $%d more" % [cost, cost - map.money]
	else:
		upgrade.text = "Upgrade to Lv %d · $%d" % [map.level(origin) + 1, cost]
	repair.visible = sim.closed.has(origin)
	repair.disabled = sim.money < sim.repair_cost(origin)
	repair.text = "Repair now · $%d" % sim.repair_cost(origin)
	demolish.visible = true
	demolish.text = "Demolish · +$%d back" % sim.demolish_refund(origin)
	accuse.visible = false
	buy.visible = false
	warning.visible = false

## Fill the habitat section for the habitat on the card; returns its body line.
func _habitat() -> String:
	var h: Dictionary = map.habitats[origin]
	var offer := map.offer(h["fence"])
	var has: String = h["animal"] if h.get("count", 0) > 0 else ""
	if has != "":
		pick = has  # stocked: its species, no picker (one species per habitat)
	elif not pick in offer:
		pick = offer[0] if not offer.is_empty() else ""
	picks.visible = has == ""
	portrait.visible = has != ""
	portrait.queue_redraw()
	for b: Button in picks.get_children():
		b.visible = b.get_meta("animal") in offer
		b.set_pressed_no_signal(b.get_meta("animal") == pick)
	var site := not sim.job_at(origin).is_empty()
	for b: Button in decor.get_children():
		var d: Dictionary = Animals.ITEMS[b.get_meta("item")]
		b.text = "$%d" % d["cost"]
		b.disabled = site or map.money < d["cost"]
		b.tooltip_text = ParkSim.FENCE_WAIT if site else d["name"]
	var its: Array = h.get("items", [])
	remove_item.visible = item >= 0 and item < its.size()
	decor.visible = not remove_item.visible  # a clicked item: its Remove button takes the row's place
	if remove_item.visible:
		var d: Dictionary = Animals.ITEMS[its[item]["id"]]
		remove_item.text = "Remove %s · +$%d back" % [d["name"], d["cost"] / 2]
	var n: int = h["cells"].size()
	var appeal := roundi(n * Animals.appeal_factor(h))
	var line := "%d cells · appeal %d" % [n, appeal]
	if site:
		line += "\nAnimals and decor go in once the fence is built"
	elif has == "":
		line += "\nNo animals yet: pick one below" if not offer.is_empty() else "\nNo animals for this fence yet"
	else:
		var c := Animals.comfort(has, h)
		line += "\n%d / %d %s%s · %s" % [h["count"], Animals.MAX, Animals.ALL[has]["name"], "" if h["count"] == 1 else "s",
			"happy and out" if c >= Animals.HAPPY else "unhappy, hiding and pacing"]
	needs_text.visible = pick != ""
	comfort_bar.visible = pick != ""
	buy_animal.visible = pick != ""
	if pick == "":
		return line
	needs_text.text = "\n".join(Animals.needs(pick, h).map(func(e: Dictionary) -> String:
		return ("✓  " if e["ok"] else "✗  ") + e["text"])) + "\nComfort %d / 100%s" % [Animals.comfort(pick, h),
		"" if pick == has else " (if it lived here)"]
	comfort_bar.queue_redraw()
	var why := sim.animal_block(origin, pick)
	buy_animal.disabled = why != ""
	var what := "Buy one more" if has != "" else "Buy a %s" % Animals.ALL[pick]["name"]
	buy_animal.text = "%s · $%d" % [what, Animals.ALL[pick]["price"]] if why == "" else why
	return line

func _draw_comfort() -> void:
	if pick == "" or not map.habitats.has(origin):
		return
	var c := Animals.comfort(pick, map.habitats[origin])
	var s := comfort_bar.size
	var r := s.y * 0.5
	comfort_bar.draw_colored_polygon(Squircle.points(s * 0.5, s * 0.5, 4.0, 48), Palette.STONE)
	if c > 0:
		var w := maxf(s.x * c / 100.0, 2.0 * r)
		comfort_bar.draw_colored_polygon(Squircle.points(Vector2(w * 0.5, r), Vector2(w * 0.5, r), 4.0, 48),
			Palette.MOSS if c >= Animals.HAPPY else Palette.CORAL)

func _plot() -> void:
	var price := map.plot_price()
	title.text = "Land for sale"
	body.text = "%d × %d plot · $%d\nYou own %d of %d extra plots" % [ParkMap.PLOT, ParkMap.PLOT, price,
		map.bought, map.cap("plots")]
	for b in [upgrade, repair, demolish, accuse, warning, specs]:
		b.visible = false
	buy.visible = true
	buy.disabled = not map.can_buy(plot)
	var needs := map.plot_needs()
	if needs < 0:
		buy.text = "No more land for sale"
	elif needs > 0:
		buy.text = "More land in the park tree"
	elif map.money < price:
		buy.text = "Buy $%d · need $%d more" % [price, price - map.money]
	else:
		buy.text = "Buy · $%d" % price

## "Building · 40% · Bo is working on it" / "Upgrading to Lv 2 · 0% · Waiting for a builder".
static func site_line(s: ParkSim, j: Dictionary) -> String:
	var what := "Building" if j["level"] == 1 else "Upgrading to Lv %d" % j["level"]
	var pct := roundi(100.0 * (1.0 - float(j["left"]) / j["total"]))
	var need := Specialties.required(j["id"])
	var who := "Waiting for a %s specialist" % Specialties.ALL[need]["name"] if need != "" else "Waiting for a builder"
	if need != "" and s.stalled(j) and s._map.cap("specialties") > 0:  # nobody can yet: say where one comes from
		who += "\nNone yet: pick %s at a builder shed" % Specialties.ALL[need]["name"]  # no slot yet: the card's "Requires" link
	for b in s.builders:
		if b["name"] == j["builder"]:
			who = "%s is %s" % [b["name"], "working on it" if b["state"] == "work" else "on the way"]
	return "%s · %d%%\n%s" % [what, pct, who]

## The park tree node a stalled site waits on ("" = none): no specialty slot yet → the node that opens one.
static func requires(s: ParkSim, j: Dictionary) -> String:
	if Specialties.required(j["id"]) == "" or not s.stalled(j) or s._map.cap("specialties") > 0 or not s._map.tree:
		return ""
	return s._map.tree.unlocker("specialties", 1)

func _builder_line() -> String:
	var b := sim.builder_of(origin)
	if b.is_empty():
		return "Builder shed · houses one builder"
	var j := sim.job_of(b)
	var doing := "resting at home" if j.is_empty() else "building the %s" % Buildings.get_def(j["id"])["name"]
	var n := map.specs(origin).size()  # their levels are on the specialty buttons below
	var free := map.cap("specialties") - n
	var hint := ""
	if n == 0:
		hint = "\nSpecialty: pick one below" if free > 0 else "\nSpecialties open in the park tree"
	elif free > 0:
		hint = "\nPick a second specialty below"
	return "Builder shed · home of %s\n%s is %s%s" % [b["name"], b["name"], doing, hint]

## "Water Lv 2": the specialty and its level for the builder at `shed` (the XP bar under the button shows progress).
static func spec_line(m: ParkMap, shed: Vector2i, s: String) -> String:
	return "%s Lv %d" % [Specialties.ALL[s]["name"], Specialties.level(m.spec_xp.get(shed, {}).get(s, 0))]

## The building's state in words: wrecked (with the reopen countdown), littered, robbed, spied, or open.
func _status() -> String:
	var out: Array[String] = []
	if sim.closed.has(origin):
		var left := ceili(float(sim.closed[origin] - sim.tick) / ParkSim.TPS)
		out.append("Wrecked. Needs a repair" if sim.closed[origin] >= ParkSim.UNTIL_REPAIRED else "Wrecked. Reopens in %d s" % left)
	var st := sim.building_status(origin)
	if "littered" in st:
		out.append("Littered. A janitor will clean it")
	if "robbed" in st:
		out.append("Robbed not long ago")
	for e: Dictionary in sim.events:
		if e["kind"] == "spied" and e["origin"] == origin and sim.tick - e["tick"] < ParkSim.ROBBED_TICKS:
			out.append("Someone studied it")
			break
	return "\n".join(out) if not out.is_empty() else "Open, all fine"
