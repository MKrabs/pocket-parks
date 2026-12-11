extends SceneTree
# The claim star (TF7): three claims in a row on Your park, each sending a star to the ✦ hub on a different path:
# Level 3 flies straight (a gentle arc), Catch a bad actor flies two S turns (and gives a ✦: the count goes up as it
# lands), Plot 2 flies a loop. Then it starts over.
# ./gd demo res://tests/show_claim_star.gd
# Stills mid-flight: ./gd shot shots/TF7-a.png 2 res://tests/show_claim_star.gd  (b: 6, c: 10)

const CLAIMS := [["park_lv3", Vector2i(0, 0)], ["park_catch", Vector2i(2, 0)], ["park_plot2", Vector2i(0, 1)]]
const GAP := 4.0  # s from one claim to the next

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var m := ParkMap.new()
	m.money = 3000
	var sim := ParkSim.new(m, 1)
	var t := sim.tree
	t.opened.assign(["start", "park"])
	t.claimed.assign(ParkTree.DATA["start"].keys() + ["park_lv2", "park_shed2", "park_spec", "park_plot1", "park_guard"])
	t.points = 4
	t.caught = true
	var saved := t.state()
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child.call_deferred(screen)
	(func() -> void:
		screen.open("park")
		screen.scroll.step(5.0)
		while true:
			sim.tree = ParkTree.of(saved)
			sim.tree.caught = true
			screen._build("park")
			screen.map.center_on(Vector2.ZERO, false)
			await create_timer(1.0).timeout
			for c: Array in CLAIMS:
				screen.star_seed = seed_for(c[1])
				screen.claim(c[0])
				await create_timer(GAP).timeout).call_deferred()

## The first seed whose flight has (turns, loops) = want: the counts are the seed's first draws, whatever the points.
static func seed_for(want: Vector2i) -> int:
	for s in 1000:
		var f := StarPath.build(s, Vector2.ZERO, Vector2(100, 0), Rect2(-500, -500, 1000, 1000))
		if Vector2i(f["turns"], f["loops"]) == want:
			return s
	return 0
