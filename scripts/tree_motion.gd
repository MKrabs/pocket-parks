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
# Chapter finished, s since the last claim's motion ended: a warm wave runs out from the hub and each node glows as it
# passes; "Chapter finished: ..." fades in over the sky; the ribbon greys and its crown pops; the next chapter's ribbon
# pops in; the tree switches to it.
const WAVE_TIME := 0.9  # s the wave takes from the hub to the farthest node
const GLOW_TIME := 0.7  # s one node glows (rise and fall)
const TEXT_AT := 0.2
const TEXT_IN := 0.4
const TEXT_HOLD := 2.2
const TEXT_OUT := 0.5
const CROWN_AT := 1.1
const NEXT_AT := 1.7
const FINISH_END := 2.4  # the switch to the next chapter starts

## A node's glow as the wave passes, 0..1..0; `share` = its distance from the hub over the farthest node's.
static func glow(t: float, share: float) -> float:
	return sin(PI * _k(t, share * WAVE_TIME, GLOW_TIME))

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
