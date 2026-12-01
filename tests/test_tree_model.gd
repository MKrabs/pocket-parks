extends SceneTree
# The park tree v2 (docs/design/game.md → The park tree): states, any/all parents, cross-chapter needs, claim, ✦,
# rewards once, drop refunds, no soft-lock, the budget, save round trip, node data.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

var _x := 0
## Put `id` on the map at a fresh cell (straight into the dicts: the tree only reads them), at level `lv`.
func put(m: ParkMap, id: String, lv := 1) -> void:
	m.buildings[Vector2i(_x, 0)] = id
	if lv > 1:
		m.levels[Vector2i(_x, 0)] = lv
	_x += 3

## Mark every quest of `id` met (map quests are latched by update(); facts are set in max_facts).
func meet(t: ParkTree, id: String) -> void:
	for i in ParkTree.node(id)["quests"].size():
		t.quests[id + "/" + str(i)] = true

func max_facts(t: ParkTree) -> void:
	for k: String in ParkTree.FACTS:
		t.note(k, 1e9)
	t.caught = true
	t.got_away = true

func gives_points(id: String) -> bool:
	return ParkTree.node(id)["gets"].any(func(g: Dictionary) -> bool: return g["type"] == "points")

## Unpaid ✦-earning nodes in the open chapters.
func earners(t: ParkTree) -> Array:
	return ParkTree.nodes().keys().filter(func(id: String) -> bool:
		return ParkTree.node(id)["chapter"] in t.opened and not id in t.claimed and not t.paid.has(id) and gives_points(id))

## Some unpaid ✦ earner is reachable through nodes that cost no ✦ (quests and money count as doable by playing).
func free_earner(t: ParkTree) -> bool:
	var reach := {}
	for id in t.claimed:
		reach[id] = true
	var chs := t.opened.duplicate()
	var grew := true
	while grew:
		grew = false
		for id: String in ParkTree.nodes():
			var d := ParkTree.node(id)
			if reach.has(id) or not d["chapter"] in chs or d["points"] > 0:
				continue
			var ps: Array = d["parents"]
			var have := ps.filter(func(p: String) -> bool: return reach.has(p)).size()
			var up: bool = ps.is_empty() or have == ps.size() or (have > 0 and not d["all"])
			if up and d["after"].all(func(a: String) -> bool: return reach.has(a)):
				reach[id] = true
				grew = true
				for g: Dictionary in d["gets"]:
					if g["type"] == "chapter" and not g["id"] in chs:
						chs.append(g["id"])
				if not id in t.claimed and not t.paid.has(id) and gives_points(id):
					return true
	return false

## The cheapest set of nodes that ends with `id` claimed (any = the cheapest parent, all = every parent); in-chapter only.
func cheapest(id: String) -> Dictionary:
	var d := ParkTree.node(id)
	var s := {id: true}
	if d["parents"].is_empty():
		return s
	if d["all"]:
		for p: String in d["parents"]:
			s.merge(cheapest(p))
		return s
	var best := {}
	for p: String in d["parents"]:
		var c := cheapest(p)
		if best.is_empty() or cost(c) < cost(best):
			best = c
	s.merge(best)
	return s

func cost(s: Dictionary) -> int:
	var n := 0
	for id: String in s:
		n += ParkTree.node(id)["points"]
	return n

func far(ch: String) -> int:
	var best := 0
	for id: String in ParkTree.nodes():
		if ParkTree.node(id)["chapter"] == ch:
			best = maxi(best, cost(cheapest(id)))
	return best

func _init() -> void:
	# A fresh park: chapter 1, its first node open, the next locked, the rest hidden.
	var t := ParkTree.new()
	ok(t.chapters() == ["start"] and t.points == 0, "a fresh tree: chapter 1, no ✦")
	ok(t.state_of("start_gate") == "open", "the first node is open")
	ok(t.state_of("start_path") == "locked", "the next one is locked")
	ok(t.state_of("start_snack") == "hidden", "two steps on: hidden")
	ok(t.state_of("park_lv2") == "hidden" and t.state_of("nope") == "hidden", "an unopened chapter is hidden")
	ok(t.needs_done("start_gate") == Vector2i(0, 1), "one quest, not done")
	ok(not t.claim("start_gate"), "an open node can't be claimed")
	meet(t, "start_gate")
	ok(t.state_of("start_gate") == "claimable", "quests met: claimable")
	var m := ParkMap.new()
	var sim := ParkSim.new(m, 1)
	var cash0 := sim.money
	ok(t.claim("start_gate", sim) and t.state_of("start_gate") == "claimed", "claimed")
	ok(sim.money == cash0 + 100, "its money reaches the sim")
	ok(not t.claim("start_gate", sim), "claimed once")
	ok(t.state_of("start_path") == "open" and t.state_of("start_snack") == "locked", "the way lights on")
	for id in ["start_path", "start_snack", "start_open", "start_tree"]:
		meet(t, id)
		ok(t.claim(id, sim), "chapter 1: " + id)
	ok(t.points == 1 and not t.finished("start"), "opening the gate gave 1 ✦")
	ok(t.state_of("start_book") == "open", "the park book waits for the tree to open")
	t.note("book", 1)
	ok(t.claim("start_book", sim) and t.points == 2, "the park book gives 1 ✦")
	ok(t.chapters() == ["start", "park"] and t.finished("start") and t.cap("visit") == 1, "chapter 2 and Visit")
	ok(t.state_of("park_lv2") == "claimable" and t.state_of("park_types") == "open", "Your park's roots are open")

	# Chapter 1's quests are the old onboarding goals, read off the sim.
	var gm := ParkMap.new()
	gm.money = 1 << 30
	gm.place("zoo_gate", Vector2i(0, 7))
	for x in range(1, 6):
		gm.place("path", Vector2i(x, 7))
	gm.place("snack_stand", Vector2i(3, 8))
	var gt := ParkTree.new()
	gt.update(gm)
	ok(gt.state_of("start_gate") == "open", "without the sim, goals aren't read")
	var gsim := ParkSim.new(gm, 1)
	gsim.open = false
	gt.update(gm, gsim)
	ok(gt.state_of("start_gate") == "claimable", "a working gate: the first goal is met")
	ok(not gt.quests.has("start_path/0") and not gt.quests.has("start_snack/0"), "locked goals don't count what's there")
	ok(not gt.quests.has("start_open/0"), "the gate isn't open yet")

	# Map quests latch through update(); a quest met once stays met.
	for id in ["park_pond", "park_cart", "park_bench", "park_tree", "park_kiosk"]:
		put(m, id)
	put(m, "park_gate")
	t.update(m)
	ok(t.state_of("park_types") == "open", "5 types + a gate aren't 6 types")
	put(m, "park_cafe")
	t.update(m)
	ok(t.state_of("park_types") == "claimable", "6 types")
	m.buildings.clear()
	t.update(m)
	ok(t.state_of("park_types") == "claimable", "a met quest stays met")
	ok(t.claim("park_types") and t.points == 3, "a mission pays ✦")

	# Facts: the mood day and the old feeds.
	t.note_day(69.0)
	ok(t.state_of("park_mood") == "open", "a day at 69 isn't enough")
	t.note_day(75.0)
	t.note_day(30.0)
	ok(t.claim("park_mood") and t.points == 4, "one good day is kept")

	# Claim spends: ✦ and money (from the sim's money).
	ok(t.claim("park_lv2", sim) and t.points == 3 and t.cap("building_level") == 2, "building level 2 for 1 ✦")
	t.update(m, sim)
	sim.money = 299
	t.update(m, sim)
	ok(t.needs_done("park_shed2") == Vector2i(1, 2) and t.state_of("park_shed2") == "open", "$299 isn't $300")
	sim.money = 1000
	t.update(m, sim)
	ok(t.claim("park_shed2", sim) and sim.money == 700 and t.points == 2 and t.cap("sheds") == 2, "a shed for 1 ✦ + $300")
	ok(t.cap("specialties") == 0 and t.claim("park_spec", sim) and t.cap("specialties") == 1, "specialties")

	# All of: Choose a theme needs mood 70, a catch and a thief got away, plus 3 buildings at level 2.
	t.note("hired", 1)
	ok(t.claim("park_guard", sim) and sim.money == 900, "hire a guard: $200")
	t.caught = true
	ok(t.claim("park_catch") and t.points == 2, "a catch: +1 ✦")
	ok(t.state_of("park_theme") == "locked", "one parent left: needs every parent, so still locked")
	for id in ["park_pond", "park_cart", "park_bench"]:
		put(m, id, 2)
	t.update(m)
	ok(t.needs_done("park_theme") == Vector2i(1, 2) and t.state_of("park_theme") == "locked", "locked: its quest waits")
	t.note("visited", 1)
	t.note("sent", 5)
	t.escaped("Hana")
	ok(t.claim("park_visit", sim) and t.claim("park_send"), "visit and send")
	ok(t.state_of("park_away") == "open", "the escape counts only once its notice was closed")
	t.seen_escape()
	ok(t.claim("park_away") and t.points == 4, "got away: +1 ✦")
	t.update(m)
	ok(t.state_of("park_theme") == "open", "all three parents done, but the level-2 buildings were there before it opened")
	for id in ["park_pond", "park_cart", "park_bench"]:
		put(m, id, 2)
	t.update(m)
	ok(t.state_of("park_theme") == "claimable", "3 more built after it opened")
	ok(t.picks() == 0 and not t.pick_theme("zoo"), "no pick before Choose a theme")
	ok(t.claim("park_theme") and t.points == 3 and t.picks() == 1, "Choose a theme: 1 ✦, one pick")
	ok(not t.pick_theme("park") and t.pick_theme("zoo") and t.picks() == 0, "pick the zoo")
	ok(not t.pick_theme("festival"), "no second theme yet")
	ok(t.chapters() == ["start", "park", "zoo"], "chapters in opening order")
	ok(t.state_of("zoo_gate") == "claimable" and t.state_of("zoo_species") == "open" and t.state_of("zoo_habitat") == "locked",
		"the zoo's roots: the gate to buy, the missions to do")

	# Any of: a test-only node with two parents, needing either.
	ParkTree._add("zoo", "test_any", {"parents": ["zoo_garden", "zoo_snacks"], "points": 0, "gets": [{"type": "xp", "n": 5}]})
	ok(t.claim("zoo_gate") and t.state_of("test_any") == "locked", "neither parent: locked")
	ok(t.claim("zoo_snacks") and t.state_of("test_any") == "claimable", "one parent is enough")
	ok(t.claim("test_any", sim), "any-of node claimed")
	ParkTree._nodes.erase("test_any")
	t.claimed.erase("test_any")
	t.paid.erase("test_any")

	# Cross-chapter: the wall habitat needs Specialties in Your park.
	t.note_level(4)  # levels 2-4: +3 ✦
	t.note_level(4)
	t.note_level(3)
	ok(t.points == 4 and t.level == 4, "level-ups give 1 ✦ each, once")
	ok(t.claim("zoo_habitat") and t.points == 3, "wood-fence habitat")
	ok(t.needs_done("zoo_wall") == Vector2i(2, 2), "wall: ✦ and Specialties (claimed) met")
	var u := ParkTree.of(t.state())
	u.claimed.erase("park_spec")
	ok(u.needs_done("zoo_wall") == Vector2i(1, 2) and u.state_of("zoo_wall") == "open", "without Specialties: open, not claimable")
	ok(t.claim("zoo_wall") and t.points == 1, "wall habitat for 2 ✦")
	ok(t.finished("park") == false and t.finished("zoo") == false, "no far end yet")

	# Map quests in the zoo: species and comfort (moved from the old tree test).
	var cells: Array[Vector2i] = []
	for i in 6:
		cells.append(Vector2i(50 + i % 3, 50 + i / 3))
	var rocks := [{"id": "rocks", "cells": cells.slice(0, 3)}]
	m.habitats[Vector2i(50, 50)] = {"cells": cells, "fence": "fence", "animal": "klipspringer", "count": 1, "items": rocks}
	m.habitats[Vector2i(60, 50)] = {"cells": cells, "fence": "fence", "animal": "capybara", "count": 2, "items": []}
	m.habitats[Vector2i(70, 50)] = {"cells": cells, "fence": "fence", "animal": "red_panda", "count": 0, "items": []}
	ok(ParkTree.met({"kind": "comfort", "n": 80}, m), "klipspringer on 50% rocks is comfortable")
	ok(not ParkTree.met({"kind": "comfort", "n": 80, "fence": "wall"}, m), "but not in a wall habitat")
	ok(not ParkTree.met({"kind": "species", "n": 3}, m), "an empty habitat's species doesn't count")
	m.habitats[Vector2i(70, 50)]["count"] = 1
	t.update(m)
	ok(t.claim("zoo_species") and t.claim("zoo_comfort") and t.points == 3, "zoo missions: +2 ✦")
	var spent_zoo := 1 + 1 + 1 + 2  # gate, snacks, habitat, wall

	# Drop: every ✦ spent in the zoo comes back; rewards are not paid again after a re-pick.
	ok(not t.frozen("habitat"), "an owned theme's buildings aren't frozen")
	t.drop_theme("zoo")
	ok(t.points == 3 + spent_zoo, "drop refunds every ✦ spent in the zoo")
	ok(t.chapters() == ["start", "park"] and t.state_of("zoo_gate") == "hidden", "its tab goes away")
	ok(t.frozen("habitat") and t.frozen("habitat_net") and not t.frozen("park_cart"), "its buildings freeze")
	ok(t.claimed.has("park_theme") and t.points == 8, "Your park isn't touched")
	ok(t.pick_theme("zoo") and t.state_of("zoo_habitat") == "locked", "re-picked: starts fresh")
	ok(not t.frozen("habitat"), "re-picking thaws it (building it again needs its node, like any unclaimed one)")
	ok(t.needs_done("zoo_species") == Vector2i(0, 1), "its map quests start over")
	t.update(m)
	ok(t.claim("zoo_species") and t.points == 8, "a re-claimed mission pays no ✦ again")
	ok(t.claim("zoo_gate") and t.claim("zoo_habitat") and not t.frozen("habitat") and t.points == 6, "re-bought, thawed")

	# Save round trip, through the JSON the save file uses.
	var back := ParkTree.of(JSON.to_native(JSON.parse_string(SaveGame.to_text(t.state()))))
	ok(back.state() == t.state(), "state round-trips")
	ok(back.state_of("zoo_habitat") == "claimed" and back.state_of("zoo_wall") == "claimable" and back.points == 6, "states and ✦ kept")
	ok(ParkTree.of({}).state() == ParkTree.new().state(), "no tree in the save: a fresh one")
	var odd := ParkTree.of({"chapters": ["start", "zoo", "nope", "festival", "cinema"], "claimed": ["zoo_gate", "gone", "cinema_booth"]})
	ok(odd.chapters() == ["start", "zoo", "festival"] and odd.claimed == ["zoo_gate"], "unknown and extra chapters/nodes are dropped")
	var old := ParkTree.of({"opened": true, "themes": ["zoo"], "tiers": {"zoo": 2}, "good_day": true, "caught": true})
	ok(old.chapters() == ["start"] and old.caught, "a 2026-11-27 tree loads as a fresh one (its catch kept)")

	# Branch out sits deep: after the 2-✦ main-line node of every theme (4 ✦ in).
	var deep := {"zoo": "zoo_wall", "festival": "festival_lawn", "cinema": "cinema_lobby", "amusement": "amusement_wheel", "conference": "conference_expo"}
	ok(Goals.DIRECTIONS.keys().all(func(th: String) -> bool: return ParkTree.node(th + "_branch")["parents"] == [deep[th]] and ParkTree.node(deep[th])["points"] == 2),
		"Branch out: hangs off each theme's 2-✦ main-line node")
	# Every Branch out quest can be met with what the theme's own other nodes unlock (cinema has only 2 attractions).
	for th: String in Goals.DIRECTIONS:
		var bm := ParkMap.new()
		for id: String in ParkTree.nodes():
			if ParkTree.node(id)["chapter"] == th and id != th + "_branch":
				for g: Dictionary in ParkTree.node(id)["gets"]:
					if g["type"] == "build":
						for b: String in g["ids"]:
							for k in 3:
								put(bm, b)
		ok(ParkTree.met(ParkTree.node(th + "_branch")["quests"][0], bm), "Branch out can be met: " + th)
	var cm := ParkMap.new()
	for k in 3:
		put(cm, "cin_room")
	ok(ParkTree.met(ParkTree.node("cinema_branch")["quests"][0], cm), "cinema Branch out: 3 screen rooms do it")

	# No soft-lock: from a fresh park, claiming whatever is claimable in random orders (with random drops), an unpaid
	# ✦ earner in the open chapters is always reachable without spending ✦.
	var rng := RandomNumberGenerator.new()
	var stuck := 0
	for s in 200:
		rng.seed = s
		var w := ParkTree.new()
		max_facts(w)
		w.cash = 1 << 30
		for step in 300:
			if not earners(w).is_empty() and not free_earner(w):
				stuck += 1
				printerr("soft-lock, seed %d step %d: %s" % [s, step, str(w.state())])
				break
			if w.picks() > 0:
				var free := Goals.DIRECTIONS.keys().filter(func(th: String) -> bool: return not th in w.opened)
				w.pick_theme(free[rng.randi() % free.size()])
			if not w.themes().is_empty() and rng.randf() < 0.03:
				w.drop_theme(w.themes()[rng.randi() % w.themes().size()])
			var can: Array = []
			for id: String in ParkTree.nodes():
				if w.state_of(id) == "open" or w.state_of(id) == "claimable":
					meet(w, id)
					if w.state_of(id) == "claimable":
						can.append(id)
			if can.is_empty():
				break
			w.claim(can[rng.randi() % can.size()])
	ok(stuck == 0, "no soft-lock in 200 random walks")

	# Budget (Defaults): far ends and the ✦ a park can earn at 0.8.
	var earned := {}
	for id: String in ParkTree.nodes():
		var d := ParkTree.node(id)
		for g: Dictionary in d["gets"]:
			if g["type"] == "points":
				earned[d["chapter"]] = earned.get(d["chapter"], 0) + g["n"]
	var base: int = ParkLevel.MAX - 1 + earned["start"] + earned["park"]
	print("budget: levels %d, ch. 1 %d, Your park %d (far end %d)" % [ParkLevel.MAX - 1, earned["start"], earned["park"], far("park")])
	ok(far("park") == 11, "cheapest path to the far end of Your park = 11")
	for th: String in Goals.DIRECTIONS:
		print("budget: %s missions %d ✦, far end %d ✦, earnable with it %d ✦" % [th, earned[th], far(th), base + earned[th]])
		ok(far(th) == 8, th + ": cheapest path to the far end = 8")
		ok(earned[th] == 6, th + ": 6 ✦ of missions")
		ok(base + earned[th] == 25, th + ": about 25 ✦ to earn")

	# Node data: parents in the same chapter, after/parents exist, every node gets something, every building and
	# animal is in some node of its theme.
	var animals := {}
	for id: String in ParkTree.nodes():
		var d := ParkTree.node(id)
		ok(not d["gets"].is_empty(), id + ": gets nothing")
		ok(d["kind"] in ["do", "buy"] and d["icon"] != "", id + ": kind and icon")
		for p: String in d["parents"]:
			ok(ParkTree.node(p).get("chapter", "") == d["chapter"], id + ": parent " + p + " not in its chapter")
		for a: String in d["after"]:
			ok(not ParkTree.node(a).is_empty() and ParkTree.node(a)["chapter"] != d["chapter"], id + ": bad after " + a)
		for g: Dictionary in d["gets"]:
			if g["type"] == "animal":
				for a: String in g["ids"]:
					animals[a] = true
			if g["type"] == "build":
				for b: String in g["ids"]:
					ok(not Buildings.get_def(b).is_empty(), id + ": unknown building " + b)
			if g["type"] == "cap":
				ok(ParkTree.BASE.has(g["key"]), id + ": unknown cap " + g["key"])
	ok(animals.size() == Animals.ALL.size(), "every animal is in a zoo node")
	for th: String in Goals.DIRECTIONS:
		var covered := {}
		for id: String in ParkTree.nodes():
			if ParkTree.node(id)["chapter"] == th:
				for g: Dictionary in ParkTree.node(id)["gets"]:
					if g["type"] == "build":
						for b: String in g["ids"]:
							covered[b] = true
		for b: String in Buildings.themes()[th]:
			ok(covered.has(b), th + ": " + b + " is in no node")
	done()
