extends SceneTree
# A claim whose new nodes land off screen (TF2): the tree is zoomed in on Your park's claimable "Level 3" node, the
# claim plays, the map zooms out and pans to show the shed it opens, then eases back. Loops every 6 s.
# ./gd demo res://tests/show_tree_follow.gd
# Stills: ./gd shot shots/TF2-before.png 1 res://tests/show_tree_follow.gd  (2 = widest, 5 = back)

const NODE := "park_lv3"

func _initialize() -> void:
	RenderingServer.set_default_clear_color(Palette.CREAM)
	var m := ParkMap.new()
	m.money = 3000
	var sim := ParkSim.new(m, 1)
	var t := sim.tree
	t.opened.assign(["start", "park", "zoo"])
	t.claimed.assign(ParkTree.DATA["start"].keys() + ["park_lv2", "park_shed2", "park_spec", "park_plot1", "park_types",
		"park_mood", "park_guard", "park_catch", "park_visit", "park_theme", "zoo_gate", "zoo_habitat", "zoo_species"])
	t.claimed.assign(t.claimed.filter(func(id: String) -> bool: return not ParkTree.node(id).is_empty()))
	t.points = 3
	var saved := t.state()
	var screen := TreeScreen.new()
	screen.sim = sim
	root.add_child.call_deferred(screen)
	(func() -> void:
		screen.open("park")
		screen.scroll.step(5.0)
		while true:
			sim.tree = ParkTree.of(saved)
			screen._build("park")
			screen.map.zoom = 1.8
			var away := Vector2.ZERO  # look away from the node's children, so they sit off screen
			for id: String in screen._pos:
				if NODE in ParkTree.node(id)["parents"]:
					away += screen._pos[NODE] - screen._pos[id]
			screen.map.center_on(screen._pos[NODE] + away.normalized() * 110.0, false)
			await create_timer(1.0).timeout
			screen.claim(NODE)
			await create_timer(5.0).timeout).call_deferred()
