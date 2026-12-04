extends SceneTree
# A stalled site's link into a closed chapter (TF5): a run-down park, a Fountain placed with no Water builder. Its card
# opens; after 1.5 s the demo clicks "Requires [icon] Specialties" (a real press and release). The tree opens on Your
# park, not open yet: greyed, read-only, on the Specialties card with a "Claim first" row showing Open the park tree.
# Every 4 s it closes and clicks again.
# ./gd demo res://tests/show_card_link.gd
# Still: ./gd shot shots/TF5.png 4 res://tests/show_card_link.gd

const FOUNTAIN := Vector2i(12, 13)

func _initialize() -> void:
	var main: Node2D = load("res://main.gd").new()
	main.run_down = true
	main.bots = false
	root.add_child.call_deferred(main)
	await main.ready
	main.sim.money = 5000
	main.zoo.selected = "fountain"
	main.zoo.on_click(FOUNTAIN)
	main.zoo.selected = ""
	while true:
		main.card.show_building(FOUNTAIN)
		await create_timer(1.5).timeout
		var at: Vector2 = root.get_final_transform() * main.card.link.get_global_rect().get_center()
		for down: bool in [true, false]:
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = down
			e.position = at
			e.global_position = at
			root.push_input(e)
			await process_frame
		await create_timer(4.0).timeout
		main.tree_screen.close()
		await create_timer(1.0).timeout
