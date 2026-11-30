extends SceneTree
# The park tree screen read from ParkTree (TreeScreen's pure helpers and a claim on the real screen), the caps the park
# now takes from the tree (ParkMap.cap via the sim's tree), level-ups feeding ✦, and old 0.5.0 saves (ParkTree.migrated).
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
	ok(c["state"] == "locked" and c["needs"][0] == ["After: Building level 2", false], "a locked card says after what: %s" % [c["needs"]])
	ok(c["needs"].has(["$300", false]) and c["gets"] == ["2 builder sheds"], "money need unmet, gets: %s" % [c["gets"]])
	var hidden := TreeScreen.card_info(t, "park_spec", 0)
	ok(hidden["state"] == "hidden" and hidden["needs"].is_empty() and hidden["gets"] == ["Builder specialties"],
		"a hidden card shows what it gives, not how")
	ok(TreeScreen.card_info(t, "park_lv2", 0)["needs"] == [["1 park point", true]], "a buy node needs its ✦")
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

	# old saves: the Your-park buy nodes their level gave are claimed for free, and those levels give no ✦ again
	var old := ParkTree.migrated(4)
	for id: String in ["park_lv2", "park_lv3", "park_shed2", "park_spec", "park_plot1", "park_plot2", "park_var1", "park_var2"]:
		ok(id in old.claimed and old.paid.has(id), "level 4 had " + id)
	ok(not "park_shed3" in old.claimed and not "park_types" in old.claimed, "but not the 3rd shed or missions")
	ok(old.cap("building_level") == 3 and old.cap("sheds") == 2 and old.cap("plots") == 2 and old.points == 0
		and "park" in old.opened, "same caps as before, no ✦, Your park open")
	old.note_level(4)
	ok(old.points == 0, "the levels it had give nothing again")
	ok(ParkTree.of(old.state()).state() == old.state(), "it saves")
	ok(ParkTree.migrated(1).claimed == ["park_spec"], "level 1 had one specialty slot")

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
	ok("park_lv2" in s2.tree.claimed and not screen.card.visible and s2.tree.points == 0, "claimed from the screen")
	screen._step_claim(TreeMotion.CLAIM_END)
	ok(screen._anim.is_empty() and screen._dots["park_shed2"].state == "open"
		and screen._lines[["park_lv2", "park_shed2"]].mode == "lit", "the child opens, its line is lit")
	ok(screen._lines[["park_shed2", "park_spec"]].mode == "fuse" and screen._dots["park_spec"].state == "locked",
		"the next one shows, locked behind a fuse")
	screen.back()
	ok(screen.card_id == "", "Esc closes")
	screen.free()
	done()
