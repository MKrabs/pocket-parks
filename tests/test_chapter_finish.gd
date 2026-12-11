extends SceneTree
const Crown := TreeScreen.Crown
# Finishing a chapter has a moment (TreeScreen.finishes, _step_moment): it fires once, on the claim that finishes the
# chapter, and not again after a load; the crown and the next chapter's ribbon wait for their beat.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

## A sim with A fresh start claimed up to its last node, which is claimable.
func _almost() -> ParkSim:
	var sim := ParkSim.new(ParkMap.new(), 1)
	var ids: Array = ParkTree.DATA["start"].keys()
	sim.tree.claimed.assign(ids.slice(0, -1))
	sim.tree.note("book", 1)
	return sim

func _initialize() -> void:
	# pure: the last claim finishes ch. 1; nothing after it does, nor after a load
	var t := _almost().tree
	var before := ParkTree.of(t.state())
	ok(t.claim("start_book") and TreeScreen.finishes(before, t, "start_book") == "start", "the last node finishes A fresh start")
	t.points = 5
	before = ParkTree.of(t.state())
	ok(t.claim("park_lv2") and TreeScreen.finishes(before, t, "park_lv2") == "", "a claim after it: no second moment")
	var loaded := ParkTree.of(t.state())
	before = ParkTree.of(loaded.state())
	ok(loaded.finished("start") and loaded.claim("park_plot1") and TreeScreen.finishes(before, loaded, "park_plot1") == "",
		"after a load: no moment")

	# the screen: the moment plays after the claim's motion, once
	var sim := _almost()
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child(screen)
	await process_frame
	screen.open("start")
	screen.scroll.step(5.0)
	screen.claim("start_book")
	ok("park" in sim.tree.opened and screen._moment.get("ch") == "start", "the moment is queued behind the claim")
	ok(screen.scroll._labels.size() == 1 and not screen.scroll._crowned[0], "no crown, no new ribbon during the claim")
	screen._step_claim(TreeMotion.CLAIM_END)
	ok(screen.scroll._labels.size() == 1 and not screen.scroll._crowned[0], "still none once the claim has played")
	screen._step_moment(0.0)
	var m := screen._moment
	ok(m["zoom"] < 1.0 and m["home"] == [Vector2.ZERO, 1.0], "the map glides out to show the whole chapter")
	screen._step_moment(TreeMotion.BURSTS[0])
	ok(screen._finish_text.text == "Chapter finished: A fresh start" and is_instance_valid(m["glow"]), "the line and the glow")
	ok(m["bursts"] == 1 and screen._fireworks.bursts.size() == 1, "fireworks: the first over the claimed node")
	screen._step_moment(TreeMotion.CROWN_AT + 0.5 - m["t"])
	var c: Crown = m["crown"]
	ok(c.landed() < 0.0 and c.trail[0].distance_to(c.hub) > 1.0 and m["bursts"] > 3, "the crown laps the hub, more fireworks")
	ok(not screen.scroll._crowned[0] and screen.scroll._current == 0, "no crown on the ribbon while it flies")
	screen._step_moment(TreeMotion.LAND_AT - m["t"])
	ok(c.trail[0].distance_to(c.dest) < 1.0, "it flies to the ribbon")
	ok(screen.scroll._crowned == [true] and screen.scroll._current == -1 and screen.scroll.crown_at == 0, "crowned on landing")
	ok(screen.scroll.drain_at == 0 and screen.scroll.drain_k == 0.0, "the colour waits, then drains")
	screen.show_chapter("start")  # a ribbon click mid-moment does nothing
	screen._step_moment(TreeMotion.NEXT_AT - m["t"])
	ok(screen.scroll._labels == ["A fresh start", "Your park"] and screen.scroll.new_at == 1 and screen._switch.is_empty(),
		"the next ribbon pops in")
	screen._step_moment(TreeMotion.FINISH_END)
	ok(screen._moment.is_empty() and screen._switch.get("to") == "park", "then the tree switches to it")
	# pure: the crown's path starts in the hub and ends on the ribbon; the fit zoom shows the whole rect
	ok(TreeMotion.crown_path(0.0, Vector2(5, 5), Vector2(90, 400)) == Vector2(5, 5), "the crown starts in the hub")
	ok(TreeMotion.crown_path(TreeMotion.LAND_AT - TreeMotion.CROWN_AT, Vector2.ZERO, Vector2(90, 400)).is_equal_approx(Vector2(90, 400)),
		"and lands on the ribbon")
	ok(is_equal_approx(TreeMotion.fit_zoom(Rect2(0, 0, 2000, 500), Vector2(1000, 600)), 0.5), "fit zoom")
	ok(TreeMotion.spark(TreeMotion.BURST_LIFE, Vector2.RIGHT, 100.0).z == 0.0, "sparks fade out")
	sim.tree.points = 5
	screen._switch = {}
	screen._build("park")
	screen.claim("park_lv2")
	ok(screen._moment.is_empty(), "a later claim: no moment")
	# a load: the finished chapter is crowned, no moment
	var sim2 := ParkSim.new(ParkMap.new(), 2)
	sim2.tree = ParkTree.of(sim.tree.state())
	var s2 := TreeScreen.new()
	s2.sim = sim2
	root.add_child(s2)
	await process_frame
	s2.open("start")
	ok(s2._moment.is_empty() and s2.scroll._crowned[0] and s2.scroll._labels.size() == 2, "after a load: crowned at once, no moment")
	done()
