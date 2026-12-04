extends SceneTree
# The park tree screen read from ParkTree (TreeScreen's pure helpers and a claim on the real screen), the caps the park
# now takes from the tree (ParkMap.cap via the sim's tree), level-ups feeding ✦, and the chapter switch's onion.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _initialize() -> void:
	var t := ParkTree.new()
	ok(TreeScreen.default_chapter(t) == "start", "a new park shows A fresh start")
	var peek := TreeScreen.card_info(t, "park_spec", 0)  # Your park not open yet: the card says what opens it
	ok(peek["waits"] == ["start_book"] and not peek["one_of"] and peek["needs"].is_empty(), "closed chapter: claim first %s" % [peek["waits"]])
	ok(TreeScreen.openers("zoo").size() > 1 and TreeScreen.card_info(t, "zoo_gate", 0)["one_of"],
		"a theme opens from any theme pick")
	t.opened.append("park")
	ok(TreeScreen.default_chapter(t) == "park" and TreeScreen.chapter_title("park") == "Your park"
		and TreeScreen.chapter_title("zoo") == "Zoo", "the newest chapter shows; titles")
	ok(TreeScreen.chapter_nodes("park").size() == ParkTree.DATA["park"].size(), "a chapter's nodes")

	# lines: roots hang off the lit hub, a claimed parent lights its line, else a fuse; hidden nodes get none
	ok(TreeScreen.line_mode(t, "", "park_lv2") == "lit", "root line lit")
	ok(TreeScreen.line_mode(t, "park_lv2", "park_shed2") == "fuse", "locked child: a fuse")
	ok(TreeScreen.line_mode(t, "park_shed2", "park_spec") == "", "hidden: no line")
	ok(not TreeScreen.knot_lit(t, "park_theme"), "an all-of knot waits for every parent")

	# claimable count (the ✦ chip) and the card
	t.points = 1
	ok(TreeScreen.claimable(t) == 3, "1 ✦: lv2, plot 1 and 2×1 are claimable (%d)" % TreeScreen.claimable(t))
	var c := TreeScreen.card_info(t, "park_shed2", 0)
	ok(c["state"] == "locked" and c["waits"] == ["park_lv2"] and not c["needs"].any(func(n: Array) -> bool: return n[0].begins_with("Claim")),
		"a locked card shows what it waits for as its own row, not a need: %s" % [c["needs"]])
	ok(c["needs"].has(["$300", false, "", ""]) and c["gets"] == ["2 builder sheds"], "money need unmet, gets: %s" % [c["gets"]])
	var hidden := TreeScreen.card_info(t, "park_spec", 0)
	ok(hidden["state"] == "hidden" and hidden["needs"].is_empty() and hidden["gets"] == ["Builder specialties"],
		"a hidden card shows what it gives, not how")
	ok(TreeScreen.card_info(t, "park_lv2", 0)["needs"] == [["1 of 1 park point", true, "", "point"]], "a buy node needs its ✦")
	# NEW4: the ✦ need's progress, what a locked node waits for, the best day under a day mission
	var lv3 := TreeScreen.card_info(t, "park_lv3", 0)
	ok(t.points_need("park_lv3") == Vector2i(1, 2) and TreeScreen.points_text(t.points_need("park_lv3")) == "1 of 2 park points",
		"1 ✦ toward a 2 ✦ node: 1 of 2")
	ok(t.points_need("park_guard") == Vector2i.ZERO, "a mission costs no ✦")
	ok(lv3["state"] == "hidden", "(hidden: no needs shown)")
	ok(TreeScreen.waits_for(t, "park_catch") == ["park_guard"], "locked: waits for its parent")
	ok(TreeScreen.waits_for(t, "park_lv2") == [], "not locked: waits for nothing")
	t.claimed.append("park_mood")
	ok(TreeScreen.waits_for(t, "park_theme") == ["park_catch", "park_away"], "all of: only the missing parents %s" % [TreeScreen.waits_for(t, "park_theme")])
	t.claimed.erase("park_mood")
	ok(TreeScreen.best_day(t, "mood_day") == "", "no day yet: no best day")
	t.note_day(57.6)
	t.note_day(41.0)
	ok(TreeScreen.best_day(t, "mood_day") == "Best day: 58" and TreeScreen.best_day(t, "fines") == "", "best day: 58 (rounded)")
	t.note("strolls", 4)
	t.claimed.append("park_types")
	var mood := TreeScreen.card_info(t, "park_mood", 0)
	ok(mood["needs"] == [["A day with an average guest mood of 70", false, "Best day: 58", ""]], "the mood card: %s" % [mood["needs"]])
	ok(TreeScreen.card_info(t, "park_strolls", 0)["needs"][0] == ["10 lovely strolls in a day", false, "Best day: 4", ""],
		"strolls too")
	t.claimed.erase("park_types")
	# the ✦ dot: last on the rim, fills with the points held; the others fill in order
	ok(TreeNodeView.dot_fill(2, 1, 3, Vector2i(1, 2)) == 0.5 and TreeNodeView.dot_fill(0, 1, 3, Vector2i(1, 2)) == 1.0
		and TreeNodeView.dot_fill(1, 1, 3, Vector2i(1, 2)) == 0.0, "1 quest met, 1 of 2 ✦: one dot, a half star")
	ok(TreeNodeView.dot_fill(0, 1, 2, Vector2i(2, 2)) == 0.0 and TreeNodeView.dot_fill(1, 1, 2, Vector2i(2, 2)) == 1.0,
		"✦ met, quest not: the star full, the quest dot empty")
	ok(TreeScreen.get_text({"type": "cap", "key": "variants", "n": 2}) == "Bigger stands: the 2×2 size"
		and TreeScreen.get_text({"type": "points", "n": 2}) == "2 park points", "gets lines")

	# the picker: a claimed Choose a theme offers the themes; a theme's root card has Drop
	t.claimed.append_array(["park_types", "park_mood", "park_guard", "park_catch", "park_visit", "park_send", "park_away", "park_theme"])
	ok(TreeScreen.knot_lit(t, "park_theme"), "the knot lights once all parents are claimed")
	var pick := TreeScreen.card_info(t, "park_theme", 0)
	ok(pick["picks"].size() == 5 and pick["picks"].has("zoo"), "the picker offers every theme: %s" % [pick["picks"]])
	ok(t.pick_theme("zoo") and TreeScreen.card_info(t, "park_theme", 0)["picks"].is_empty(), "one pick, used")
	ok(TreeScreen.default_chapter(t) == "zoo" and TreeScreen.theme_root("zoo") == "zoo_gate", "the new theme shows")
	ok(TreeScreen.card_info(t, "zoo_gate", 0)["drop"] and not TreeScreen.card_info(t, "zoo_habitat", 0)["drop"]
		and not TreeScreen.card_info(t, "park_lv2", 0)["drop"], "Drop only on a theme's root")

	# pins: ch. 1 pins its next node itself; up to 3; a claim or a drop unpins; they survive a save
	var p := ParkTree.new()
	ok(p.pins == ["start_gate"], "a new tree pins the first goal")
	p.opened.append("park")
	ok(p.pin("park_lv2") and p.pin("park_plot1") and not p.pin("park_var1") and not p.pin("park_lv2"), "up to 3, once each")
	p.quests["start_gate/0"] = true
	ok(p.claim("start_gate") and p.pins == ["start_path", "park_lv2", "park_plot1"], "the next goal pins itself first, the gate unpins: %s" % [p.pins])
	ok(ParkTree.of(p.state()).pins == p.pins, "pins survive a save")
	p.unpin("park_plot1")
	ok(p.pins == ["start_path", "park_lv2"], "unpin")
	# ch. 1 done: Choose a theme pins itself, in the oldest pin's place when full; an unpin sticks
	p.pin("park_plot1")
	for id: String in ParkTree.DATA["start"]:
		p.quests[id + "/0"] = true
	p.note("book", 1)
	for id: String in ParkTree.DATA["start"]:
		if id == "start_book":  # the player unpinned the last goal and pinned something else: pins full
			p.unpin(id)
			p.pin("park_var1")
		p.claim(id)
	ok(p.pins == ["park_theme", "park_plot1", "park_var1"], "Choose a theme pinned, the oldest (Building level 2) out: %s" % [p.pins])
	p.unpin("park_theme")
	ok(not "park_theme" in ParkTree.of(p.state()).pins, "unpinned, it stays unpinned after a load")
	# the hero card: waits until the roller reaches it, rides its inner edge, stops at its place
	ok(TreeScreen.hero_x(400.0, 144.0, 480.0, Vector2(640, 640)) == 400.0, "going left: waits while the rollers are shut")
	ok(TreeScreen.hero_x(400.0, 144.0, 480.0, Vector2(300, 980)) == 300.0, "rides the left roller's inner edge")
	ok(TreeScreen.hero_x(400.0, 144.0, 480.0, Vector2(128, 1152)) == 144.0, "stops at its place")
	ok(TreeScreen.hero_x(400.0, 656.0, 480.0, Vector2(500, 1000)) == 520.0, "going right: its right side on the right roller")
	ok(TreeScreen.hero_x(400.0, 656.0, 480.0, Vector2(128, 1152)) == 656.0, "and stops at its place")

	# caps come from the sim's tree; a level-up gives 1 ✦
	var m := ParkMap.new()
	m.money = 1 << 20
	var sim := ParkSim.new(m, 1)
	ok(m.tree == sim.tree and m.cap("building_level") == 1 and m.cap("plots") == 0 and m.cap("specialties") == 0, "a new park's caps")
	sim.tree.opened.append("park")
	sim.tree.points = 1
	ok(sim.tree.claim("park_lv2", sim) and m.cap("building_level") == 2, "claiming raises the cap the map reads")
	var restored := ParkTree.new()
	sim.tree = restored
	ok(m.tree == restored, "a restored tree reaches the map")
	sim.xp = ParkLevel.THRESHOLDS[2]  # level 3
	for i in ParkSim.TPS:
		sim.step()
	ok(restored.points == 2 and restored.level == 3, "levels 2 and 3 gave 2 ✦ (%d)" % restored.points)

	# the screen: a claim plays out and lights the way on
	var s2 := ParkSim.new(ParkMap.new(), 2)
	s2.tree.opened.append("park")
	s2.tree.points = 1
	var screen := TreeScreen.new()
	screen.sim = s2
	root.add_child(screen)
	await process_frame
	screen.open()
	ok(screen.is_open() and screen.chapter == "park" and s2.tree.facts.get("book", 0) == 1, "opens on Your park; the book quest")
	screen.open_card("park_lv2")
	ok(screen.card.visible and screen.card_id == "park_lv2", "a node's card")
	screen.claim("park_lv2")
	ok("park_lv2" in s2.tree.claimed and screen.card_id == "" and s2.tree.points == 0, "claimed from the screen")
	screen._step_claim(TreeMotion.CLAIM_END)
	ok(screen._anim.is_empty() and screen._dots["park_shed2"].state == "open"
		and screen._lines[["park_lv2", "park_shed2"]].mode == "lit", "the child opens, its line is lit")
	ok(screen._lines[["park_shed2", "park_spec"]].mode == "fuse" and screen._dots["park_spec"].state == "locked",
		"the next one shows, locked behind a fuse")
	screen.back()
	ok(screen.card_id == "", "Esc closes")

	# a pin clicked while its card is open: no second pop; the ribbons roll in under a card and out after
	screen.open_pin("park_shed2")
	screen.card.scale = Vector2.ONE
	screen.open_pin("park_shed2")
	ok(screen.card.visible and screen.card.scale == Vector2.ONE, "the open pin's card doesn't pop again")
	await create_timer(Motion.BAR_TIME + 0.1).timeout
	ok(is_zero_approx(screen.scroll.ribbons) and screen.scroll.tab_at(screen.scroll._ribbon(0).position) == -1,
		"ribbons rolled in under the card")
	screen.back()
	await create_timer(Motion.BAR_TIME + 0.1).timeout
	ok(is_equal_approx(screen.scroll.ribbons, 1.0), "ribbons out again (%.2f)" % screen.scroll.ribbons)
	ok(not screen.card.visible, "the card is gone after its close motion")

	# a narrow card, as tall as its content; the map pans the node into its half and back on close
	screen.open()
	var home: Vector2 = screen.map.pan
	screen.open_card("park_spec")
	await create_timer(0.6).timeout
	ok(screen.card.size.x <= TreeScreen.CARD_W and screen.card.size.y < screen.card_rect(true).size.y - 40.0
		and screen.map.pan.distance_to(home) > 10.0, "a fitted card (%s in %s); the map panned (%s → %s)" % [screen.card.size, screen.card_rect(true).size, home, screen.map.pan])
	screen.back()
	ok(screen.card.visible and screen.card_id == "", "closed at once, still fading out")
	await create_timer(0.6).timeout
	ok(not screen.card.visible and screen.map.pan.distance_to(home) < 1.0, "out, and the map panned back")

	# an unpinned row slides out of the pin bar, then its gap closes
	var bar := PinBar.new()
	root.add_child(bar)
	s2.tree.pins.clear()
	s2.tree.pin("park_spec")
	bar.show_pins(s2.tree)
	s2.tree.unpin("park_spec")
	bar.show_pins(s2.tree)
	ok(bar.get_child_count() == 1, "the unpinned row stays to leave")
	await create_timer(PinBar.OUT_TIME + PinBar.CLOSE_TIME + 0.2).timeout
	ok(bar.get_child_count() == 0, "then it's gone")
	bar.queue_free()

	# the first catch waits while the tree is up, and plays once it closes
	var fc := FirstCatch.new()
	fc.sim = s2
	fc.hold = true
	s2.arrests.append({"tick": 0, "pos": Vector2(5, 5), "guard": 0, "amount": 40, "wrongful": false, "kind": "thief"})
	fc.step(0.1)
	ok(fc.phase == "" and not s2.first_caught, "no cutscene inside the tree")
	fc.hold = false
	fc.step(0.5)
	ok(fc.phase == "" and not s2.first_caught, "still waiting half a second after the tree closes")
	fc.step(0.6)
	ok(fc.phase == "catch" and s2.first_caught, "it plays a moment after the tree closes")
	fc.free()

	# chapter switches between chapters of different ring counts: the new one comes in ring by ring from the centre,
	# lines first
	s2.tree.opened.append("zoo")
	for to: String in ["start", "park", "zoo", "park"]:  # 7 → 6 → 7 → 4 → 7 rings
		var from := screen.chapter
		screen.show_chapter(to)
		var built := false
		var last := {}
		var bad := ""
		while not screen._switch.is_empty():
			var st: float = screen._switch["t"]
			screen._step_switch(1.0 / 60.0)
			if screen.chapter != to:
				continue
			var k: float = st + 1.0 / 60.0 - screen._switch.get("half", st + 1.0 / 60.0)
			for id: String in screen._dots:
				var a: float = screen._dots[id].modulate.a
				var d: int = screen._depth[id]
				if a < last.get(id, 0.0) - 0.001:
					bad = "%s fades out again after the build" % id
				if built and not screen._switch.is_empty() and absf(a - TreeMotion.node_in(d - 1, k)) > 0.001:
					bad = "%s (ring %d) alpha %.2f off its ring's time" % [id, d, a]
				for o: String in screen._dots:
					if screen._depth[o] > d and screen._dots[o].modulate.a > a + 0.001:
						bad = "%s (ring %d) ahead of %s (ring %d)" % [o, screen._depth[o], id, d]
				last[id] = a
			for key: Array in screen._lines:  # a node only shows once every line into it has drawn all the way
				var into := String(key[1]).trim_prefix("knot:")
				if screen._dots[into].modulate.a > 0.0 and screen._lines[key].grow < 1.0:
					bad = "%s fades in before its line from %s arrives" % [into, key[0]]
			built = true
		ok(bad == "", "%s → %s: %s" % [from, to, bad])
		ok(screen.chapter == to and screen._dots.values().all(func(n: Node) -> bool: return n.modulate.a == 1.0),
			"%s → %s ends with every node in" % [from, to])
	screen.free()
	done()
