extends SceneTree
# The park tree screen on a mid-game park: chapters A fresh start (done), Your park and Zoo; Zoo is shown, a few nodes
# claimed, one claimable, the rest open, locked or hidden. Click a node for its card; Claim plays the motion; the ribbons
# switch chapters (the onion).
# ./gd demo res://tests/show_tree.gd
# Stills: ./gd shot shots/TREE2.png 2 res://tests/show_tree.gd   CARD=<node id> opens its card, CH=<chapter> shows it,
# SWITCH=1 switches chapters every 10 s, CARDS=1 opens and closes a card (the ribbons roll in and out, a second pin
# click does nothing),
# CLAIM=<node id> claims it at once (CH=park CLAIM=park_lv3 at 1 s: the fuse burning to the 3rd shed's lock).

const MAIN := preload("res://main.gd")  # for SHOW_HOLD

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var m := ParkMap.new()
	m.money = 3000
	var sim := ParkSim.new(m, 1)
	var t := sim.tree
	t.opened.assign(["start", "park", "zoo"])
	t.claimed.assign(ParkTree.DATA["start"].keys() + ["park_lv2", "park_shed2", "park_spec", "park_plot1", "park_types",
		"park_mood", "park_guard", "park_catch", "park_visit", "park_theme", "zoo_gate", "zoo_habitat", "zoo_species"])
	t.claimed.assign(t.claimed.filter(func(id: String) -> bool: return not ParkTree.node(id).is_empty()))
	t.points = 3
	t.quests["zoo_comfort/0"] = true
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child.call_deferred(screen)
	(func() -> void:
		screen.open(OS.get_environment("CH"))
		screen.scroll.step(5.0)
		var id := OS.get_environment("CARD")
		if id != "":
			screen.open_card(id)
		if OS.get_environment("CLAIM") != "":
			screen.claim(OS.get_environment("CLAIM"))
		if OS.get_environment("SWITCH") != "":
			_cycle(screen)
		if OS.get_environment("CARDS") != "":
			_cards(screen)).call_deferred()

## CARDS=1: a card opens (the ribbons roll in under it), its pin is clicked again a hold later (no second pop), it
## closes a hold after that (the ribbons roll back out); one step every SHOW_HOLD (10) s.
func _cards(screen: TreeScreen) -> void:
	while true:
		await create_timer(MAIN.SHOW_HOLD).timeout
		screen.open_pin("park_lv2")
		await create_timer(MAIN.SHOW_HOLD).timeout
		screen.open_pin("park_lv2")
		await create_timer(MAIN.SHOW_HOLD).timeout
		screen.back()

## SWITCH=1: Zoo (4 rings) → Your park (7) → A fresh start (6) → Zoo ..., one switch every SHOW_HOLD (10) s.
func _cycle(screen: TreeScreen) -> void:
	var order := ["park", "start", "zoo"]
	var i := 0
	while true:
		await create_timer(MAIN.SHOW_HOLD).timeout
		screen.show_chapter(order[i % 3])
		i += 1
