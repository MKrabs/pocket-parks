extends SceneTree
# Benchmark (not a test, so ./gd check skips it): a busy park, timed per system.
# $GODOT --headless --path . -s res://tests/bench_frame.gd
# Each script's _process is called by hand and timed; draws are timed from the `draw` signal of every canvas item
# (the gap since the previous one), credited to the nearest node with a script (Labels count for their Hud).

const WARM := 30  # frames before measuring
const FRAMES := 300
const DT := 1.0 / 60.0

var main: Node2D
var _frame := 0
var _proc: Array = []
var _p_us: Dictionary = {}  # system -> µs in _process, summed
var _d_us: Dictionary = {}  # system -> µs drawing, summed
var _d_n: Dictionary = {}   # system -> redraws, summed
var _p_max: Dictionary = {}  # system -> worst frame's µs in _process
var _mark := 0
var _last := 0
var _frame_us := 0

func _initialize() -> void:
	main = load("res://main.gd").new()
	main.bots = false
	main.zoo.map.tree = ParkTree.new()
	main.zoo.map.tree.claimed.assign(ParkTree.nodes().keys())  # every plot and fence open
	root.add_child.call_deferred(main)

func _busy() -> void:
	var m: ParkMap = main.zoo.map
	m.money = 1 << 30
	for i in 6:
		for p: Vector2i in [Vector2i(0, 2), Vector2i(4, 2), Vector2i(2, 0), Vector2i(2, 4), Vector2i(0, 1), Vector2i(4, 1)]:
			m.buy(p)
	for x in range(0, 20):
		m.place("path", Vector2i(x, 11))
	for y in range(0, 20):
		m.place("path", Vector2i(10, y))
	for s: Array in [["hotdog_stand", Vector2i(2, 12)], ["snack_stand", Vector2i(17, 12)], ["fountain", Vector2i(11, 2)],
			["pond", Vector2i(11, 17)], ["tree", Vector2i(9, 3)], ["tree", Vector2i(9, 17)], ["tree", Vector2i(18, 10)]]:
		m.place(s[0], s[1])
	for h: Array in [["habitat", Rect2i(0, 8, 4, 3), "red_panda"], ["habitat_glass", Rect2i(16, 8, 4, 3), "capybara"],
			["habitat_wall", Rect2i(11, 12, 3, 3), "klipspringer"], ["habitat_net", Rect2i(7, 15, 3, 3), "puffin"]]:
		var o := m.paint(h[0], h[1])
		for i in 3:
			m.buy_animal(o, h[2])
	main.sim.load_map(m)
	main.sim.money = 1 << 20
	main.zoo.rebuild()
	for i in 60:
		main.sim.send("guest", "Mia")
	for k in ["janitor", "guard"]:
		main.sim.hire(k)
	for i in 400:
		main.sim.step()

func _name(n: Node) -> String:
	while n and n != main and n.get_script() == null:
		n = n.get_parent()
	if n == null or n == main:
		return "Main"
	var s: Script = n.get_script()
	return s.get_global_name() if s.get_global_name() != "" else s.resource_path.get_file()

func _hook(n: Node) -> void:
	if n != main and n.get_script() and n.has_method("_process") and not n in _proc:
		n.set_process(false)
		_proc.append(n)
	if n is CanvasItem and not n.draw.is_connected(_drew):
		n.draw.connect(_drew.bind(_name(n)))
	for c in n.get_children():
		_hook(c)

func _drew(sys: String) -> void:
	var t := Time.get_ticks_usec()
	if _frame > WARM:
		_d_us[sys] = _d_us.get(sys, 0) + t - _mark
		_d_n[sys] = _d_n.get(sys, 0) + 1
	_mark = t

func _process(_delta: float) -> bool:
	if not main.is_node_ready():
		return false
	var now := Time.get_ticks_usec()
	if _frame == 0:
		_busy()
	elif _frame > WARM:
		_frame_us += now - _last
	_last = now
	_frame += 1
	main.set_process(false)
	_hook(main)  # new nodes (rebuilds, bubbles) join as they appear
	_proc = _proc.filter(func(n: Variant) -> bool: return is_instance_valid(n) and (n as Node).is_inside_tree())
	_frame_us -= Time.get_ticks_usec() - now  # the bench's own bookkeeping isn't the game's
	var this := {}
	for n in [main] + _proc:
		var t := Time.get_ticks_usec()
		n._process(DT)
		var sys := "Main (sim steps)" if n == main else _name(n)
		this[sys] = this.get(sys, 0) + Time.get_ticks_usec() - t
	if _frame > WARM:
		for sys: String in this:
			_p_us[sys] = _p_us.get(sys, 0) + this[sys]
			_p_max[sys] = maxi(_p_max.get(sys, 0), this[sys])
	_mark = Time.get_ticks_usec()
	if _frame == WARM + FRAMES + 1:
		_report()
		return true
	return false

func _report() -> void:
	var t := Time.get_ticks_usec()
	for i in 100:
		main.sim.step()
	var step_us := (Time.get_ticks_usec() - t) / 100.0
	t = Time.get_ticks_usec()
	for i in 10:
		main.sim._charm.clear()  # what a litter drop or a wreck costs: every path's charm again
		main.sim.charm(Vector2i(10, 11))
	var charm_us := (Time.get_ticks_usec() - t) / 10.0
	print("busy park: %d buildings, %d guests, %d staff, %d litter" % [main.zoo.map.buildings.size(), main.sim.guests.size(),
		main.sim.staff.size(), main.sim.litter.size()])
	print("sim step: %.3f ms   (%d steps/s at TPS %d)" % [step_us / 1000.0, ParkSim.TPS, ParkSim.TPS])
	print("charm rebuild (all paths): %.3f ms" % (charm_us / 1000.0))
	print("ms per frame, mean over %d frames:" % FRAMES)
	print("  %-22s %9s %9s %9s %9s" % ["system", "_process", "worst", "_draw", "redraws"])
	var keys := {}
	keys.merge(_p_us)
	keys.merge(_d_us)
	var rows := keys.keys()
	rows.sort_custom(func(a: String, b: String) -> bool: return _p_us.get(a, 0) + _d_us.get(a, 0) > _p_us.get(b, 0) + _d_us.get(b, 0))
	var sp := 0.0
	var sd := 0.0
	for k: String in rows:
		var p: float = _p_us.get(k, 0) / 1000.0 / FRAMES
		var d: float = _d_us.get(k, 0) / 1000.0 / FRAMES
		sp += p
		sd += d
		print("  %-22s %9.3f %9.3f %9.3f %9.1f" % [k, p, _p_max.get(k, 0) / 1000.0, d, _d_n.get(k, 0) / float(FRAMES)])
	print("  %-22s %9.3f %9s %9.3f" % ["total", sp, "", sd])
	print("whole frame (wall): %.3f ms" % (_frame_us / 1000.0 / FRAMES))
