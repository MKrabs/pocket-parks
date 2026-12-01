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

	# A Fountain site nobody can build is stalled; the card says what it needs and where to get it.
	var sim := ParkSim.new(m, 1)
	ok(sim.build("fountain", Vector2i(6, 6)), "a Fountain site")
	var j := sim.job_at(Vector2i(6, 6))
	ok(sim.stalled(j), "no Water builder: stalled")
	ok(InfoCard.site_line(sim, j).contains("specialties unlock in the park tree"), "card: %s" % InfoCard.site_line(sim, j))
	m.tree.claimed.append("park_spec")
	ok(InfoCard.site_line(sim, j).contains("pick Water at a builder shed"), "a free slot: pick it at a shed")
	m.specialties[Vector2i(2, 2)] = ["water"]
	ok(not sim.stalled(j), "a Water builder: not stalled")

	# The Staff tab's "more worker types" link: the next specialties node, gone once all are claimed.
	ok(m.tree.unlocker("specialties", m.cap("specialties") + 1) == "park_spec2", "after park_spec: park_spec2")
	m.tree.claimed.append("park_spec2")
	ok(m.tree.unlocker("specialties", m.cap("specialties") + 1) == "", "all claimed: no link")

	# The stalled ring loops circle -> triangle -> circle.
	ok(SiteRing.morph(0.0) == 0.0 and SiteRing.morph(SiteRing.PERIOD / 2) == 1.0, "morph: circle, then triangle")
	ok(SiteRing.morph(SiteRing.PERIOD) == 0.0, "morph: back to the circle")
	var dot := SiteRing.sign_points(0.0)
	ok(Array(dot).all(func(p: Vector2) -> bool: return is_equal_approx(p.length(), SiteRing.SIGN)), "m=0: the sign is a circle")
	var tri := SiteRing.sign_points(1.0)
	var top := INF
	var bottom := -INF
	for p in tri:
		top = minf(top, p.y)
		bottom = maxf(bottom, p.y)
	var low := Array(tri).filter(func(p: Vector2) -> bool: return p.y > bottom - 0.3).map(func(p: Vector2) -> float: return p.x)
	ok(top < -SiteRing.SIGN * 0.8, "m=1: apex up")
	ok(low.max() - low.min() > SiteRing.SIGN, "m=1: flat bottom")
	ok(maxf(-top, bottom) < SiteRing.R - 1.75, "the sign stays inside the ring")
	done()
