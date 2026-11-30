extends SceneTree
# The build bar from the park tree (docs/design/game.md → The park tree): the neutral pack plus the owned nodes of up
# to two themes; a dropped theme's buildings freeze (no new ones, no Upgrade); an old save's theme becomes its first.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _initialize() -> void:
	# Migration: a save from before the tree, in the zoo.
	var map := ParkMap.new()
	map.money = 100000
	var sim := ParkSim.new(map, 1)
	ok(map.place("snack_stand", Vector2i(4, 4)), "a zoo snack stand from the old save")
	var d := SaveGame.from_text(SaveGame.to_text(SaveGame.pack(map, sim, 1, [])))
	d["theme"] = "zoo"
	d.erase("tree")
	var t := SaveGame.restore(d, ParkMap.new()).tree
	ok(t.themes() == ["zoo"], "the old theme is the first theme")
	ok(t.claimed == ["zoo_gate", "zoo_habitat", "zoo_garden", "zoo_snacks"], "its tier 1 (the 1-✦ buy nodes) is owned: %s" % [t.claimed])
	ok(t.points == 0 and t.state_of("zoo_wall") != "claimed" and t.state_of("zoo_glass") == "open", "nothing past tier 1, no free ✦")
	d["theme"] = "park"
	ok(SaveGame.restore(d, ParkMap.new()).tree.themes().is_empty(), "a neutral save gets no theme")
	d["theme"] = "zoo"
	t.drop_theme("zoo")
	d["tree"] = t.state()
	ok(SaveGame.restore(d, ParkMap.new()).tree.themes().is_empty(), "a tree that dropped its theme doesn't get it back")

	# The bar: neutral + the owned nodes of two themes.
	t = ParkTree.of({})
	t.adopt("zoo")
	t.opened.append("festival")
	t.points = 1
	ok(t.claim("festival_arch"), "the festival gate bought")
	var ids := t.bar_ids()
	ok(ids.slice(0, Buildings.themes()["park"].size()) == Buildings.themes()["park"].keys(), "the neutral pack first")
	for id: String in ["zoo_gate", "habitat", "snack_stand", "fountain", "fest_arch", "fest_boardwalk", "fest_shed"]:
		ok(id in ids, "the bar has " + id)
	for id: String in ["habitat_wall", "hotdog_stand", "fest_band", "cin_booth"]:
		ok(not id in ids, "not yet owned: " + id)
	map.tree = t
	sim.tree = t
	Buildings.use("park")
	var bar := BuildBar.new()
	bar.map = map
	ok(bar.items() == ids, "the BuildBar offers them in the neutral pack")
	Buildings.use("zoo")
	ok(bar.items() == Buildings.ids(), "T (debug) to a theme: its whole pack")
	Buildings.use("park")

	# Frozen: drop the zoo. Its buildings stay and work, but none new and no Upgrade.
	t.opened.append("park")
	t.points = 1
	ok(t.claim("park_lv2") and map.can_upgrade(Vector2i(4, 4)), "before the drop the stand can go to level 2")
	t.drop_theme("zoo")
	ok(map.frozen("snack_stand") and map.frozen("habitat") and not map.frozen("park_cart") and not map.frozen("fest_arch"), "the zoo's are frozen")
	ok(not "snack_stand" in t.bar_ids() and "fest_arch" in t.bar_ids(), "the zoo leaves the bar, the festival stays")
	ok(map.buildings.get(Vector2i(4, 4)) == "snack_stand", "the snack stand stays")
	ok(map.upgrade_cost(Vector2i(4, 4)) > 0 and not map.can_upgrade(Vector2i(4, 4)), "no upgrade for it")
	ok(not map.can_place("snack_stand", Vector2i(8, 8)), "and no new ones")
	t.opened.append("zoo")  # picked again: fresh, and the stand thaws once its node is bought again
	t.dropped.erase("zoo")
	ok(not map.frozen("snack_stand"), "re-picked: not frozen")
	bar.free()
	done()
