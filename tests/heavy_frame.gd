extends SceneTree
# Deliberately too heavy: 8000 circles redrawn every frame. ./gd check must fail on it, so it lives outside the
# show_* glob. ./gd frame res://tests/heavy_frame.gd prints ~11 ms; copied to tests/show_heavy.gd, ./gd check fails.

class Stars extends Node2D:
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		for i in 8000:
			draw_circle(Vector2(i % 160 * 8, i / 160 * 14), 3.0, Palette.GRASS)

func _init() -> void:
	root.add_child.call_deferred(Stars.new())
