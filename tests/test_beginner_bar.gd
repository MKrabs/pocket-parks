extends SceneTree
# The build bar for beginners (NEW5): during chapter 1 only its builds plus what the park owns; locked items say why
# and name the park tree node that unlocks them.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _initialize() -> void:
	Buildings.use("park")
	var owned := ["park_gate", "park_pond", "park_tree", "park_shed", "park_path"]  # the run-down start
	var t := ParkTree.new()
	var steps := ParkTree.DATA["start"].keys()
	var want := ["park_gate", "park_path", "park_tree", "park_pond", "park_cart", "park_shed"]
	for i in steps.size():  # every ch. 1 step: the start's builds; the Fountain once "Plant a tree" is claimed
		var ids := t.bar_ids(true, owned)
		var w := want + (["fountain"] if i >= 5 else [])
		ok(ids.size() == w.size() and w.all(func(b: String) -> bool: return b in ids), "step %d: %s" % [i, ids])
		ok(not "park_bench" in ids and not "park_kiosk" in ids, "step %d: no bench, no bigger stands" % i)
		t.claimed.append(steps[i])
	ok(t.bar_ids(true, owned + ["park_bench"]).has("park_bench"), "a bench the park owns stays on offer")
	ok(t.bar_ids(false, owned).has("park_bench"), "after ch. 1: the whole neutral pack")

	# Lock reasons and the node that unlocks.
	var m := ParkMap.new()
	m.tree = ParkTree.new()
	m.money = 100000
	ok(BuildBar.lock(m, "park_path") == ["", ""], "a path is never locked")
	ok(BuildBar.lock(m, "park_kiosk") == ["Unlocks in the park tree", "park_var1"], "the Kiosk: Bigger stands")
	ok(BuildBar.lock(m, "park_cafe")[1] == "park_var2", "the Park Café: 2×2 variants")
	ok(m.place("park_shed", Vector2i(2, 2)), "a shed")
	ok(BuildBar.lock(m, "park_shed") == ["More sheds in the park tree", "park_shed2"], "a 2nd shed: its node")
	ok(BuildBar.lock(m, "fountain") == ["", ""], "the Fountain stays placeable without a Water builder")
	ok(BuildBar.locked_text(m, "park_shed", "x", true) == "Sheds (max)\nunlock in tree    ", "the shed's label")
	ok(BuildBar.locked_text(m, "park_cafe", "x", true) == "Park Café\nunlock in tree    ", "a size's label: %s" % BuildBar.locked_text(m, "park_cafe", "x", true))

	# A Fountain site nobody can build is stalled; the card says what it needs and where to get it.
	var sim := ParkSim.new(m, 1)
	ok(sim.build("fountain", Vector2i(6, 6)), "a Fountain site")
	var j := sim.job_at(Vector2i(6, 6))
	ok(sim.stalled(j), "no Water builder: stalled")
	ok(InfoCard.requires(sim, j) == "park_spec" and not InfoCard.site_line(sim, j).contains("None yet"),
		"no slot: the card's link to Specialties, no text line: %s" % InfoCard.site_line(sim, j))
	m.tree.claimed.append("park_spec")
	ok(InfoCard.requires(sim, j) == "", "a free slot: no link")
	ok(InfoCard.site_line(sim, j).contains("pick Water at a builder shed"), "a free slot: pick it at a shed")
	m.specialties[Vector2i(2, 2)] = ["water"]
	ok(not sim.stalled(j), "a Water builder: not stalled")

	# The stalled dot pulses within its bounds and loops.
	var ks := range(40).map(func(i: int) -> float: return SiteRing.pulse(SiteRing.PERIOD * i / 20.0))
	ok(ks.min() >= 0.7 - 1e-4 and ks.max() <= 1.0 + 1e-4 and ks.max() - ks.min() > 0.25, "pulse: between 0.7 and 1.0")
	ok(is_equal_approx(SiteRing.pulse(0.3), SiteRing.pulse(0.3 + SiteRing.PERIOD)), "pulse: loops")
	done()
