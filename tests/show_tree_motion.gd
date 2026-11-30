extends SceneTree
# Demo of the park tree's motion (TreeMotion), looping on the real StarMap:
# claim the glowing node → it pops and a ✦ flies to the hub → sparks burn along its two fuses → both locks pop their
# shackles, drop and fade, the children open → their new lines draw in → chapter switch: rings fade out from the outside
# in, the chapter comes back in from the centre out. Then again.
# ./gd shot shots/TREE11.png 2 res://tests/show_tree_motion.gd   (claim at 1-3.5 s, switch at 4.5-6 s)

const IDLE := 1.0  # s before the claim
const HOLD := 1.0  # s after the claim before the switch
const GRAPH := {  # id: [parents, kind, state, icon, badge, needs]
	"a": [[], "do", "claimable", "heart", "", 2],
	"b": [[], "buy", "claimed", "level_up", "building", 0],
	"e": [["b"], "buy", "open", "shed", "plus", 2],
	"c": [["a"], "buy", "locked", "plot", "plus", 1],
	"d": [["a"], "do", "locked", "hammer", "", 3],
	"f": [["c"], "buy", "hidden", "coin", "", 1],
	"g": [["c"], "buy", "hidden", "paw", "2", 1],
	"h": [["d"], "do", "hidden", "shield", "", 2],
}

class Dot extends Node2D:  # one tree node; redraws itself only while claimable
	var kind: String
	var state: String
	var icon: String
	var badge: String
	var needs: int
	var lock := true
	var t := 0.0

	func _process(delta: float) -> void:
		if state == "claimable":
			t += delta
			queue_redraw()

	func set_look(s: String, show_lock := true) -> void:
		if s != state or show_lock != lock:
			state = s
			lock = show_lock
			queue_redraw()

	func _draw() -> void:
		var done := needs if state == "claimable" else (1 if state == "open" else 0)
		TreeNodeView.draw_node(self, Vector2.ZERO, kind, state, icon, badge, done, needs, t, lock)

class Line extends Node2D:  # mode: "", lit, fuse, burn (spark at k), reveal (drawing in to k)
	var a: Vector2
	var b: Vector2
	var mode := ""
	var k := 0.0

	func show_as(m: String, at := 0.0) -> void:
		if m != mode or at != k:
			mode = m
			k = at
			queue_redraw()

	func _draw() -> void:
		match mode:
			"lit", "fuse":
				TreeNodeView.draw_edge(self, a, b, mode == "lit")
			"burn":
				TreeMotion.draw_burning(self, a, b, k)
			"reveal":
				if k > 0.0:
					TreeNodeView.draw_edge(self, a, a.lerp(b, k), false)

class Lock extends Node2D:
	var pose := Vector3(0, 0, 1)
	func _draw() -> void:
		TreeNodeView.draw_lock(self, Vector2(0, pose.y), pose.x, pose.z)

class Glyph extends Node2D:  # the hub ✦, or a ✦ flying to it
	var s := 12.0
	func _draw() -> void:
		if s > 20.0:
			draw_circle(Vector2.ZERO, s * 1.4, Color(Palette.BUTTER, 0.12), true, -1.0, true)
		TreeNodeView.draw_icon(self, "point", Vector2.ZERO, s, Palette.BUTTER)

class Caption extends Node2D:
	var text := "":
		set(v):
			if v != text:
				text = v
				queue_redraw()
	func _draw() -> void:
		draw_string(Palette.FONT, Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(Palette.STAR, 0.75))

class Demo extends Node2D:
	var pos: Dictionary = {}
	var depth: Dictionary = {}
	var dots := {}
	var lines := {}  # child id -> Line from its parent (or from the hub)
	var locks := {}
	var fired := {}
	var caption := Caption.new()
	var layer := Node2D.new()  # everything that belongs to the chapter (the hub stays put)
	var time := 0.0
	var rings := 0

	func _ready() -> void:
		var g := {}
		for id in GRAPH:
			g[id] = {"parents": GRAPH[id][0]}
		pos = TreeLayout.place(g, 105.0)
		depth = TreeLayout.rings(g)
		rings = TreeLayout.onion(g, true).size()
		var hub := Glyph.new()
		hub.s = 26.0
		add_child(layer)
		add_child(hub)
		caption.position = Vector2(-600, -320)
		add_child(caption)
		_build()

	func _build() -> void:
		for n in layer.get_children():
			n.free()
		fired.clear()
		locks.clear()
		for id in GRAPH:
			var row: Array = GRAPH[id]
			var l := Line.new()
			l.a = pos[row[0][0]] if row[0].size() > 0 else Vector2.ZERO
			l.b = pos[id]
			var parent_state: String = GRAPH[row[0][0]][2] if row[0].size() > 0 else "claimed"
			l.show_as("" if row[2] == "hidden" else ("lit" if parent_state == "claimed" else "fuse"))
			layer.add_child(l)
			lines[id] = l
		for id in GRAPH:
			var row: Array = GRAPH[id]
			var d := Dot.new()
			d.kind = row[1]
			d.state = row[2]
			d.icon = row[3]
			d.badge = row[4]
			d.needs = row[5]
			d.position = pos[id]
			layer.add_child(d)
			dots[id] = d

	func _once(key: String) -> bool:
		if fired.has(key):
			return false
		fired[key] = true
		return true

	func _process(delta: float) -> void:
		time += delta
		var claim_end := IDLE + TreeMotion.CLAIM_END + HOLD
		var half := TreeMotion.onion_time(rings)
		if time < IDLE:
			caption.text = "claimable: one node glows"
		elif time < claim_end:
			caption.text = "claim → fuse → lock breaks → lines draw in"
			_claim(time - IDLE)
		elif time < claim_end + half:
			caption.text = "chapter switch: out, ring by ring"
			_onion(time - claim_end, false)
		elif time < claim_end + 2.0 * half:
			if _once("swap"):
				_build()
			caption.text = "chapter switch: in, from the centre"
			_onion(time - claim_end - half, true)
		elif time > claim_end + 2.0 * half + HOLD:
			time = 0.0
			fired.clear()

	func _claim(t: float) -> void:
		if _once("pop"):
			dots["a"].set_look("claimed")
			Motion.bounce(dots["a"], TreeMotion.CLAIM_POP)
			var star := Glyph.new()
			star.position = pos["a"]
			layer.add_child(star)
			Motion.fly_to(star, Vector2.ZERO, func() -> void: Motion.vanish(star))
		for id in ["c", "d"]:
			lines[id].show_as("burn", TreeMotion.fuse(t))
			if t < TreeMotion.LOCK_AT:
				continue
			var dot: Dot = dots[id]
			if _once("lock " + id):
				var lk := Lock.new()
				lk.position = pos[id] + Vector2(0, TreeNodeView.rim(dot.kind, PI / 2))
				layer.add_child(lk)
				locks[id] = lk
			locks[id].pose = TreeMotion.lock_pose(t)
			locks[id].queue_redraw()
			if TreeMotion.opened(t):
				dot.set_look("open")
				if _once("open " + id):
					Motion.bounce(dot)
			else:
				dot.set_look("locked", false)
		if t < TreeMotion.REVEAL_AT:
			return
		var k := TreeMotion.reveal(t)
		for id in ["f", "g", "h"]:
			lines[id].show_as("reveal" if k < 1.0 else "fuse", k)
			if k >= 1.0 and _once("lit " + id):
				dots[id].set_look("locked")
				Motion.bounce(dots[id])

	func _onion(t: float, coming_in: bool) -> void:
		for id in GRAPH:
			var order: int = depth[id] - 1 if coming_in else rings - depth[id]
			var a := TreeMotion.onion_alpha(order, t, coming_in)
			dots[id].modulate.a = a
			lines[id].modulate.a = a

func _initialize() -> void:
	var map := StarMap.new()
	map.bounds = Rect2(-640, -360, 1280, 720)
	map.next_constellation = 1e9
	map.content.add_child(Demo.new())
	root.add_child.call_deferred(map)
