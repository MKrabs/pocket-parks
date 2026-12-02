extends SceneTree
# The tree says why (NEW4): Your park early on, 1 ✦ to spend. The cards cycle, one step every SHOW_HOLD (10) s: a locked
# node (a "Claim first" row with the Hire a guard node: the demo clicks it a hold later and the guard's card opens), Land plot 3 open with its ✦ half full ("1 of 2 park points", a half-lit star on the rim), and A happy day
# with "Best day: 58" under the mood mission. Watch the star dots on the rim of every ✦ node.
# ./gd demo res://tests/show_tree_why.gd
# Stills (FOCUS=park_guard: the icon clicked): CARD=park_catch | park_plot3 | park_mood ./gd shot shots/NEW4.png 2 res://tests/show_tree_why.gd

const MAIN := preload("res://main.gd")  # for SHOW_HOLD
const CARDS :=["park_catch", "park_plot3", "park_mood"]

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var m := ParkMap.new()
	m.money = 400
	var sim := ParkSim.new(m, 1)
	var t := sim.tree
	t.opened.assign(["start", "park"])
	t.claimed.assign(ParkTree.DATA["start"].keys() + ["park_lv2", "park_plot1", "park_plot2", "park_types"])
	t.points = 1
	t.note_day(52.0)
	t.note_day(58.0)
	t.pins.assign(["park_theme"])
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child.call_deferred(screen)
	(func() -> void:
		screen.open("park")
		screen.scroll.step(5.0)
		var id := OS.get_environment("CARD")
		if id != "":
			screen.open_card(id)
			if OS.get_environment("FOCUS") != "":
				screen.focus(OS.get_environment("FOCUS"))
		else:
			_cycle(screen)).call_deferred()

func _cycle(screen: TreeScreen) -> void:
	var hold: float = MAIN.SHOW_HOLD
	var i := 0
	while true:
		await create_timer(hold).timeout
		screen.open_card(CARDS[i % CARDS.size()])
		if CARDS[i % CARDS.size()] == "park_catch":  # as if its Hire a guard icon was clicked
			await create_timer(hold).timeout
			screen.focus("park_guard")
		await create_timer(hold).timeout
		screen.back()
		i += 1
