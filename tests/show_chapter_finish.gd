extends SceneTree
# Finishing a chapter: A fresh start with only its last node (Open the park tree) left, claimable. At 0.7 s it is claimed:
# the claim's motion → (3.1 s) the map glides out to the whole chapter, a glow wave runs out from the hub, fireworks
# burst over the chapter (the first over the claimed node), "Chapter finished: A fresh start" fades in → (4.5 s) a crown
# sparkles up in the hub, laps it, flies like a comet to the ribbon → (6.4 s) clicks in with a spark puff → the
# ribbon's colour drains, roller end first → (7.3 s) the Your park ribbon pops in → (7.9 s) the map glides back and the
# tree switches to it. Then again, every SHOW_HOLD (10) s after the claim.
# ./gd demo res://tests/show_chapter_finish.gd
# Stills: ./gd shot shots/TF3.png 4 res://tests/show_chapter_finish.gd  (burst 4 s, crown flying 6 s, drain 7 s)

const MAIN := preload("res://main.gd")  # for SHOW_HOLD

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	_round(null)

func _round(old: Node) -> void:
	if old:
		old.queue_free()
	var sim := ParkSim.new(ParkMap.new(), 1)
	sim.tree.claimed.assign(ParkTree.DATA["start"].keys().slice(0, -1))
	sim.tree.note("book", 1)
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child.call_deferred(screen)
	(func() -> void:
		screen.open("start")
		screen.scroll.step(5.0)
		await create_timer(0.7).timeout
		screen.claim("start_book")
		await create_timer(MAIN.SHOW_HOLD).timeout
		_round(screen)).call_deferred()
