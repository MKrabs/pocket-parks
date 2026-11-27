class_name FenceTiles
# Autotiling for habitat fences. Each cell's piece comes from its 4-neighbour mask (bit set = that neighbour is in the
# habitat); a full cell with a diagonal missing is an inner corner. The wall footprint inside each cell is cut so the
# pieces of neighbouring cells meet exactly: no overshoot, no overlap, one top cap. Pure, no nodes.

const N := 1  # -y
const E := 2  # +x
const S := 4  # +y
const W := 8  # -x
const BITS := {Vector2i(0, -1): N, Vector2i(1, 0): E, Vector2i(0, 1): S, Vector2i(-1, 0): W}
const PIECES := ["post", "end", "end", "outer_corner", "end", "corridor", "outer_corner", "edge",
	"end", "outer_corner", "corridor", "edge", "outer_corner", "edge", "edge", "face"]
const DIAGS := [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

static func mask(cs: Dictionary, c: Vector2i) -> int:
	var m := 0
	for d: Vector2i in BITS:
		if cs.has(c + d):
			m |= BITS[d]
	return m

## Diagonals of `c` where both sides are in the habitat but the corner cell is not: the wall turns inwards there.
static func inner(cs: Dictionary, c: Vector2i) -> Array:
	return DIAGS.filter(func(d: Vector2i) -> bool:
		return cs.has(c + Vector2i(d.x, 0)) and cs.has(c + Vector2i(0, d.y)) and not cs.has(c + d))

static func piece(cs: Dictionary, c: Vector2i) -> String:
	var m := mask(cs, c)
	return "inner_corner" if m == 15 and not inner(cs, c).is_empty() else PIECES[m]

## Wall footprint of cell `c`, `t` tiles thick, inset from the outline: [polygon in grid coords, front] pairs.
## Back pieces (-x, -y sides) sort behind what stands on the cell, front pieces (+x, +y, the +x+y corner) in front.
## Strips along x-facing sides run the full cell; y-facing ones stop where they meet them. Outer corners are rounded.
static func footprint(cs: Dictionary, c: Vector2i, t: float) -> Array:
	var m := mask(cs, c)
	var lo := Vector2(c) - Vector2(0.5, 0.5)
	var hi := lo + Vector2.ONE
	var out: Array = []
	for sx in [-1, 1]:  # W / E strips, full length
		if m & (W if sx < 0 else E) == 0:
			var x0: float = lo.x if sx < 0 else hi.x - t
			var r := Rect2(x0, lo.y, t, 1.0)
			out.append([_rounded(r, sx, m & N == 0, m & S == 0, t), sx > 0])
	for sy in [-1, 1]:  # N / S strips, between the W / E ones
		if m & (N if sy < 0 else S) == 0:
			var x0 := lo.x + (t if m & W == 0 else 0.0)
			var x1 := hi.x - (t if m & E == 0 else 0.0)
			out.append([_rect(Rect2(x0, lo.y if sy < 0 else hi.y - t, x1 - x0, t)), sy > 0])
	for d: Vector2i in inner(cs, c):
		var q := Vector2(lo.x if d.x < 0 else hi.x - t, lo.y if d.y < 0 else hi.y - t)
		out.append([_rect(Rect2(q, Vector2(t, t))), d == Vector2i(1, 1)])
	return out

## Fence posts of cell `c`: the start of each of its outline sides, walking round the cell, so every outline corner
## gets exactly one post. [point, front] pairs.
static func posts(cs: Dictionary, c: Vector2i) -> Array:
	var out: Array = []
	for d: Vector2i in BITS:
		if not cs.has(c + d):
			out.append([Vector2(c) + Vector2(d) * 0.5 + Vector2(-d.y, d.x) * 0.5, d.x + d.y > 0])
	return out

static func _rect(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])

## A W/E strip (`t` wide) with its outer corners rounded where the N / S side is open too. Clockwise like _rect.
static func _rounded(r: Rect2, sx: int, top: bool, bottom: bool, t: float) -> PackedVector2Array:
	var ox: float = r.position.x if sx < 0 else r.end.x  # outer edge
	var ix: float = r.end.x if sx < 0 else r.position.x
	var pts := PackedVector2Array()
	for k in 2:
		var y: float = r.position.y if k == 0 else r.end.y
		var dy := t if k == 0 else -t
		var ends := [Vector2(ix, y), Vector2(ox, y)] if k == 0 else [Vector2(ox, y), Vector2(ix, y)]
		if not (top if k == 0 else bottom):
			pts.append_array(PackedVector2Array(ends))
			continue
		var ctr := Vector2(ix, y + dy)
		var p0: Vector2 = ends[0] if k == 0 else Vector2(ox, y + dy)
		var p1: Vector2 = Vector2(ox, y + dy) if k == 0 else ends[1]
		for i in 7:
			pts.append(ctr + Vector2.from_angle(lerp_angle((p0 - ctr).angle(), (p1 - ctr).angle(), i / 6.0)) * t)
	if sx < 0:
		pts.reverse()
	return pts
