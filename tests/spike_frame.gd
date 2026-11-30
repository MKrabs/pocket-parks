extends SceneTree
# Deliberately one long frame: a still scene that stalls 30 ms once (frame 60, inside the measured window). Mean stays
# low, worst goes over FRAME_WORST_MS (16). Lives outside the show_* glob; copied to tests/show_spike.gd, ./gd check fails.

class Stall extends Node:
	var n := 0
	func _process(_delta: float) -> void:
		n += 1
		if n == 60:
			OS.delay_msec(30)

func _init() -> void:
	root.add_child.call_deferred(Stall.new())
