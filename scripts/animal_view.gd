class_name AnimalView
extends Node2D
# One animal in its habitat, moving on its own (client-side only: the map says which animals live where, each
# copy of the game animates them itself). Happy: wanders, rests, swims in water cells. Unhappy: one paces at the
# back, the next hides (curled up, in the shelter if there is one).

const SPEED := 0.6  # tiles per second
const PACE_SPEED := 0.9
const SCALE := 1.25  # × Animals' drawing size, in the park
const JITTER := 0.25  # how far from a cell's centre a spot may be, tiles
static var speed := 1.0  # game speed (main sets it from the HUD): 0 = paused, 2/3 = fast

var id := ""
var cells: Array = []
var water: Array = []
var shelter: Array = []
var happy := true
var index := 0  # which animal of the habitat: unhappy even ones pace, odd ones hide
var pos := Vector2.ZERO  # grid coords
var pose := "walk"
var _target := Vector2.ZERO
var _rest := 0.0
var _face := 1.0
var _phase := 0.0
var _pace: Array = []  # unhappy: the two spots it walks between
var _route: Array = []  # cell centres still to walk through before _target
var _rng := RandomNumberGenerator.new()

static func of(a: String, h: Dictionary, i: int) -> AnimalView:
	var v := AnimalView.new()
	v.id = a
	v.cells = h["cells"]
	v.water = Animals.cells_of(h, "water")
	v.shelter = Animals.cells_of(h, "shelter")
	v.happy = Animals.comfort(a, h) >= Animals.HAPPY
	v.index = i
	v._rng.seed = hash([h["cells"][0], i])
	var back: Vector2i = v.cells[0]
	for c: Vector2i in v.cells:
		if c.x + c.y < back.x + back.y:
			back = c
	if not v.happy and i % 2 == 1:
		v.pose = "hide"
		v.pos = Vector2(v.shelter[0] if not v.shelter.is_empty() else back)
	elif not v.happy:
		var next := back
		for c: Vector2i in v.cells:
			if c != back and (c - back).length_squared() == 1:
				next = c
		v._pace = [Vector2(back) + Vector2(-0.2, 0.2), Vector2(next) + Vector2(0.2, -0.2)]
		v.pos = v._pace[0]
	else:
		v.pos = v._spot(v.cells[v._rng.randi() % v.cells.size()])
		v._rest = v._rng.randf_range(0.0, 3.0)
	v._target = v.pos
	v._place()
	return v

func _spot(c: Vector2i) -> Vector2:
	return Vector2(c) + Vector2(_rng.randf_range(-JITTER, JITTER), _rng.randf_range(-JITTER, JITTER))

## Cells from `from` to `to` (both included), each step to a 4-neighbour inside `cells`. BFS, so a U-shaped
## habitat is walked round its bend, never across the gap. [from] if `to` can't be reached.
static func route(cells: Array, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var back := {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty() and not back.has(to):
		var c: Vector2i = queue.pop_front()
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			if not back.has(c + d) and c + d in cells:
				back[c + d] = c
				queue.append(c + d)
	var out: Array[Vector2i] = [from]
	if back.has(to):
		out = [to]
		while out[0] != from:
			out.push_front(back[out[0]])
	return out

## Walk to `spot` through the habitat's cells: the centres of the cells between, then the spot itself.
func _go(spot: Vector2) -> void:
	var r := route(cells, Vector2i(pos.round()), Vector2i(spot.round()))
	_route = r.slice(1, r.size() - 1).map(func(c: Vector2i) -> Vector2: return Vector2(c))
	_target = spot if r.size() > 1 or r[0] == Vector2i(spot.round()) else pos

func _in_water() -> bool:
	return Vector2i(pos.round()) in water

func _process(delta: float) -> void:
	delta *= speed
	if pose == "hide" or delta == 0.0:  # paused: frozen mid-step
		return
	if _rest > 0.0:
		_rest -= delta
		pose = "swim" if _in_water() else "rest"
		queue_redraw()
		return
	var v := SPEED if happy else PACE_SPEED
	var goal: Vector2 = _route[0] if not _route.is_empty() else _target
	var step := goal - pos
	if step.length() <= v * delta:
		pos = goal
		if not _route.is_empty():
			_route.pop_front()
		elif not happy:
			_target = _pace[1] if _target.is_equal_approx(_pace[0]) else _pace[0]
		else:
			if _rng.randf() < 0.5:
				_rest = _rng.randf_range(1.5, 4.0)
			var pool := water if not water.is_empty() and _rng.randf() < 0.4 else cells
			_go(_spot(pool[_rng.randi() % pool.size()]))
	else:
		pos += step.normalized() * v * delta
		var dx := IsoGrid.project(step).x
		if absf(dx) > 0.01:
			_face = signf(dx)
	pose = "swim" if _in_water() else "walk"
	_phase += delta * (3.0 if happy else 4.0)
	_place()
	queue_redraw()

func _place() -> void:
	position = IsoGrid.project(pos)
	z_index = 2 * roundi(pos.x + pos.y) + 1  # like WalkerView rows: in front of this cell's fence, behind the next

func _draw() -> void:
	Animals.draw(self, id, Vector2.ZERO, _face, pose, _phase, SCALE)
