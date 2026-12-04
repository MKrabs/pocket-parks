class_name TreeNodeView
# Static drawing of park-tree nodes, edges and "all of" knots on a night sky (docs/design/game.md → Look of a node).
# Draws onto any CanvasItem from its _draw(). No motion beyond the claimable pulse; the claim animations are TREE11.

const R := 26.0  # node radius, px
const DOT := 4.5  # requirement dot radius
const DOT_STEP := 0.42  # radians between rim dots
const MAX_DOTS := 3  # more needs than this show a "done/total" chip
const ICONS: PackedStringArray = ["building", "level_up", "shed", "specialty", "plot", "coin", "xp", "point", "paw",
	"ribbon", "hammer", "path", "heart", "shield", "footprints", "gate", "tree", "fountain"]
const BADGES: PackedStringArray = ["up", "plus", "building"]  # or any number, e.g. "2"

## True when a node with `total` needs shows rim dots, false when it shows the chip.
static func uses_dots(total: int) -> bool:
	return total <= MAX_DOTS

## Rim radius of a node shape at angle a: a circle for "do", a superellipse (n = 4) for "buy".
static func rim(kind: String, a: float, r := R) -> float:
	if kind != "buy":
		return r
	return r / pow(pow(absf(cos(a)), 4.0) + pow(absf(sin(a)), 4.0), 0.25)

## Centres of the requirement dots, relative to the node, spread around the bottom of the rim.
static func dot_positions(kind: String, total: int, r := R) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in total:
		var a := PI / 2 + (i - (total - 1) / 2.0) * DOT_STEP
		out.append(Vector2.from_angle(a) * rim(kind, a, r))
	return out

static func _shape(kind: String, at: Vector2, r: float) -> PackedVector2Array:
	if kind == "buy":
		return Squircle.points(at, Vector2(r, r), 4.0, 40)
	return Squircle.points(at, Vector2(r, r), 2.0, 40)

static func _closed(p: PackedVector2Array) -> PackedVector2Array:
	var out := p.duplicate()
	out.append(p[0])
	return out

## Four-point star (✦) polygon.
static func _star4(at: Vector2, r: float, inner := 0.3) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 8:
		out.append(at + Vector2.from_angle(-PI / 2 + i * PI / 4) * (r if i % 2 == 0 else r * inner))
	return out

## Rotated squircle blob (ellipse at n = 2).
static func _blob(at: Vector2, half: Vector2, angle: float, n := 4.0) -> PackedVector2Array:
	return Transform2D(angle, at) * Squircle.points(Vector2.ZERO, half, n, 24)

static func draw_node(ci: CanvasItem, at: Vector2, kind: String, state: String, icon: String, badge: String,
		done: int, total: int, t: float, lock := true, pts := Vector2i.ZERO, sel := 0.0) -> void:
	if state == "hidden":  # a faint small icon, like a star not yet joined
		ci.draw_circle(at, R * 0.55, Color(Palette.STAR, 0.05), true, -1.0, true)
		draw_icon(ci, icon, at, R * 0.32, Color(Palette.STAR, 0.4))
		return
	var r := R
	var shape := _shape(kind, at, r)
	if sel > 0.0:  # selected (its card is open): a soft red halo under the node, `sel` 0..1 fades it with the card
		for i in 3:
			ci.draw_colored_polygon(_shape(kind, at, r + 8 + i * 6), Color(Palette.SELECT, sel * (0.22 - i * 0.06)))
		# and a red ring just outside the rim (drawn first, so the dots, lock and badge stay on top of it)
		ci.draw_polyline(_closed(_shape(kind, at, r + 5)), Color(Palette.SELECT, sel), 3.0, true)
	match state:
		"locked":
			ci.draw_colored_polygon(shape, Palette.NIGHT.lightened(0.06))
			ci.draw_polyline(_closed(shape), Color(Palette.STAR_LINE, 0.55), 1.5, true)
			draw_icon(ci, icon, at, r * 0.56, Color(Palette.STAR_LINE, 0.8))
			_badge(ci, at, kind, badge, Palette.NIGHT.lightened(0.12), Color(Palette.STAR_LINE, 0.9))
			if lock:
				draw_lock(ci, at + Vector2(0, rim(kind, PI / 2)))
		"open":
			ci.draw_polyline(_closed(_shape(kind, at, r + 3)), Color(Palette.STAR, 0.12), 5.0, true)  # soft glow
			ci.draw_colored_polygon(shape, Palette.DEEP_NIGHT)
			ci.draw_polyline(_closed(shape), Palette.STAR, 2.5, true)
			draw_icon(ci, icon, at, r * 0.56, Palette.STAR)
			_badge(ci, at, kind, badge, Palette.DEEP_NIGHT, Palette.STAR, Palette.STAR)
			_needs(ci, at, kind, done, total, pts)
		"claimable":  # the only node that moves: a slow breathing halo and a twinkling sparkle
			var pulse := 0.5 + 0.5 * sin(t * TAU / 1.6)
			for i in 3:
				ci.draw_colored_polygon(_shape(kind, at, r + 5 + i * 5 + pulse * 4), Color(Palette.BUTTER, 0.14 - i * 0.04))
			r *= 1.0 + 0.05 * pulse
			shape = _shape(kind, at, r)
			ci.draw_colored_polygon(shape, Palette.BUTTER)
			ci.draw_polyline(_closed(shape), Palette.CLOUD, 2.5, true)
			draw_icon(ci, icon, at, r * 0.56, Palette.INK)
			_badge(ci, at, kind, badge, Palette.CLOUD, Palette.INK)
			_needs(ci, at, kind, total, total, Vector2i(pts.y, pts.y))
			var tw := absf(sin(t * TAU / 2.2))
			var sp := at + Vector2.from_angle(-PI * 0.75) * (r + 8)
			ci.draw_colored_polygon(_star4(sp, 3.0 + 5.0 * tw), Color(Palette.CLOUD, 0.4 + 0.6 * tw))
			ci.draw_colored_polygon(_star4(at + Vector2(r + 10, -r * 0.2), 2.0 + 3.0 * (1.0 - tw)),
				Color(Palette.CLOUD, 0.3 + 0.5 * (1.0 - tw)))
		"claimed":  # solid and calm, a small still glint
			ci.draw_colored_polygon(shape, Palette.SAND)
			ci.draw_polyline(_closed(shape), Palette.shade(Palette.SAND, 0.12), 2.0, true)
			draw_icon(ci, icon, at, r * 0.56, Color(Palette.INK, 0.8))
			_badge(ci, at, kind, badge, Palette.CLOUD, Color(Palette.INK, 0.8))
			ci.draw_colored_polygon(_star4(at + Vector2(-r * 0.45, -r * 0.45), 4.0), Palette.CLOUD)

## How full rim dot i is (0..1). With a ✦ need (`pts` = ParkTree.points_need), the last dot is that ✦ and fills with the
## points held toward it; the other dots fill in order with the other needs met.
static func dot_fill(i: int, done: int, total: int, pts := Vector2i.ZERO) -> float:
	if pts.y > 0 and i == total - 1:
		return minf(float(pts.x) / pts.y, 1.0)
	return 1.0 if i < done - (1 if pts.y > 0 and pts.x >= pts.y else 0) else 0.0

## The ✦ need as a dot: a hollow star (outline `ring`) that fills from the centre as `fill` goes 0..1.
static func draw_point_dot(ci: CanvasItem, at: Vector2, fill: float, r: float, ring: Color) -> void:
	var star := _star4(at, r, 0.42)
	if fill >= 1.0:
		ci.draw_colored_polygon(star, Palette.BUTTER)
		ci.draw_polyline(_closed(star), Palette.shade(Palette.BUTTER, 0.22), 1.0, true)
		return
	ci.draw_polyline(_closed(star), ring, 1.5, true)
	if fill > 0.0:
		ci.draw_colored_polygon(_star4(at, r * (0.35 + 0.4 * fill), 0.42), Palette.BUTTER)

## Requirement dots on the rim (hollow until met; the ✦ need is a star), or a "done/total" chip under the node.
static func _needs(ci: CanvasItem, at: Vector2, kind: String, done: int, total: int, pts := Vector2i.ZERO) -> void:
	if total <= 0:
		return
	if uses_dots(total):
		var ps := dot_positions(kind, total)
		for i in ps.size():
			if pts.y > 0 and i == total - 1:
				ci.draw_circle(at + ps[i], DOT + 3.5, Palette.DEEP_NIGHT, true, -1.0, true)
				draw_point_dot(ci, at + ps[i], dot_fill(i, done, total, pts), DOT + 4.5, Palette.STAR)
			elif dot_fill(i, done, total, pts) > 0.0:
				ci.draw_circle(at + ps[i], DOT, Palette.BUTTER, true, -1.0, true)
				ci.draw_circle(at + ps[i], DOT, Palette.shade(Palette.BUTTER, 0.12), false, 1.0, true)
			else:
				ci.draw_circle(at + ps[i], DOT, Palette.DEEP_NIGHT, true, -1.0, true)
				ci.draw_circle(at + ps[i], DOT, Palette.STAR, false, 1.5, true)
		return
	var text := "%d/%d" % [done, total]
	var size := 13
	var w := Palette.FONT_BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var c := at + Vector2(0, rim(kind, PI / 2) + 2)
	var full := done >= total
	ci.draw_colored_polygon(Squircle.points(c, Vector2(w / 2 + 7, 9), 4.0, 28), Palette.BUTTER if full else Palette.DEEP_NIGHT)
	ci.draw_polyline(_closed(Squircle.points(c, Vector2(w / 2 + 7, 9), 4.0, 28)), Palette.CLOUD if full else Palette.STAR, 1.5, true)
	ci.draw_string(Palette.FONT_BOLD, c + Vector2(-w / 2, 4.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size,
		Palette.INK if full else Palette.STAR)

## The small "how" badge on the upper right of the rim.
static func _badge(ci: CanvasItem, at: Vector2, kind: String, badge: String, fill: Color, ink: Color,
		ring := Color(Palette.INK, 0)) -> void:
	if badge == "":
		return
	var a := -PI / 4
	var c := at + Vector2.from_angle(a) * rim(kind, a)
	var br := 9.0
	ci.draw_circle(c, br, fill, true, -1.0, true)
	ci.draw_circle(c, br, ring if ring.a > 0 else Color(ink, 0.35), false, 1.5, true)
	match badge:
		"up":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4.5, 0), c + Vector2(1.8, 0),
				c + Vector2(1.8, 4.5), c + Vector2(-1.8, 4.5), c + Vector2(-1.8, 0), c + Vector2(-4.5, 0)]), ink)
		"plus":
			ci.draw_line(c + Vector2(-4.5, 0), c + Vector2(4.5, 0), ink, 2.5, true)
			ci.draw_line(c + Vector2(0, -4.5), c + Vector2(0, 4.5), ink, 2.5, true)
		_ when badge in ICONS:  # point, coin, gate, ribbon, ...: the glyph, small
			draw_icon(ci, badge, c, 5.5, ink)
		_:  # a number
			var w := Palette.FONT_BOLD.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
			ci.draw_string(Palette.FONT_BOLD, c + Vector2(-w / 2, 4.5), badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, ink)

## The lock badge; `lift` px raises the shackle off the body (TreeMotion's lock break), `a` fades it all.
static func draw_lock(ci: CanvasItem, c: Vector2, lift := 0.0, a := 1.0) -> void:
	ci.draw_circle(c, 10.0, Color(Palette.DEEP_NIGHT, a), true, -1.0, true)
	ci.draw_circle(c, 10.0, Color(Palette.STAR_LINE, 0.7 * a), false, 1.5, true)
	ci.draw_arc(c + Vector2(0, -1.5 - lift), 3.2, PI, TAU, 10, Color(Palette.STONE, a), 1.8, true)  # shackle
	ci.draw_colored_polygon(Squircle.points(c + Vector2(0, 2.2), Vector2(4.8, 3.6), 4.0, 16), Color(Palette.STONE, a))

## Lit: a solid warm line. Unlit: a dotted fuse cord.
static func draw_edge(ci: CanvasItem, a: Vector2, b: Vector2, lit: bool) -> void:
	if lit:
		ci.draw_line(a, b, Color(Palette.BUTTER, 0.25), 7.0, true)
		ci.draw_line(a, b, Palette.BUTTER, 3.0, true)
		return
	var n := int(a.distance_to(b) / 8.0)
	for i in n + 1:
		ci.draw_circle(a.lerp(b, float(i) / maxi(n, 1)), 1.6, Color(Palette.STAR_LINE, 0.75), true, -1.0, true)

## The join just before an "all of" node; it lights only once every incoming line is lit.
static func draw_knot(ci: CanvasItem, at: Vector2, lit: bool) -> void:
	if lit:
		ci.draw_circle(at, 9.0, Color(Palette.BUTTER, 0.25), true, -1.0, true)
		ci.draw_circle(at, 6.0, Palette.BUTTER, true, -1.0, true)
		ci.draw_circle(at + Vector2(-1.8, -1.8), 1.6, Palette.CLOUD, true, -1.0, true)
	else:
		ci.draw_circle(at, 6.0, Palette.DEEP_NIGHT, true, -1.0, true)
		ci.draw_circle(at, 6.0, Color(Palette.STAR_LINE, 0.85), false, 1.5, true)

## One glyph from ICONS, filling about a square of half size s.
static func draw_icon(ci: CanvasItem, id: String, c: Vector2, s: float, col: Color) -> void:
	var P := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * s
	var w := maxf(1.5, s * 0.22)  # stroke width
	match id:
		"building":
			ci.draw_colored_polygon(Squircle.points(P.call(0, 0.32), Vector2(0.72, 0.5) * s, 5.0, 24), col)
			ci.draw_colored_polygon(PackedVector2Array([P.call(-0.95, -0.05), P.call(0, -0.9), P.call(0.95, -0.05)]), col)
		"level_up":
			ci.draw_colored_polygon(PackedVector2Array([P.call(0, -0.95), P.call(0.85, -0.05), P.call(0.32, -0.05),
				P.call(0.32, 0.9), P.call(-0.32, 0.9), P.call(-0.32, -0.05), P.call(-0.85, -0.05)]), col)
		"shed":  # a garden shed: low body, one-slope roof, a door
			ci.draw_colored_polygon(PackedVector2Array([P.call(-0.75, 0.88), P.call(0.75, 0.88), P.call(0.75, -0.5),
				P.call(-0.75, -0.1)]), col)
			ci.draw_colored_polygon(PackedVector2Array([P.call(-0.98, 0.02), P.call(-0.98, -0.2), P.call(0.98, -0.72),
				P.call(0.98, -0.5)]), col)  # roof, overhanging both walls
			ci.draw_colored_polygon(Squircle.points(P.call(0, 0.5), Vector2(0.24, 0.38) * s, 4.0, 16), Palette.shade(col, 0.45))
		"specialty":  # wrench
			ci.draw_line(P.call(-0.65, 0.65), P.call(0.2, -0.2), col, w * 1.5, true)
			ci.draw_arc(P.call(0.42, -0.42), s * 0.32, -PI / 4 + 0.9, -PI / 4 + TAU - 0.9, 16, col, w * 1.3, true)
		"plot":  # a tile and its edge
			ci.draw_colored_polygon(PackedVector2Array([P.call(0, -0.55), P.call(0.95, -0.05), P.call(0, 0.45),
				P.call(-0.95, -0.05)]), col)
			ci.draw_polyline(PackedVector2Array([P.call(-0.95, 0.2), P.call(0, 0.7), P.call(0.95, 0.2)]), col, w, true)
		"coin":
			ci.draw_circle(c, s * 0.85, col, true, -1.0, true)
			ci.draw_circle(c, s * 0.58, Palette.shade(col, 0.22), false, w * 0.7, true)
		"xp":  # ring star
			ci.draw_circle(c, s * 0.82, col, false, w, true)
			var st := PackedVector2Array()
			for i in 10:
				st.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * s * (0.5 if i % 2 == 0 else 0.22))
			ci.draw_colored_polygon(st, col)
		"point":
			ci.draw_colored_polygon(_star4(c, s * 0.95, 0.3), col)
		"paw":
			ci.draw_colored_polygon(Squircle.points(P.call(0, 0.35), Vector2(0.48, 0.4) * s, 2.4, 24), col)
			for p: Vector2 in [Vector2(-0.62, -0.12), Vector2(-0.24, -0.55), Vector2(0.24, -0.55), Vector2(0.62, -0.12)]:
				ci.draw_circle(P.call(p.x, p.y), s * 0.19, col, true, -1.0, true)
		"ribbon":  # a rosette
			ci.draw_colored_polygon(PackedVector2Array([P.call(-0.3, -0.1), P.call(-0.6, 0.9), P.call(-0.3, 0.7),
				P.call(-0.05, 0.9), P.call(0.05, 0.1)]), col)
			ci.draw_colored_polygon(PackedVector2Array([P.call(0.3, -0.1), P.call(0.6, 0.9), P.call(0.3, 0.7),
				P.call(0.05, 0.9), P.call(-0.05, 0.1)]), col)
			ci.draw_circle(P.call(0, -0.3), s * 0.52, col, true, -1.0, true)
			ci.draw_circle(P.call(0, -0.3), s * 0.3, Palette.shade(col, 0.22), false, w * 0.6, true)
		"hammer":
			ci.draw_line(P.call(-0.6, 0.75), P.call(0.15, -0.15), col, w * 1.4, true)
			ci.draw_colored_polygon(_blob(P.call(0.25, -0.35), Vector2(0.62, 0.25) * s, PI / 4, 5.0), col)
		"path":  # a winding path
			var pts := PackedVector2Array()
			for i in 13:
				var y := lerpf(0.9, -0.9, i / 12.0)
				pts.append(P.call(sin(y * 3.0) * 0.42, y))
			ci.draw_polyline(pts, col, w * 2.0, true)
		"heart":
			var h := PackedVector2Array()
			for i in 32:
				var a := TAU * i / 32.0
				h.append(P.call(0.058 * 16 * pow(sin(a), 3), -0.058 * (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a)) - 0.05))
			ci.draw_colored_polygon(h, col)
		"shield":
			var side := PackedVector2Array()
			for i in 9:  # right side, quadratic curve from the shoulder to the tip
				var k := i / 8.0
				side.append(Vector2(0.8, -0.7).lerp(Vector2(0.8, 0.25), k).lerp(Vector2(0.8, 0.25).lerp(Vector2(0, 0.95), k), k))
			var sh := PackedVector2Array([P.call(0, -0.88)])
			for p in side:
				sh.append(P.call(p.x, p.y))
			for i in range(side.size() - 2, -1, -1):
				sh.append(P.call(-side[i].x, side[i].y))
			ci.draw_colored_polygon(sh, col)
		"footprints":
			for f: Array in [[Vector2(-0.38, 0.35), -0.25], [Vector2(0.38, -0.3), 0.25]]:
				var at: Vector2 = P.call(f[0].x, f[0].y)
				ci.draw_colored_polygon(_blob(at, Vector2(0.3, 0.48) * s, f[1], 2.2), col)
				ci.draw_circle(at + Vector2.from_angle(-PI / 2 + f[1]) * s * 0.66, s * 0.14, col, true, -1.0, true)
		"gate":  # an arch
			ci.draw_arc(P.call(0, -0.15), s * 0.62, PI, TAU, 16, col, w * 1.3, true)
			ci.draw_line(P.call(-0.62, -0.15), P.call(-0.62, 0.85), col, w * 1.3, true)
			ci.draw_line(P.call(0.62, -0.15), P.call(0.62, 0.85), col, w * 1.3, true)
			ci.draw_line(P.call(-0.95, 0.85), P.call(0.95, 0.85), col, w, true)
		"tree":  # a cloud crown on a trunk that flares at the root
			ci.draw_colored_polygon(PackedVector2Array([P.call(-0.12, -0.1), P.call(0.12, -0.1), P.call(0.16, 0.72),
				P.call(0.34, 0.92), P.call(-0.34, 0.92), P.call(-0.16, 0.72)]), col)
			for b: Vector3 in [Vector3(0, -0.5, 0.45), Vector3(-0.42, -0.12, 0.38), Vector3(0.42, -0.12, 0.38),
					Vector3(0, 0.05, 0.36)]:
				ci.draw_circle(P.call(b.x, b.y), s * b.z, col, true, -1.0, true)
		"fountain":  # two tiers: a wide basin, a stem, a small bowl, a jet and water falling over the sides
			var bowl := func(cx: float, cy: float, hw: float, d: float) -> PackedVector2Array:
				var out := PackedVector2Array()
				for i in 13:
					out.append(P.call(cx + hw * cos(PI * i / 12.0), cy + d * sin(PI * i / 12.0)))
				return out
			ci.draw_colored_polygon(bowl.call(0.0, 0.5, 0.95, 0.42), col)
			ci.draw_line(P.call(0, 0.55), P.call(0, -0.1), col, w * 1.2, true)
			ci.draw_colored_polygon(bowl.call(0.0, -0.12, 0.45, 0.22), col)
			ci.draw_colored_polygon(_blob(P.call(0, -0.48), Vector2(0.13, 0.36) * s, 0.0, 2.0), col)  # the jet
			for sx in [-1.0, 1.0]:  # two drops thrown off the jet
				ci.draw_circle(P.call(sx * 0.42, -0.62), s * 0.1, col, true, -1.0, true)
				ci.draw_circle(P.call(sx * 0.66, -0.36), s * 0.08, col, true, -1.0, true)
