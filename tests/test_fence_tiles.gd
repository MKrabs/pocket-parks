extends SceneTree
# FenceTiles: the mask → piece table for a rectangle, an L and a U, and wall footprints that tile the outline band
# exactly (every point near the outline covered once, nothing covered twice), and one post per outline corner.
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

const ABBR := {"face": "F", "edge": "E", "outer_corner": "O", "inner_corner": "I", "corridor": "C", "end": "D", "post": "P"}

## Cells from a picture: any letter is a cell, "." is not.
func cells_of(rows: Array) -> Dictionary:
	var cs := {}
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".":
				cs[Vector2i(x, y)] = true
	return cs

func check_table(name: String, rows: Array) -> void:
	var cs := cells_of(rows)
	for c: Vector2i in cs:
		var got: String = ABBR[FenceTiles.piece(cs, c)]
		ok(got == rows[c.y][c.x], "%s %s: %s, want %s" % [name, c, got, rows[c.y][c.x]])

func check_band(name: String, rows: Array, t: float) -> void:
	var cs := cells_of(rows)
	var polys: Array = []
	for c: Vector2i in cs:
		for p: Array in FenceTiles.footprint(cs, c, t):
			polys.append(p[0])
			ok(Geometry2D.is_polygon_clockwise(p[0]) == Geometry2D.is_polygon_clockwise(Squircle.points(Vector2.ZERO, Vector2.ONE)),"%s %s: footprint winds like Squircle (clockwise on screen)" % [name, c])
	var bad_over := 0
	var bad_gap := 0
	for c: Vector2i in cs:
		for i in 20:
			for j in 20:
				var p := Vector2(c) + Vector2(-0.5 + (i + 0.5) / 20.0, -0.5 + (j + 0.5) / 20.0)
				var n := polys.filter(func(q: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, q)).size()
				if n > 1:
					bad_over += 1
				var f := p - Vector2(c)  # -0.5..0.5 inside the cell
				var near := false
				var rounded := false
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
					if cs.has(c + d):
						continue
					var gap_x := 0.5 - f.x * d.x if d.x != 0 else 0.0
					var gap_y := 0.5 - f.y * d.y if d.y != 0 else 0.0
					if maxf(gap_x, gap_y) < t:
						near = true
				for sx in [-1, 1]:
					for sy in [-1, 1]:
						if not cs.has(c + Vector2i(sx, 0)) and not cs.has(c + Vector2i(0, sy)) and 0.5 - f.x * sx < t and 0.5 - f.y * sy < t:
							rounded = true
				if near and not rounded and n != 1:
					bad_gap += 1
	ok(bad_over == 0, "%s: footprints overlap at %d samples" % [name, bad_over])
	ok(bad_gap == 0, "%s: band not covered at %d samples" % [name, bad_gap])
	var seen := {}
	var dup := 0
	for c: Vector2i in cs:
		for q: Array in FenceTiles.posts(cs, c):
			if seen.has(q[0]):
				dup += 1
			seen[q[0]] = true
	ok(dup == 0, "%s: a post twice on one corner" % name)

func _init() -> void:
	var rect := ["OEEO", "EFFE", "OEEO"]
	var ell := ["OEEO", "EIEO", "EE..", "OO.."]
	var u := ["D.D", "C.C", "OCO"]
	check_table("rectangle", rect)
	check_table("L", ell)
	check_table("U", u)
	for t in [0.1, 0.18]:
		check_band("rectangle", rect, t)
		check_band("L", ell, t)
		check_band("U", u, t)
	var single := cells_of(["P"])
	ok(FenceTiles.posts(single, Vector2i.ZERO).size() == 4, "a lone cell has four posts")
	ok(FenceTiles.footprint(cells_of(["F"]), Vector2i.ZERO, 0.1).size() == 4, "a lone cell is walled on all four sides")
	done()
