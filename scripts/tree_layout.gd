class_name TreeLayout
# Fixed radial layout of one chapter's node graph: ring = depth from the ✦ hub at (0, 0), roots split the circle into
# sectors weighted by subtree size, an "all of" node sits at the mean angle of its parents. Pure and deterministic.
# nodes: id -> {parents: Array[String]} (extra keys ignored; parents outside `nodes` are cross-chapter and ignored).

const MIN_GAP := 64.0  # px between two nodes on one ring (straight-line distance)

static func _parents(nodes: Dictionary, id: String) -> Array:
	var out: Array = []
	for p in nodes[id].get("parents", []):
		if nodes.has(p):
			out.append(p)
	out.sort()
	return out

static func rings(nodes: Dictionary) -> Dictionary:
	var depth := {}
	for id in nodes:
		_depth(nodes, id, depth)
	return depth

static func _depth(nodes: Dictionary, id: String, depth: Dictionary) -> int:
	if depth.has(id):
		return depth[id]
	depth[id] = 1  # ponytail: a cycle would just stop here at 1; the tree data has none
	var d := 1
	for p in _parents(nodes, id):
		d = maxi(d, 1 + _depth(nodes, p, depth))
	depth[id] = d
	return d

static func onion(nodes: Dictionary, outward: bool) -> Array:
	var depth := rings(nodes)
	var out: Array = []
	var ids := nodes.keys()
	ids.sort()
	for id in ids:
		while out.size() < depth[id]:
			out.append([])
		out[depth[id] - 1].append(id)
	if not outward:
		out.reverse()
	return out

static func place(nodes: Dictionary, ring_gap := 140.0) -> Dictionary:
	var depth := rings(nodes)
	# Sector tree: each node hangs off its deepest parent (ties: smallest id), which is always on the ring before it.
	var kids := {}
	for id in nodes:
		kids[id] = []
	var by_ring := onion(nodes, true)
	for ring in by_ring:
		for id in ring:
			var ps := _parents(nodes, id)
			if ps.is_empty():
				continue
			var tp: String = ps[0]
			for p in ps:
				if depth[p] > depth[tp]:
					tp = p
			kids[tp].append(id)
	var size := {}
	for i in range(by_ring.size() - 1, -1, -1):
		for id in by_ring[i]:
			var s := 1
			for k in kids[id]:
				s += size[k]
			size[id] = s
	var angle := {}
	var width := {}
	# Ring 1: roots share the whole circle, starting at the top.
	var total := 0
	for id in by_ring[0] if by_ring.size() > 0 else []:
		total += size[id]
	var a := -PI / 2.0
	for id in by_ring[0] if by_ring.size() > 0 else []:
		width[id] = TAU * size[id] / total
		angle[id] = a + width[id] / 2.0
		a += width[id]
	for i in by_ring.size():
		if i > 0:
			for id in by_ring[i]:
				var ps := _parents(nodes, id)
				if ps.size() > 1:  # "all of": circular mean of its parents
					var v := Vector2.ZERO
					for p in ps:
						v += Vector2.from_angle(angle[p])
					angle[id] = v.angle()
		_spread(by_ring[i], angle, (i + 1) * ring_gap)
		# Hand each node's sector, centred on where it ended up, to its children.
		for id in by_ring[i]:
			var start: float = angle[id] - width[id] / 2.0
			for k in kids[id]:
				width[k] = width[id] * size[k] / (size[id] - 1)
				angle[k] = start + width[k] / 2.0
				start += width[k]
	var pos := {}
	for id in nodes:
		pos[id] = Vector2.from_angle(angle[id]) * depth[id] * ring_gap
	return pos

# Push nodes on one ring apart until neighbours are at least MIN_GAP apart, moving them as little as possible:
# cut the circle at its widest gap, then merge clusters that overlap (pool adjacent violators).
static func _spread(ids: Array, angle: Dictionary, radius: float) -> void:
	var n := ids.size()
	if n < 2:
		return
	var d := minf(2.0 * asin(minf(1.0, MIN_GAP / (2.0 * radius))), TAU / n)
	var order := ids.duplicate()
	for id in order:
		angle[id] = fposmod(angle[id], TAU)
	order.sort_custom(func(x, y): return angle[x] < angle[y] or (angle[x] == angle[y] and x < y))
	var cut := 0
	var widest: float = angle[order[0]] + TAU - angle[order[n - 1]]
	for j in range(1, n):
		var g: float = angle[order[j]] - angle[order[j - 1]]
		if g > widest:
			widest = g
			cut = j
	var seq: Array = []
	var want: Array = []
	for j in n:
		var id = order[(cut + j) % n]
		seq.append(id)
		want.append(angle[id] + (TAU if cut + j >= n else 0.0))
	var clusters: Array = []  # [first index, count, sum of (want - local offset)]
	for j in n:
		var c := [j, 1, want[j]]
		while not clusters.is_empty():
			var p: Array = clusters[-1]
			if p[2] / p[1] + p[1] * d <= c[2] / c[1]:
				break
			clusters.pop_back()
			c = [p[0], p[1] + c[1], p[2] + c[2] - c[1] * p[1] * d]
		clusters.append(c)
	var first: float = clusters[0][2] / clusters[0][1]
	var last_c: Array = clusters[-1]
	if last_c[2] / last_c[1] + (last_c[1] - 1) * d + d > first + TAU:  # wraps into the first: one even cluster
		var s := 0.0
		for j in n:
			s += want[j] - j * d
		clusters = [[0, n, s]]
	for c in clusters:
		var start: float = c[2] / c[1]
		for j in c[1]:
			angle[seq[c[0] + j]] = start + j * d
