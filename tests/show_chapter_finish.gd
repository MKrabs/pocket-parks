extends SceneTree
# Finishing a chapter: A fresh start with only its last node (Open the park tree) left, claimable. At 1 s it is claimed:
# the claim's motion → a warm glow wave runs out from the hub over the chapter's nodes → "Chapter finished: A fresh
# start" fades in over the sky → the ribbon greys and its crown pops → the Your park ribbon pops in → the tree switches
# to it. Then again, every SHOW_HOLD (10) s.
# ./gd demo res://tests/show_chapter_finish.gd
# Stills: ./gd shot shots/TF3.png 4 res://tests/show_chapter_finish.gd  (glow ~3.5 s, crown ~4.5 s, new ribbon ~5 s)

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
		await create_timer(1.0).timeout
		screen.claim("start_book")
		await create_timer(MAIN.SHOW_HOLD).timeout
		_round(screen)).call_deferred()
