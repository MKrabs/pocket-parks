class_name HabitatView
extends BuildingView
# Draws a painted habitat (ParkMap.habitats): a ground-coloured floor and its fence along the outline, in the fence's
# style: wood rails, glass panels, a stone wall, a low hedge round a picnic lawn (festival), or a low net footing under
# a dome (one per rectangle of the habitat, joined). Fence pieces come from FenceTiles (autotiled per cell).
# ZooView splits a habitat into layers so everything sorts per cell: one "floor" under everything, then per cell a
# "back" piece (its -x/-y sides, behind what stands on the cell), a "front" piece (its +x/+y sides, in front of it)
# and, for nets, a "dome" piece (the shell above the cell). The preview draws "all".

var cells: Array = []  # every cell of the habitat (or of the painted rectangle)
var cell := GridView.NONE  # layers "back", "front", "dome": draw only this cell's piece
var layer := "all"  # "floor", "back", "front", "dome" or "all"
var fence := "fence"  # style: fence, glass, net, wall, hedge

# Tuning (px heights, tiles widths):
const RAIL_H := 12.0
const GLASS_H := 22.0
const WALL_H := 16.0
const WALL_BASE := 3.0  # darker footing course under the wall
const WALL_T := 0.18
const GLASS_T := 0.1
const NET_FOOT := 4.0
const HEDGE_H := 7.0
const HEDGE_T := 0.16
const GLASS_ALPHA_ := 0.35
const DOME_STEPS := 6  # shell triangles per cell side

var _set := {}  # cells as a set, for FenceTiles
var _rects: Array[Rect2i] = []  # the habitat's rectangles (one dome each)

static func of(id: String, cs: Array, origin_: Vector2i, layer_: String) -> HabitatView:
	var v := HabitatView.new(id)
	v.cells = cs
	v.origin = origin_
	v.layer = layer_
	v.fence = Buildings.get_def(id)["habitat"]
	for c: Vector2i in cs:
		v._set[c] = true
	return v

## Local screen point of grid point `p` (node sits on the origin cell's centre).
func _at(p: Vector2) -> Vector2:
	return IsoGrid.project(p - Vector2(origin))

func _draw() -> void:
	if layer in ["floor", "all"]:
		var t: float = {"wall": WALL_T, "hedge": HEDGE_T, "glass": GLASS_T}.get(fence, 0.0)
		for c: Vector2i in cells:
			var pts := PackedVector2Array()
			for s: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
				var ox := not _set.has(c + Vector2i(s.x, 0))
				var oy := not _set.has(c + Vector2i(0, s.y))
				# a hair over half a tile inside, so neighbouring cells leave no seam; exactly half on the outline
				var k := Vector2(0.5 if ox else 0.51, 0.5 if oy else 0.51) * Vector2(s)
				if ox and oy and t > 0.0:  # under a rounded wall corner: round the floor the same way
					var ctr := Vector2(c) + Vector2(s) * (0.5 - t)
					var a0 := Vector2(s.x, 0).angle() if s.x == s.y else Vector2(0, s.y).angle()  # clockwise arc start
					for i in 5:
						pts.append(_at(ctr + Vector2.from_angle(a0 + PI / 2 * i / 4.0) * t))
				else:
					pts.append(_at(Vector2(c) + k))
			draw_colored_polygon(pts, Palette.LAWN if fence == "hedge" else Palette.HABITAT)
		if fence == "hedge":  # picnic blankets on some cells, the same ones every time
			for c: Vector2i in cells:
				if posmod(c.x * 7 + c.y * 13 + 3, 6) == 0:
					var col: Color = [Palette.CORAL, Palette.BUTTER, Palette.SKY][posmod(c.x + c.y, 3)]
					draw_colored_polygon(Squircle.iso_points(_at(Vector2(c)), Vector2(0.26, 0.2), 4.0, 24), col)
					draw_colored_polygon(Squircle.iso_points(_at(Vector2(c)), Vector2(0.06, 0.2), 4.0, 16), Palette.CLOUD)
	var grow := 1.0 if site < 0.0 else 0.25 + 0.75 * site  # a site's fence rises as the builder works
	if layer in ["back", "front"]:
		_piece(cell, layer == "front", grow)
	elif layer == "all":  # back to front: a cell's back piece at its depth, its front piece one row further
		var order: Array = []
		for c: Vector2i in cells:
			order.append([2 * (c.x + c.y), c, false])
			order.append([2 * (c.x + c.y) + 2, c, true])
		order.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for o: Array in order:
			_piece(o[1], o[2], grow)
	if fence == "net" and layer in ["dome", "all"]:
		var dome := cells.duplicate() if layer == "all" else [cell]
		dome.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x + a.y < b.x + b.y)
		for c: Vector2i in dome:
			_dome_cell(c)
	if site >= 0.0 and layer in ["front", "all"] and (cell == origin or cell == GridView.NONE):
		_ring(_at(Vector2(origin)) + Vector2(0, -RAIL_H - 26))
	if label != "":
		_pill(_at(Vector2(cells[0])) + Vector2(0, -RAIL_H - 34))

## Cell `c`'s back or front fence piece, in the fence's style, `grow` of its full height.
func _piece(c: Vector2i, front: bool, grow: float) -> void:
	var sides: Array = []  # outline sides of this piece
	for d: Vector2i in FenceTiles.BITS:
		if not _set.has(c + d) and (d.x + d.y > 0) == front:
			sides.append(d)
	match fence:
		"fence":
			var h := RAIL_H * grow
			for d: Vector2i in sides:
				for y in [h * 0.4, h - 2.5]:
					_band(_end(c, d, -1), _end(c, d, 1), h, h, y, y + 2.5, Palette.shade(Palette.WOOD, _amt(d)))
			for p: Array in FenceTiles.posts(_set, c):
				if p[1] == front:
					block(self, Squircle.iso_points(_at(p[0]), Vector2(0.06, 0.06), 4.0, 16), h + 2.0, 0.0, Palette.WOOD)
		"glass":
			var h := GLASS_H * grow
			if front:
				_extrude(c, front, GLASS_T, 4.0, Palette.STONE)
			for d: Vector2i in sides:  # panels on the outline, meeting at the corners, one stone cap line on top
				var a := _end(c, d, -1)
				var b := _end(c, d, 1)
				_band(a, b, h, h, 4.0, h - 3.0, Color(Palette.shade(Palette.WATER, _amt(d)), GLASS_ALPHA_))
				_band(a, b, h, h, h * 0.55, h * 0.66, Color(Palette.CLOUD, 0.4))
				_band(a, b, h, h, h - 3.0, h, Palette.shade(Palette.STONE, _amt(d)))
			if not front:
				_extrude(c, front, GLASS_T, 4.0, Palette.STONE)
		"wall":
			_extrude(c, front, WALL_T, WALL_BASE, Palette.shade(Palette.STONE, 0.1), WALL_H * grow, Palette.STONE)
		"hedge":
			_extrude(c, front, HEDGE_T, HEDGE_H * grow, Palette.MOSS)
		"net":
			for d: Vector2i in sides:
				_band(_end(c, d, -1), _end(c, d, 1), NET_FOOT, NET_FOOT, 0.0, NET_FOOT, Palette.shade(Palette.WOOD, _amt(d)))

## End `s` (-1 or 1) of cell `c`'s outline side facing `d`, on screen.
func _end(c: Vector2i, d: Vector2i, s: int) -> Vector2:
	return _at(Vector2(c) + Vector2(d) * 0.5 + Vector2(absi(d.y), absi(d.x)) * 0.5 * s)

## Faces along x look right (darker), along y look left.
static func _amt(d: Vector2i) -> float:
	return 0.22 if d.x != 0 else 0.12

## The cell's wall footprint pieces (FenceTiles), back to front, extruded `h` high; with `h2` > 0 a second course
## in `c2` sits on top (a wall on its darker base).
func _extrude(c: Vector2i, front: bool, t: float, h: float, col: Color, h2 := 0.0, c2 := Color.TRANSPARENT) -> void:
	var parts := FenceTiles.footprint(_set, c, t).filter(func(p: Array) -> bool: return p[1] == front)
	parts.sort_custom(func(a: Array, b: Array) -> bool: return _mid(a[0]) < _mid(b[0]))
	for p: Array in parts:
		var foot := PackedVector2Array()
		for q: Vector2 in p[0]:
			foot.append(_at(q))
		block(self, foot, h, 0.0, col)
		if h2 > h:
			block(self, foot, h2 - h, h, c2)

static func _mid(poly: PackedVector2Array) -> float:
	var s := Vector2.ZERO
	for q in poly:
		s += q
	return (s.x + s.y) / poly.size()

## Height of the dome over grid point `g`: a superellipse dome over its rectangle (as BuildingView._dome).
func _dome_h(g: Vector2, r: Rect2i) -> float:
	var half := Vector2(r.size) * 0.5 - Vector2(0.06, 0.06)
	var u := (g - (Vector2(r.position) + Vector2(r.size) * 0.5 - Vector2(0.5, 0.5))) / half
	var rr := pow(pow(absf(u.x), 4.0) + pow(absf(u.y), 4.0), 0.25)
	if rr >= 1.0:
		return 0.0
	var h := 26.0 + 12.0 * mini(r.size.x, r.size.y)
	return h * (1.0 if site < 0.0 else maxf(site, 0.05)) * pow(1.0 - pow(rr, DOME_N), 1.0 / DOME_N)

## The part of the dome shell above cell `c`: front-facing triangles of the surface, paler towards the top, and the
## net arcs along the cell's inner edges. Per cell, so the dome sorts with trees and buildings like everything else.
func _dome_cell(c: Vector2i) -> void:
	if _rects.is_empty():
		_rects = ParkMap.rects(cells)
	var r: Rect2i = _rects.filter(func(q: Rect2i) -> bool: return q.has_point(c))[0]
	var top := 26.0 + 12.0 * mini(r.size.x, r.size.y)
	var n := DOME_STEPS
	var flat := IsoGrid.TILE.x * IsoGrid.TILE.y / 2.0 / (n * n * 2)  # screen area of one triangle on the ground
	var pts: Array = []  # (n + 1)² lifted points
	var cols: Array = []
	for j in n + 1:
		for i in n + 1:
			var g := Vector2(c) + Vector2(-0.5 + float(i) / n, -0.5 + float(j) / n)
			var h := _dome_h(g, r)
			pts.append(_at(g) - Vector2(0, h))
			cols.append(Color(Palette.SKY.lerp(Palette.CLOUD, 0.5 * h / top), DOME_ALPHA if h > 0.0 else 0.0))
	for j in n:
		for i in n:
			var k := j * (n + 1) + i
			for tri in [[k, k + 1, k + n + 2], [k, k + n + 2, k + n + 1]]:
				var a: Vector2 = pts[tri[0]]
				var area: float = (pts[tri[1]] - a).cross(pts[tri[2]] - a)
				if area <= 0.0 or cols[tri[0]].a + cols[tri[1]].a + cols[tri[2]].a == 0.0:
					continue  # faces away (hidden behind the front of the shell) or lies on the ground outside the dome
				# Glass is clearer face-on, denser at a grazing angle: projected vs ground area gives the silhouette.
				var graze := clampf(absf(1.0 - area / flat), 0.0, 1.0)
				var cs := PackedColorArray()
				for q: int in tri:
					cs.append(Color(cols[q], cols[q].a * (1.0 + 1.3 * graze)))
				draw_primitive(PackedVector2Array([a, pts[tri[1]], pts[tri[2]]]), cs, PackedVector2Array())
	var net := Color(Palette.WOOD, 0.75)
	if c.y > r.position.y:  # arc along the cell's -y edge
		draw_polyline(PackedVector2Array(range(n + 1).map(func(i: int) -> Vector2: return pts[i])), net, 1.5, true)
	if c.x > r.position.x:  # and along its -x edge
		draw_polyline(PackedVector2Array(range(n + 1).map(func(j: int) -> Vector2: return pts[j * (n + 1)])), net, 1.5, true)
