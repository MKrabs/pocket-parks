extends SceneTree
# The park tree (docs/design/game.md → The park tree): gate, tiers, points, nodes, two themes, drop, save.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

var _x := 0
## Put `id` on the map at a fresh cell (straight into the dicts: the tree only reads them), at level `lv`.
func put(m: ParkMap, id: String, lv := 1) -> Vector2i:
	var o := Vector2i(_x, 0)
	_x += 3
	m.buildings[o] = id
	if lv > 1:
		m.levels[o] = lv
	return o

func _init() -> void:
	var m := ParkMap.new()
	var t := ParkTree.new()
	# gate 1 and 2: three ids at level 2, six attraction/shop/decor types (gate and path don't count)
	put(m, "park_gate")
	put(m, "park_path")
	put(m, "park_cart", 2)
	put(m, "park_cart", 2)
	put(m, "park_bench", 2)
	ok(not t.gate(0, m), "gate 1: two ids at Lv 2 aren't three (two carts are one id)")
	put(m, "park_pond", 2)
	ok(t.gate(0, m), "gate 1: three different buildings at Lv 2")
	ok(not t.gate(1, m), "gate 2: three types, gate and path not counted")
	for id in ["park_tree", "park_kiosk", "park_cafe"]:
		put(m, id)
	ok(t.gate(1, m), "gate 2: six types")
	# gates 3-5 are noted as they happen
	t.note_day(69.0)
	ok(not t.gate(2, m), "gate 3: a day at 69 isn't enough")
	t.note_day(72.0)
	t.note_day(40.0)
	ok(t.gate(2, m), "gate 3: one good day is kept")
	t.update(m)
	ok(not t.opened and not t.can_start("zoo"), "gate closed with two left")
	t.got_away = true
	ok(t.gate(3, m), "gate 4: a thief got away")
	t.update(m)
	ok(not t.opened, "still closed without a catch")
	t.caught = true
	ok(t.gate(4, m), "gate 5: a catch")
	t.update(m)
	ok(t.opened, "all five open the gate")

	# first theme, points, a node buy
	ok(not t.can_start("park") and t.can_start("zoo"), "only real themes start")
	ok(t.start("zoo") and t.tiers["zoo"] == 1, "zoo starts at tier 1")
	ok(not t.can_start("festival"), "no second theme before the first is at tier 2")
	ok(t.points(3) == 3, "one point per park level")
	ok(t.buy("zoo", "habitat", 3) and t.buy("zoo", "snacks", 3), "buy tier-1 nodes")
	ok(t.points(3) == 1, "nodes cost points")
	ok(not t.buy("zoo", "habitat", 3), "a node is bought once")
	ok(not t.buy("zoo", "glass", 9), "tier-2 node locked at tier 1")
	ok(not t.buy("zoo", "pond", 2), "no points left at level 2")

	# zoo tier 2: 3 species, a habitat at comfort 80, a zoo building at Lv 2
	var cells: Array[Vector2i] = []
	for i in 6:
		cells.append(Vector2i(50 + i % 3, 50 + i / 3))
	var rocks := [{"id": "rocks", "cells": cells.slice(0, 3)}]
	m.habitats[Vector2i(50, 50)] = {"cells": cells, "fence": "fence", "animal": "klipspringer", "count": 1, "items": rocks}
	m.habitats[Vector2i(60, 50)] = {"cells": cells, "fence": "fence", "animal": "capybara", "count": 2, "items": []}
	t.update(m)
	ok(t.tiers["zoo"] == 1, "two species don't open tier 2")
	ok(ParkTree.met({"kind": "comfort", "n": 80}, m), "klipspringer on 50% rocks is comfortable")
	m.habitats[Vector2i(70, 50)] = {"cells": cells, "fence": "fence", "animal": "red_panda", "count": 1, "items": []}
	ok(ParkTree.met({"kind": "species", "n": 3}, m), "three species")
	m.habitats[Vector2i(70, 50)]["count"] = 0
	ok(not ParkTree.met({"kind": "species", "n": 3}, m), "an empty habitat's species doesn't count")
	m.habitats[Vector2i(70, 50)]["count"] = 1
	t.update(m)
	ok(t.tiers["zoo"] == 1, "no zoo building at Lv 2 yet")
	var snack := put(m, "snack_stand", 2)
	t.update(m)
	ok(t.tiers["zoo"] == 2, "checklist met: tier 2 opens")
	ok(t.tiers["zoo"] == 2, "tier 3 has no nodes yet, stays closed")
	m.buildings.erase(snack)
	t.update(m)
	ok(t.tiers["zoo"] == 2, "an open tier stays open")
	ok(t.buy("zoo", "glass", 5), "tier-2 node at tier 2")
	ok(t.points(5) == 1, "points spent: 1 + 1 + 2 of 5")
	ok(ParkTree.node("zoo", "net")["animals"] == ["puffin", "hornbill", "shoebill"], "zoo tier 2 carries the level-gated animals")

	# second theme, never a third
	ok(t.start("festival"), "second theme once the first is at tier 2")
	ok(not t.can_start("cinema"), "no third theme")
	ok(t.buy("festival", "lights", 6), "buy in the second theme")

	# save round trip (through the JSON the save file uses)
	var back := ParkTree.of(JSON.to_native(JSON.parse_string(SaveGame.to_text(t.state()))))
	ok(back.state() == t.state(), "state round-trips")
	ok(back.opened and back.themes == t.themes and back.owned["zoo"] == ["habitat", "snacks", "glass"], "themes and nodes kept")
	ok(ParkTree.of({}).state() == ParkTree.new().state(), "no tree in the save: a fresh one")
	var odd := ParkTree.of({"themes": ["zoo", "nope"], "owned": {"zoo": ["habitat", "gone"]}})
	ok(odd.themes == ["zoo"] and odd.owned["zoo"] == ["habitat"], "unknown themes and nodes are dropped on load")

	# drop: progress resets, points come back, its buildings freeze
	ok(not t.frozen("habitat"), "an owned theme's buildings aren't frozen")
	t.drop("zoo")
	ok(not "zoo" in t.themes and not t.owned.has("zoo"), "drop resets the zoo's progress")
	ok(t.points(6) == 5, "dropped nodes' points come back")
	ok(t.frozen("habitat") and t.frozen("habitat_net"), "a dropped theme's buildings are frozen")
	ok(not t.frozen("fest_lights") and not t.frozen("park_cart"), "other buildings aren't")
	ok(t.can_start("cinema") == false, "with festival at tier 1, no new second theme")
	ok(ParkTree.of(t.state()).frozen("habitat"), "frozen survives a save")
	t.tiers["festival"] = 2
	ok(t.start("zoo") and not t.frozen("habitat"), "restarting a dropped theme thaws it")
	ok(t.tiers["zoo"] == 1 and t.owned["zoo"].is_empty(), "from scratch")

	# node data: every id is real, every theme building and every animal sits in some node
	var animals := {}
	for th: String in ParkTree.THEMES:
		var covered := {}
		for tier: Dictionary in ParkTree.THEMES[th]:
			for n: String in tier["nodes"]:
				for id: String in tier["nodes"][n]["builds"]:
					covered[id] = true
					ok(not Buildings.get_def(id).is_empty(), th + ": unknown building " + id)
				for a: String in tier["nodes"][n].get("animals", []):
					animals[a] = true
		for id: String in Buildings.themes()[th]:
			ok(covered.has(id), th + ": " + id + " is in no node")
	ok(animals.keys().size() == Animals.ALL.size(), "every animal is in a zoo node")
	done()
