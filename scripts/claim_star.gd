class_name ClaimStar
extends Node2D
# The star a claim sends to the ✦ hub (TF7): it pops out of the claimed node, grows with a little overshoot, then flies
# a StarPath (turns, maybe a loop), spinning faster in the bends, with a short fading trail. Screen px, above the map.
# It follows `target` (the hub) if the map moves under it, and calls `landed` when it arrives. Redraws only itself.

# --- Tuning (owner tunes these by feel) ---
const GROW := 1.4  # it grows to this...
const GROW_TIME := 0.25  # s, with a back-ease overshoot
const FLY_SPEED := 600.0  # px/s; the flight's length then sits in FLY_TIME
const FLY_TIME := Vector2(1.2, 1.8)  # s
const LAND_SCALE := 0.7  # shrinks towards this as it reaches the hub
const R := 13.0  # px, the star's outer radius at scale 1
const INNER := 0.5  # inner radius share
const GLOW := [[2.1, 0.07], [1.6, 0.12], [1.25, 0.2]]  # [radius share, alpha] soft rings behind the star
const TRAIL := 12  # past positions kept
const TRAIL_EVERY := 0.02  # s between trail points
const TRAIL_ALPHA := 0.7  # alpha at the tail end (the head is solid); the streak mostly fades by thinning

var path: Dictionary  # StarPath.sample
var target: Node2D  # follow its global_position: the path's end moves with it
var landed: Callable
var _end0: Vector2
var _fly := 1.5
var _t := 0.0
var _spin := 0.0
var _trail := PackedVector2Array()
var _trail_in := 0.0
var _pos := Vector2.ZERO
var _scale := 0.0

func _init(segs: Array[PackedVector2Array], to: Node2D = null, on_land := Callable()) -> void:
	path = StarPath.sample(segs)
	target = to
	landed = on_land
	_end0 = to.global_position if to else segs[-1][3]
	_fly = clampf(path["len"][-1] / FLY_SPEED, FLY_TIME.x, FLY_TIME.y)
	_pos = path["pts"][0]

func _process(delta: float) -> void:
	_t += delta
	if _t < GROW_TIME:
		_scale = GROW * _back(_t / GROW_TIME)
	else:
		var u := clampf((_t - GROW_TIME) / _fly, 0.0, 1.0)
		var e := 0.5 - 0.5 * cos(PI * u)  # ease in and out along the arc
		var at := _at(e * path["len"][-1])
		_pos = at[0] + ((target.global_position - _end0) * e if target else Vector2.ZERO)
		_spin += StarPath.spin_rate(at[1]) * delta
		_scale = lerpf(GROW, LAND_SCALE, smoothstep(0.7, 1.0, u))
		_trail_in -= delta
		if _trail_in <= 0.0:
			_trail_in = TRAIL_EVERY
			_trail.append(_pos)
			if _trail.size() > TRAIL:
				_trail.remove_at(0)
		if u >= 1.0:
			set_process(false)
			if landed.is_valid():
				landed.call()
			queue_free()
	queue_redraw()

## [point, curvature] at arc length s.
func _at(s: float) -> Array:
	var lens: PackedFloat32Array = path["len"]
	var i := clampi(lens.bsearch(s) - 1, 0, lens.size() - 2)
	var k := clampf((s - lens[i]) / maxf(lens[i + 1] - lens[i], 0.001), 0.0, 1.0)
	return [path["pts"][i].lerp(path["pts"][i + 1], k), lerpf(path["k"][i], path["k"][i + 1], k)]

static func _back(k: float) -> float:  # ease out with overshoot (Tween.TRANS_BACK)
	var c := 1.70158
	return 1.0 + (c + 1.0) * pow(k - 1.0, 3) + c * pow(k - 1.0, 2)

func _draw() -> void:
	var tr := _trail.duplicate()
	tr.append(_pos)
	for i in tr.size() - 1:  # a streak that thins and thins away towards its tail
		var a := float(i + 1) / tr.size()
		draw_line(tr[i], tr[i + 1], Color(Palette.BUTTER, lerpf(TRAIL_ALPHA, 1.0, a)), R * _scale * 0.6 * a * a, true)
	for g: Array in GLOW:
		draw_circle(_pos, R * _scale * g[0], Color(Palette.BUTTER, g[1]), true, -1.0, true)
	var star := shape(_pos, R * _scale, _spin)
	draw_colored_polygon(star, Palette.BUTTER)
	star.append(star[0])
	draw_polyline(star, Color(Palette.shade(Palette.BUTTER, 0.12), 0.6), 1.2, true)

## A 5-point star with rounded tips and valleys, radius r, turned by `angle`.
static func shape(c: Vector2, r: float, angle: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 60:
		var a := TAU * i / 60.0
		var k := pow(0.5 + 0.5 * cos(5.0 * a), 1.6)  # 1 at a tip, 0 in a valley; the power rounds both
		out.append(c + Vector2.from_angle(a + angle - PI / 2.0) * r * lerpf(INNER, 1.0, k))
	return out
