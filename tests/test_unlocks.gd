extends SceneTree
# Park-tree gates (ParkMap.opens_at, animal_locked): the fences and animals the old levels gated open with a theme
# node, size variants with Your park's Bigger stands; no tree = no limits (bot parks).
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	Buildings.active = "zoo"
	var map := ParkMap.new()
	map.money = 1 << 20
	ok(map.opens_at("habitat_wall") == 0 and map.opens_at("burger_diner") == 0 and not map.animal_locked("takin"),
		"no tree: nothing gated")
	map.tree = ParkTree.new()
	var gates := {"habitat_glass": "zoo_glass", "habitat_wall": "zoo_wall", "habitat_net": "zoo_net",
		"hotdog_stand": "park_var1", "burger_diner": "park_var2"}
	for id: String in gates:
		ok(map.opens_at(id) == 1 and not map.can_place(id, Vector2i(5, 5)), "%s closed" % id)
		map.tree.claimed.append(gates[id])
		ok(map.opens_at(id) == 0, "%s opens with %s" % [id, gates[id]])
		map.tree.claimed.clear()
	for id: String in ["habitat", "snack_stand", "pond"]:
		ok(map.opens_at(id) == 0, "%s open from the start" % id)
	ok(not map.can_paint("habitat_glass", Rect2i(5, 5, 2, 2)), "glass waits for its node")
	map.tree.claimed.append("zoo_glass")
	ok(map.can_paint("habitat_glass", Rect2i(5, 5, 2, 2)), "glass paints once claimed")

	# animals: the starters are open; the rest come with a zoo node
	var o := map.paint("habitat_glass", Rect2i(10, 10, 3, 3))
	ok(map.animal_block(o, "otter") == "", "otter open from the start")
	ok(map.animal_block(o, "capybara") == "Unlocks in the park tree" and not "capybara" in map.offer("glass"), "capybara locked")
	map.tree.claimed.append("zoo_habitat")
	ok(map.animal_block(o, "capybara") == "" and "capybara" in map.offer("glass"), "capybara comes with the wood-fence habitat")
	for a: String in Animals.ALL:
		var t := ParkTree.new()
		t.claimed.assign(ParkTree.nodes().keys())
		map.tree = t
		ok(not map.animal_locked(a), "%s opens somewhere in the tree" % a)
	done()
