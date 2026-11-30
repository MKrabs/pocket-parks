extends SceneTree
# Janitors split the litter: no two clean the same spot, they spread over the park, and more janitors clean faster.

var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

## A 12x12 paved plaza behind a gate, every tile littered, no guests. Returns the sim after hiring `n` janitors.
static func plaza(n: int) -> ParkSim:
	var m := ParkMap.new()
	m.money = 1 << 30
	m.place("zoo_gate", Vector2i(0, 7))
	for x in range(1, 13):
		for y in range(1, 13):
			m.place("path", Vector2i(x, y))
	var sim := ParkSim.new(m, 3)
	sim._appeal = 0.0
	sim.money = 1 << 20
	for i in n:
		sim.hire("janitor")
	for x in range(1, 13):
		for y in range(1, 13):
			sim.litter[Vector2i(x, y)] = true
	return sim

func _init() -> void:
	var left := {}
	for n in [1, 4, 10]:
		var sim := plaza(n)
		var shared := false
		for t in 60 * ParkSim.TPS:
			sim.step()
			var working := {}
			for s in sim.staff:
				if s.get("work", 0) > 0:
					shared = shared or working.has(s["cell"])
					working[s["cell"]] = true
		left[n] = sim.litter.size()
		ok(not shared, "%d janitors: never two on one spot" % n)
		if n == 10:
			var cells := {}
			for s in sim.staff:
				cells[s["cell"]] = true
			ok(cells.size() >= 9, "10 janitors stand on %d different tiles after a minute" % cells.size())
	print("litter left after 60 s (of 144): ", left)
	ok(left[1] > left[4] and left[4] > left[10], "more janitors, less litter: %s" % left)
	ok(left[10] * 3 < left[1], "10 janitors clean far more than 1: %s" % left)
	done()
