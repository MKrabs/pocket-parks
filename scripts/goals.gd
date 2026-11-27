class_name Goals
extends RefCounted
# The first-start goals (docs/design/game.md → First start): six steps, one at a time, each with a reward and a
# caretaker line. Pure logic: done() reads the map and the sim, check() pays and moves on. Saved with the park.

const LIST := [
	{"text": "Repair the gate", "money": 50,
		"line": "Oh, hello! The gate's seen better days. Click its pin and fix it up?"},
	{"text": "Connect the gate to the path", "xp": 10,
		"line": "Lovely! Now fill the holes in the path, so guests can reach the pond."},
	{"text": "Build a snack stand", "money": 60,
		"line": "Guests get peckish. A snack stand beside the path would do nicely."},
	{"text": "Open the gate", "xp": 20,
		"line": "All tidy, I think. Shall we open the gate?"},
	{"text": "Plant a tree beside a path", "money": 50,
		"line": "Here they come! A tree by the path makes a stroll sweeter. Press C to see the charm."},
	{"text": "Choose your direction", "xp": 30,
		"line": "This park could become anything. What do you dream of?"},
]
const FAREWELL := "It's yours now."
const WARNING := "Some guests aren't who they seem. A guard helps."
const ACTORS_DAY := 3  # a new park gets only honest guests before this day
# Theme pack -> [shown name, one of its buildings for the picker].
const DIRECTIONS := {"zoo": ["Zoo", "zoo_gate"], "amusement": ["Amusement park", "amu_wheel"],
	"conference": ["Conference", "conf_stage"], "festival": ["Food festival", "fest_truck"], "cinema": ["Cinema park", "cin_big"]}

var step := 0  # index into LIST of the current goal; LIST.size() = all done
var direction := ""  # the theme picked in goal 6
var fresh := false  # started as a new park (run-down start); old saves and the finished test park are not
var warned := false  # the caretaker has said WARNING

## Bot friends send no bad actors yet.
func honest_only(day: int) -> bool:
	return fresh and day < ACTORS_DAY

func finished() -> bool:
	return step >= LIST.size()

## Goal `i` is met by the park as it is now.
func done(i: int, map: ParkMap, sim: ParkSim) -> bool:
	match i:
		0: return sim._entrance.x >= 0 and not sim.closed.has(sim._entrance)
		1: return not sim._targets.is_empty()  # something open is reachable from the gate along paths
		2: return sim._targets.any(func(t: Dictionary) -> bool: return t["role"] == "shop")  # built, on a path
		3: return sim.open
		4: return _decor_by_path(map)
		5: return direction != ""
	return true

## The current goal is met: pay its reward into the sim and move on. True if it did.
func check(map: ParkMap, sim: ParkSim) -> bool:
	if finished() or not done(step, map, sim):
		return false
	sim.money += LIST[step].get("money", 0)
	sim.xp += LIST[step].get("xp", 0)
	step += 1
	return true

## Goal 6: switch the build bar to `theme`; what's built stays.
func choose(theme: String) -> void:
	Buildings.use(theme)
	direction = theme

## Skip: every goal counts as done, no rewards. The park opens (nobody could open it otherwise).
func skip(sim: ParkSim) -> void:
	step = LIST.size()
	sim.open_park()

func reward_text(i: int) -> String:
	return "$%d" % LIST[i]["money"] if LIST[i].has("money") else "%d XP" % LIST[i]["xp"]

func state() -> Dictionary:
	return {"step": step, "direction": direction, "fresh": fresh, "warned": warned}

## From a saved state; a save without one (from before the goals) has them all done.
static func of(d: Dictionary) -> Goals:
	var g := Goals.new()
	g.step = int(d.get("step", LIST.size()))
	g.direction = str(d.get("direction", ""))
	g.fresh = d.get("fresh", false) == true
	g.warned = d.get("warned", false) == true
	return g

static func _decor_by_path(map: ParkMap) -> bool:
	for o: Vector2i in map.buildings:
		if Buildings.get_def(map.buildings[o])["role"] != "decor":
			continue
		for c in map.cells(o):
			for n: Vector2i in [c + Vector2i.LEFT, c + Vector2i.RIGHT, c + Vector2i.UP, c + Vector2i.DOWN]:
				if map.buildings.has(n) and Buildings.get_def(map.buildings[n])["role"] == "path":
					return true
	return false
