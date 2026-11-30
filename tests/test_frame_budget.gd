extends SceneTree
# The frame meter behind ./gd check's draw budget sees lag: 8000 circles redrawn per frame (heavy_frame.gd) go over
# 4 ms, a still park stays well under.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func frame_ms(script: String) -> float:
	var out: Array = []
	OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", script,
		"--", "--budget"], out, true)
	for line: String in "\n".join(out).split("\n"):
		if line.begins_with("FRAME mean "):
			return line.split(" ")[2].to_float()
	return -1.0

func _init() -> void:
	var heavy := frame_ms("res://tests/heavy_frame.gd")
	var still := frame_ms("res://tests/show_park.gd")
	ok(heavy > 4.0, "heavy redraw over budget: %.2f ms" % heavy)
	ok(still >= 0.0 and still < 1.0, "still park under budget: %.2f ms" % still)
	done()
