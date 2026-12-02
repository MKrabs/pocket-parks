class_name Goals
extends RefCounted
# The first-start goals (docs/design/game.md → First start): six steps, one at a time, each with a caretaker line.
# They are chapter 1 of the park tree: done() is its goal quests, follow() moves on as its nodes are claimed (the tree
# pays the rewards). Saved with the park.

const LIST := [
	{"text": "Repair the gate",
		"line": "Oh, hello! The gate's seen better days. Click its pin and fix it up?"},
	{"text": "Connect the gate to the path",
		"line": "Lovely! Now fill the holes in the path, so guests can reach the pond."},
	{"text": "Build a snack stand",
		"line": "Guests get peckish. A snack stand beside the path would do nicely."},
	{"text": "Open the gate",
		"line": "All tidy, I think. Shall we open the gate?"},
	{"text": "Plant a tree beside a path",
		"line": "Here they come! A tree by the path makes a stroll sweeter. Press C to see the charm."},
	{"text": "Open the park tree",
		"line": "Everything to come is in your park tree. Click the ✦ by your park's name, or press P."},
]
const CLAIM_LINE := "Well done! Click its pin to claim it."  # the current goal is met but not claimed yet
const FAREWELL := "It's yours now."
const WARNING := "Some guests aren't who they seem. A guard helps."
const ACTORS_DAY := 3  # a new park gets only honest guests before this day
# Theme pack -> [shown name, one of its buildings].
const DIRECTIONS := {"zoo": ["Zoo", "zoo_gate"], "amusement": ["Amusement park", "amu_wheel"],
	"conference": ["Conference", "conf_stage"], "festival": ["Food festival", "fest_truck"], "cinema": ["Cinema park", "cin_big"]}

var step := 0  # index into LIST of the current goal; LIST.size() = all done
var fresh := false  # started as a new park (run-down start); old saves and the finished test park are not
var warned := false  # the caretaker has said WARNING

## Bot friends send no bad actors yet.
func honest_only(day: int) -> bool:
	return fresh and day < ACTORS_DAY

func finished() -> bool:
	return step >= LIST.size()

## Goal `i` is met by the park as it is now. Goal 0 looks only at gates in `old`; the build goals (2, 4) skip buildings at origins in `old`: by default
## the ones already there when the goal's tree node opened.
func done(i: int, map: ParkMap, sim: ParkSim, old: Variant = null) -> bool:
	if old == null:
		old = sim.tree.before.get(ParkTree.DATA["start"].keys()[i], {}) if i < LIST.size() else {}
	match i:
		0: return old.keys().any(func(o: Vector2i) -> bool:  # the broken gate itself, not a new one
			return map.buildings.has(o) and Buildings.get_def(map.buildings[o])["role"] == "entrance" and not sim.closed.has(o))
		1: return not sim._targets.is_empty()  # something open is reachable from the gate along paths
		2: return sim._targets.any(func(t: Dictionary) -> bool: return t["role"] == "shop" and not old.has(t["origin"]))  # on a path
		3: return sim.open
		4: return _decor_by_path(map, old)
		5: return sim.tree.facts.has("book")  # TreeScreen.open() notes it
	return true

## What the caretaker says now: the current goal's line, or CLAIM_LINE once the park already meets it.
func line(map: ParkMap, sim: ParkSim) -> String:
	return CLAIM_LINE if done(step, map, sim) else LIST[step]["line"]

## Ch. 1 of the park tree drives the goals: the step is how many of its nodes are claimed, in order. True if it moved.
func follow(t: ParkTree) -> bool:
	if finished():
		return false
	var n := 0
	for id: String in ParkTree.DATA["start"]:
		if not id in t.claimed:
			break
		n += 1
	if n <= step:
		return false
	step = n
	return true

func state() -> Dictionary:
	return {"step": step, "fresh": fresh, "warned": warned}

## From a saved state; a save without one (from before the goals) has them all done.
static func of(d: Dictionary) -> Goals:
	var g := Goals.new()
	g.step = int(d.get("step", LIST.size()))
	g.fresh = d.get("fresh", false) == true
	g.warned = d.get("warned", false) == true
	return g

static func _decor_by_path(map: ParkMap, old: Dictionary) -> bool:
	for o: Vector2i in map.buildings:
		if old.has(o) or Buildings.get_def(map.buildings[o])["role"] != "decor":
			continue
		for c in map.cells(o):
			for n: Vector2i in [c + Vector2i.LEFT, c + Vector2i.RIGHT, c + Vector2i.UP, c + Vector2i.DOWN]:
				if map.buildings.has(n) and Buildings.get_def(map.buildings[n])["role"] == "path":
					return true
	return false
