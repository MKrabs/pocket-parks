extends SceneTree
# The frame meter behind ./gd check's draw budget sees lag: 8000 circles redrawn per frame (heavy_frame.gd) go over
# the 4 ms mean, one 30 ms stall (spike_frame.gd) goes over the 16 ms worst with a low mean, a still park stays under both.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func frame_ms(script: String) -> Vector2:  # (mean, worst); (-1, -1) if nothing measured
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", script,
		"--", "--budget"], out, true)
	for line: String in "\n".join(out).split("\n"):
		if line.begins_with("FRAME mean "):
			var f := line.split(" ")
			return Vector2(f[2].to_float(), f[4].to_float())
	return Vector2(-1, -1)

func _init() -> void:
	var heavy := frame_ms("res://tests/heavy_frame.gd")
	var spike := frame_ms("res://tests/spike_frame.gd")
	var still := frame_ms("res://tests/show_park.gd")
	ok(heavy.x > 4.0, "heavy redraw: mean over 4 ms: %.2f" % heavy.x)
	ok(spike.x >= 0.0 and spike.x < 4.0, "one stall: mean stays under 4 ms: %.2f" % spike.x)
	ok(spike.y > 16.0, "one stall: worst over 16 ms: %.2f" % spike.y)
	ok(still.x >= 0.0 and still.x < 1.0, "still park: mean under budget: %.2f ms" % still.x)
	ok(still.y >= 0.0 and still.y < 16.0, "still park: worst under 16 ms: %.2f" % still.y)
	done()
