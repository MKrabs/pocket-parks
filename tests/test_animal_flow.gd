extends SceneTree
# GATE6 animal flow: the picker offers only unlocked animals, a stocked habitat shows its species (no picker),
# and nothing goes into a habitat while its fence is still a site.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)

func _init() -> void:
	var m := ParkMap.new()
	m.tree = ParkTree.new()
	ok(not "platypus" in m.offer("glass") and not "capybara" in m.offer("glass"), "a new tree: locked water animals not offered: %s" % [m.offer("glass")])
	for a: String in m.offer("glass"):
		ok(not m.animal_locked(a), a + " is unlocked")
	m.tree.claimed.append_array(["zoo_habitat", "zoo_glass"])
	ok(m.offer("glass") == Animals.picker("glass"), "with the zoo's nodes: the whole fence offer")

	# A site: buying and decorating are refused until a builder has fenced it.
	m.money = 1 << 20
	m.place("zoo_gate", Vector2i(0, 7))
	for x in range(1, 16):
		m.place("path", Vector2i(x, 7))
	m.place("builder_shed", Vector2i(1, 8))
	var sim := ParkSim.new(m, 3)
	ok(sim.paint("habitat", Rect2i(5, 3, 3, 3)), "painted")
	var o := Vector2i(5, 3)
	ok(sim.animal_block(o, "red_panda") == ParkSim.FENCE_WAIT, "site: no animals")
	ok(not sim.buy_animal(o, "red_panda") and m.habitats[o]["count"] == 0, "site: buying refused")
	ok(not sim.place_item(o, "tree", Vector2i(5, 3)) and m.habitats[o]["items"].is_empty(), "site: decor refused")
	for i in 3000:
		if sim.jobs.is_empty():
			break
		sim.step()
	ok(sim.jobs.is_empty(), "fenced")
	var before := sim.money
	ok(sim.buy_animal(o, "red_panda") and m.habitats[o]["count"] == 1, "fenced: buying works")
	ok(sim.money == before - Animals.ALL["red_panda"]["price"], "paid from the sim's money")
	ok(sim.place_item(o, "tree", Vector2i(5, 3)), "fenced: decor works")

	# The card: a stocked habitat shows its species, not a picker; an empty one shows the picker.
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child.call_deferred(main)
	await process_frame
	var h := Vector2i(6, 8)
	main.card.show_building(h)
	await process_frame
	ok(main.zoo.map.habitats[h]["count"] > 0, "seed habitat is stocked")
	ok(not main.card.picks.visible and main.card.portrait.visible, "stocked: portrait, no picker")
	ok(main.card.pick == main.zoo.map.habitats[h]["animal"], "stocked: the card is about its species")
	ok(main.card.buy_animal.text.begins_with("Buy one more"), "stocked: buy one more: %s" % main.card.buy_animal.text)
	main.zoo.map.habitats[h]["count"] = 0
	await process_frame
	ok(main.card.picks.visible and not main.card.portrait.visible, "empty: the picker")
	main.free()
	quit(1 if failed else 0)
