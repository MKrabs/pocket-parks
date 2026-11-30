extends SceneTree
# TreeLayout: rings, fixed radial positions, minimum gap, "all of" between parents, onion order.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

# 30 nodes: 5 roots (a..e), 2 "all of" nodes (x1, x2), one cross-chapter parent (ignored).
static func graph() -> Dictionary:
	var p := {
		"a": [], "b": [], "c": [], "d": [], "e": ["other_chapter"],
		"a1": ["a"], "a2": ["a"], "a11": ["a1"], "a12": ["a1"], "a21": ["a2"], "a111": ["a11"],
		"b1": ["b"], "b2": ["b"], "b3": ["b"], "b11": ["b1"], "b12": ["b11"],
		"c1": ["c"], "c2": ["c1"], "c3": ["c2"], "c4": ["c3"], "c5": ["c4"],
		"d1": ["d"], "d2": ["d"], "d11": ["d1"],
		"e1": ["e"], "e2": ["e1"], "e3": ["e2"],
		"x1": ["b1", "a12"], "x2": ["c2", "d1"], "x11": ["x1"],
	}
	var g := {}
	for id in p:
		g[id] = {"parents": p[id], "kind": "buy"}
	return g

func _init() -> void:
	var g := graph()
	ok(g.size() == 30, "30 nodes")
	var r := TreeLayout.rings(g)
	ok(r["a"] == 1 and r["e"] == 1, "roots are ring 1 (cross-chapter parents ignored)")
	ok(r["a111"] == 4 and r["c5"] == 6, "depth = 1 + parent depth")
	ok(r["x1"] == 4 and r["x2"] == 4 and r["x11"] == 5, "all-of depth = 1 + max of parents")

	var gap := 140.0
	var pos := TreeLayout.place(g, gap)
	ok(pos == TreeLayout.place(graph(), gap), "same graph, same positions")
	var g2 := {}  # same graph, keys inserted in reverse order
	var keys := g.keys()
	keys.reverse()
	for k in keys:
		g2[k] = g[k]
	ok(pos == TreeLayout.place(g2, gap), "insertion order doesn't matter")
	for id in g:
		ok(absf(pos[id].length() - r[id] * gap) < 0.01, "%s sits on ring %d" % [id, r[id]])
	var ids := g.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var dist: float = pos[ids[i]].distance_to(pos[ids[j]])
			ok(dist >= TreeLayout.MIN_GAP - 0.01, "%s and %s %.1f apart" % [ids[i], ids[j], dist])
	for x in [["x1", "b1", "a12"], ["x2", "c2", "d1"]]:
		var ax: float = pos[x[0]].angle()
		var lo: float = pos[x[1]].angle()
		var span := angle_difference(lo, pos[x[2]].angle())
		var t := angle_difference(lo, ax) / span
		ok(t > 0.0 and t < 1.0, "%s between its parents' angles (t=%.2f)" % [x[0], t])
	ok(absf(angle_difference(pos["a1"].angle(), pos["a11"].angle())) < 0.6, "a child stays near its parent's angle")

	var out := TreeLayout.onion(g, true)
	ok(out.size() == 6 and out[0] == ["a", "b", "c", "d", "e"], "outward: centre ring first, sorted")
	ok(out[5] == ["c5"], "outward: far ring last")
	var inn := TreeLayout.onion(g, false)
	ok(inn[0] == ["c5"] and inn[5] == out[0], "inward: far ring first")

	# Crowded ring: 12 children of one root get spread to the minimum gap.
	var crowd := {"r": {"parents": []}}
	for i in 12:
		crowd["k%02d" % i] = {"parents": ["r"]}
	var cp := TreeLayout.place(crowd)
	for i in 12:
		for j in range(i + 1, 12):
			ok(cp["k%02d" % i].distance_to(cp["k%02d" % j]) >= TreeLayout.MIN_GAP - 0.01, "crowded ring keeps the gap")
	ok(TreeLayout.place({}).is_empty(), "empty graph")
	done()
