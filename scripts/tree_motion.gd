class_name TreeMotion
# Timing of the park tree's motion (docs/design/game.md → The park tree → Motion, Chapter switch). Pure: every function
# maps seconds since the claim (or since the switch began) to a progress, so the tree view and the tests share one clock.
# Claim: pop + gets fly → a spark burns along each outgoing fuse → each child's lock pops its shackle, drops, fades and
# the child opens → the child's new lines draw in like a constellation.

# --- Tuning (owner tunes these by feel) ---
const CLAIM_POP := 1.25  # the claimed node grows to this, then settles with Motion's overshoot
const FUSE_AT := 0.3
const FUSE_TIME := 0.7
const LOCK_AT := FUSE_AT + FUSE_TIME  # the spark reaches the lock
const LOCK_TIME := 0.6
const SHACKLE_SHARE := 0.3  # of LOCK_TIME: the shackle pops up; then the lock drops and fades, and the child opens
const SHACKLE_LIFT := 9.0  # px
const LOCK_DROP := 22.0  # px
const REVEAL_AT := LOCK_AT + LOCK_TIME
const REVEAL_TIME := 0.8
const CLAIM_END := REVEAL_AT + REVEAL_TIME
const FOLLOW_TIME := 0.6  # s the map takes to zoom out to a claim's off-screen children (done before the spark lands)
const FOLLOW_BACK := 0.8  # s it takes to ease back to the view before, once the claim has played
const RING_STEP := 0.14  # chapter switch: s between one ring and the next
const RING_FADE := 0.3  # s one ring takes to fade
const LINE_IN := 0.18  # chapter switch, coming in: s a ring's lines take to draw from parent to child
# Chapter finished, s since the last claim's motion ended: the map glides out until the whole chapter shows; a warm wave
# runs out from the hub and each node glows as it passes; fireworks burst over the chapter (the first over the claimed
# node); "Chapter finished: ..." fades in over the sky; a crown sparkles up in the hub, circles it, flies like a comet
# to the ribbon and clicks in; the ribbon's colour drains from the roller to its tail; the next chapter's ribbon pops
# in; the map glides back and the tree switches to it.
const PAN_TIME := 0.6  # s the map glides out to show the whole chapter (and back at the end)
const WAVE_AT := 0.4
const WAVE_TIME := 0.9  # s the wave takes from the hub to the farthest node
const GLOW_TIME := 0.7  # s one node glows (rise and fall)
const BURSTS := [0.7, 1.15, 1.45, 1.8, 2.2, 2.6]  # s each firework bursts; the first over the claimed node
const ROCKET_TIME := 0.35  # s a rocket rises before its burst
const ROCKET_RISE := 140.0  # px
const BURST_LIFE := 1.5  # s a burst's sparks fly, fall and fade
const SPARKS := 22  # per burst
const SPARK_SPEED := 190.0  # px/s at the burst
const SPARK_DRAG := 2.6  # 1/s: how fast the sparks slow down
const SPARK_FALL := 70.0  # px/s² gravity
const TEXT_AT := 0.8
const TEXT_IN := 0.4
const TEXT_HOLD := 2.6
const TEXT_OUT := 0.5
const CROWN_AT := 1.4  # the crown sparkles up in the hub
const CROWN_R := 70.0  # px: the circle it runs around the hub
const CIRCLE_TIME := 1.1  # s one lap round the hub
const FLY_TIME := 0.8  # s from the lap's end to the ribbon
const CROWN_BIG := 2.6  # the flying crown's scale; it shrinks to 1 (the ribbon's crown) as it lands
const LAND_AT := CROWN_AT + CIRCLE_TIME + FLY_TIME  # it clicks in: crown pop and a spark puff
const PUFF_TIME := 0.45
const DRAIN_AT := LAND_AT + 0.2  # the ribbon's colour drains, roller end first
const DRAIN_TIME := 0.6
const NEXT_AT := DRAIN_AT + DRAIN_TIME + 0.1
const FINISH_END := NEXT_AT + 0.6  # the map glides back and the switch to the next chapter starts

## A node's glow as the wave passes, 0..1..0; `share` = its distance from the hub over the farthest node's.
static func glow(t: float, share: float) -> float:
	return sin(PI * _k(t, WAVE_AT + share * WAVE_TIME, GLOW_TIME))

## One spark, `age` s after its burst, flying out along `dir` (unit) at `speed` px/s: x, y = offset from the burst, z = alpha.
static func spark(age: float, dir: Vector2, speed: float) -> Vector3:
	var p := dir * speed * (1.0 - exp(-SPARK_DRAG * age)) / SPARK_DRAG + Vector2(0.0, SPARK_FALL * age * age / 2.0)
	return Vector3(p.x, p.y, 1.0 - _k(age, 0.0, BURST_LIFE))

## The crown, `t` s after CROWN_AT: 1-2 laps round the hub (it swings out from the centre), leaving the circle where
## its tangent points at `dest`, then a quintic Hermite flight that matches the lap's position, velocity and centripetal
## acceleration at the join (no kink in f' or f'') and lands on `dest` with velocity and acceleration eased to 0.
static func crown_path(t: float, hub: Vector2, dest: Vector2) -> Vector2:
	var d := dest - hub
	# clockwise circle: the tangent at angle phi points along from_angle(phi + PI/2); this phi's tangent line hits dest
	var phi := d.angle() - acos(clampf(CROWN_R / maxf(d.length(), CROWN_R), -1.0, 1.0))
	var sweep := fposmod(phi + PI / 2.0, TAU) + TAU  # from the top, at least one full lap
	var w := sweep / CIRCLE_TIME  # rad/s
	if t < CIRCLE_TIME:
		var k := t / CIRCLE_TIME
		return hub + Vector2.from_angle(-PI / 2.0 + w * t) * CROWN_R * ease(minf(k * 3.0, 1.0), 0.4)
	var u := Vector2.from_angle(phi)
	var p0 := hub + u * CROWN_R
	var v0 := Vector2.from_angle(phi + PI / 2.0) * CROWN_R * w * FLY_TIME  # per unit of s
	var a0 := -u * CROWN_R * w * w * FLY_TIME * FLY_TIME
	var s := _k(t, CIRCLE_TIME, FLY_TIME)
	var s2 := s * s
	var s3 := s2 * s
	var h5 := s3 * (10.0 - 15.0 * s + 6.0 * s2)
	var h1 := s - s3 * (6.0 - 8.0 * s + 3.0 * s2)
	var h2 := 0.5 * s2 - s3 * (1.5 - 1.5 * s + 0.5 * s2)
	return p0 + (dest - p0) * h5 + v0 * h1 + a0 * h2

## The crown's scale: pops in (overshoot), stays big for the lap, shrinks to 1 on the way to the ribbon.
static func crown_scale(t: float) -> float:
	var q := _k(t, 0.0, 0.3) - 1.0
	var big := CROWN_BIG * (1.0 + 2.7 * q * q * q + 1.7 * q * q)  # back ease out: a little over, then settles
	return lerpf(big, 1.0, smoothstep(0.0, 1.0, _k(t, CIRCLE_TIME, FLY_TIME)))

## The zoom that shows map rect `r` whole in a view of `view` px, at most 1.
static func fit_zoom(r: Rect2, view: Vector2) -> float:
	return minf(1.0, minf(view.x / maxf(r.size.x, 1.0), view.y / maxf(r.size.y, 1.0)))

static func _k(t: float, at: float, dur: float) -> float:
	return clampf((t - at) / dur, 0.0, 1.0)

## How far the spark has burnt along each outgoing fuse, 0..1.
static func fuse(t: float) -> float:
	return smoothstep(0.0, 1.0, _k(t, FUSE_AT, FUSE_TIME))

## The breaking lock: x = shackle lift px, y = drop px, z = alpha.
static func lock_pose(t: float) -> Vector3:
	var k := _k(t, LOCK_AT, LOCK_TIME)
	var lift := SHACKLE_LIFT * ease(minf(k / SHACKLE_SHARE, 1.0), 0.4)
	var d := maxf(0.0, (k - SHACKLE_SHARE) / (1.0 - SHACKLE_SHARE))
	return Vector3(lift, LOCK_DROP * d * d, 1.0 - d)

## The child shows as open (no lock of its own) once its shackle is off.
static func opened(t: float) -> bool:
	return t >= LOCK_AT + LOCK_TIME * SHACKLE_SHARE

## How far the newly reachable lines have drawn in, 0..1.
static func reveal(t: float) -> float:
	return smoothstep(0.0, 1.0, _k(t, REVEAL_AT, REVEAL_TIME))

## Chapter switch, onion style. `order` = the ring's index in TreeLayout.onion(nodes, outward), where fading out goes
## outside in (outward = false) and coming in goes centre out (outward = true). t = s since that half began.
static func onion_alpha(order: int, t: float, coming_in: bool) -> float:
	var k := _k(t, order * RING_STEP, RING_FADE)
	return k if coming_in else 1.0 - k

## Length of one half of the switch for a chapter with `ring_count` rings.
static func onion_time(ring_count: int) -> float:
	return maxi(ring_count - 1, 0) * RING_STEP + RING_FADE

## Coming in, lines first: the lines into ring `order` (0 = innermost) draw from their parent to the child, 0..1, one
## ring after another, so the lines run on outward without a pause.
static func line_in(order: int, t: float) -> float:
	return _k(t, order * LINE_IN, LINE_IN)

## A node's alpha coming in: it fades in once its line has arrived.
static func node_in(order: int, t: float) -> float:
	return _k(t, (order + 1) * LINE_IN, RING_FADE)

## Length of the coming-in half for a chapter with `ring_count` rings.
static func appear_time(ring_count: int) -> float:
	return ring_count * LINE_IN + RING_FADE

## A fuse burning from a to b: lit (solid, warm) up to k, the dotted cord beyond, and a spark at the burn point.
static func draw_burning(ci: CanvasItem, a: Vector2, b: Vector2, k: float) -> void:
	var p := a.lerp(b, k)
	if k < 1.0:
		TreeNodeView.draw_edge(ci, p, b, false)
	if k > 0.0:
		TreeNodeView.draw_edge(ci, a, p, true)
	if k > 0.0 and k < 1.0:
		ci.draw_circle(p, 13.0, Color(Palette.BUTTER, 0.3), true, -1.0, true)
		ci.draw_colored_polygon(TreeNodeView._star4(p, 10.0, 0.3), Palette.CLOUD)
