class_name ParkTree
extends RefCounted
# The park tree (docs/design/game.md → The park tree). Pure logic, saved with the park: a 5-point gate checklist, then
# up to two themes, each with 3 tiers of nodes bought with tree points (one per park level). update() reads the map.

const MOOD := 70.0  # gate 3: a day's average guest mood at or above this
const MAX_THEMES := 2
const GATE := [
	"3 different buildings at level 2",
	"6 different building types in the park",
	"A day with an average guest mood of 70 or more",
	"A thief you sent gets away with loot",
	"Catch a bad actor in your own park",
]
const GATE_ROLES := ["attraction", "shop", "decor"]  # gate 2 counts these (the start park already has a gate, path, shed)

# Theme -> its 3 tiers. A tier: "check" (conditions that open it; tier 1's is empty, it opens when the theme starts)
# and "nodes" (id -> name, cost, builds = building ids, animals = Animals ids). A tier without nodes never opens
# (tier 3, designed later: TIER3). Conditions, see met(): types (n different of ids), count (n buildings of ids),
# level (one of ids at level lv), species (n species in habitats), comfort (a habitat at comfort n).
const THEMES := {
	"zoo": [
		{"check": [], "nodes": {
			"zoo_gate": {"name": "Zoo Gate", "cost": 1, "builds": ["zoo_gate", "path", "builder_shed"]},
			"habitat": {"name": "Wood-fence Habitat", "cost": 1, "builds": ["habitat"], "animals": ["capybara", "red_panda", "klipspringer"]},
			"pond": {"name": "Pond", "cost": 1, "builds": ["pond"]},
			"snacks": {"name": "Snack Cart", "cost": 1, "builds": ["snack_stand"]},
			"garden": {"name": "Trees & Fountain", "cost": 1, "builds": ["tree", "fountain"]},
		}},
		{"check": [
			{"text": "3 animal species", "kind": "species", "n": 3},
			{"text": "A habitat at comfort 80", "kind": "comfort", "n": 80},
			{"text": "A habitat at level 2", "kind": "level", "lv": 2, "ids": ["habitat"]},
		], "nodes": {
			"glass": {"name": "Glass Habitat", "cost": 2, "builds": ["habitat_glass"], "animals": ["otter", "platypus"]},
			"wall": {"name": "Wall Habitat", "cost": 2, "builds": ["habitat_wall"], "animals": ["takin"]},
			"net": {"name": "Aviary", "cost": 3, "builds": ["habitat_net"], "animals": ["puffin", "hornbill", "shoebill"]},
			"diners": {"name": "Hot Dogs & Burgers", "cost": 2, "builds": ["hotdog_stand", "burger_diner"]},
		}},
		{"check": [], "nodes": {}},
	],
	"festival": [
		{"check": [], "nodes": {
			"arch": {"name": "Festival Arch", "cost": 1, "builds": ["fest_arch", "fest_boardwalk", "fest_shed"]},
			"band": {"name": "Bandstand", "cost": 1, "builds": ["fest_band"]},
			"lawn": {"name": "Picnic Lawn", "cost": 1, "builds": ["fest_lawn"]},
			"stalls": {"name": "Food Truck & Stalls", "cost": 1, "builds": ["fest_truck", "fest_lemon", "fest_floss"]},
			"lights": {"name": "Lanterns & Lights", "cost": 1, "builds": ["fest_lantern", "fest_lights"]},
		}},
		{"check": [
			{"text": "3 different stalls", "kind": "types", "n": 3, "ids": ["fest_truck", "fest_lemon", "fest_floss"]},
			{"text": "6 lanterns or string lights", "kind": "count", "n": 6, "ids": ["fest_lantern", "fest_lights"]},
			{"text": "A bandstand at level 2", "kind": "level", "lv": 2, "ids": ["fest_band"]},
		], "nodes": {
			"stage": {"name": "Stage", "cost": 3, "builds": ["fest_stage"]},
			"grill": {"name": "Big Grill", "cost": 2, "builds": ["fest_grill"]},
			"trucks": {"name": "Taco Truck & Food Hall", "cost": 2, "builds": ["fest_taco", "fest_hall"]},
			"drinks": {"name": "Juice Bar & Tea Tent", "cost": 2, "builds": ["fest_juice", "fest_tea"]},
			"sweets": {"name": "Waffles & Cake", "cost": 2, "builds": ["fest_waffle", "fest_cake"]},
		}},
		{"check": [], "nodes": {}},
	],
	"cinema": [
		{"check": [], "nodes": {
			"booth": {"name": "Ticket Booth", "cost": 1, "builds": ["cin_booth", "cin_carpet", "cin_shed"]},
			"room": {"name": "Screen Room", "cost": 1, "builds": ["cin_room"]},
			"popcorn": {"name": "Popcorn Stand", "cost": 1, "builds": ["cin_popcorn"]},
			"decor": {"name": "Posters & Palms", "cost": 1, "builds": ["cin_poster", "cin_palm"]},
		}},
		{"check": [
			{"text": "2 screen rooms", "kind": "count", "n": 2, "ids": ["cin_room"]},
			{"text": "4 posters or palms", "kind": "count", "n": 4, "ids": ["cin_poster", "cin_palm"]},
			{"text": "A popcorn stand at level 2", "kind": "level", "lv": 2, "ids": ["cin_popcorn"]},
		], "nodes": {
			"big": {"name": "Big Screen", "cost": 3, "builds": ["cin_big"]},
			"lobby": {"name": "Candy Bar & Lobby Café", "cost": 2, "builds": ["cin_candy", "cin_cafe"]},
		}},
		{"check": [], "nodes": {}},
	],
	"amusement": [
		{"check": [], "nodes": {
			"arch": {"name": "Ticket Arch", "cost": 1, "builds": ["amu_arch", "amu_path", "amu_shed"]},
			"teacups": {"name": "Teacups", "cost": 1, "builds": ["amu_teacups"]},
			"churro": {"name": "Churro Cart", "cost": 1, "builds": ["amu_churro"]},
			"decor": {"name": "Balloons & Bunting", "cost": 1, "builds": ["amu_balloons", "amu_bunting"]},
		}},
		{"check": [
			{"text": "2 teacup rides", "kind": "count", "n": 2, "ids": ["amu_teacups"]},
			{"text": "6 balloons or bunting", "kind": "count", "n": 6, "ids": ["amu_balloons", "amu_bunting"]},
			{"text": "A churro cart at level 2", "kind": "level", "lv": 2, "ids": ["amu_churro"]},
		], "nodes": {
			"wheel": {"name": "Ferris Wheel", "cost": 2, "builds": ["amu_wheel"]},
			"coaster": {"name": "Coaster", "cost": 3, "builds": ["amu_coaster"]},
			"sweets": {"name": "Sweet Stall & Parlour", "cost": 2, "builds": ["amu_sweets", "amu_parlour"]},
		}},
		{"check": [], "nodes": {}},
	],
	"conference": [
		{"check": [], "nodes": {
			"desk": {"name": "Registration Desk", "cost": 1, "builds": ["conf_desk", "conf_carpet", "conf_shed"]},
			"booth": {"name": "Booth", "cost": 1, "builds": ["conf_booth"]},
			"coffee": {"name": "Coffee Bar", "cost": 1, "builds": ["conf_coffee"]},
			"decor": {"name": "Plants & Banners", "cost": 1, "builds": ["conf_plant", "conf_banner"]},
		}},
		{"check": [
			{"text": "3 booths", "kind": "count", "n": 3, "ids": ["conf_booth"]},
			{"text": "4 plants or banners", "kind": "count", "n": 4, "ids": ["conf_plant", "conf_banner"]},
			{"text": "A coffee bar at level 2", "kind": "level", "lv": 2, "ids": ["conf_coffee"]},
		], "nodes": {
			"stage": {"name": "Main Stage", "cost": 3, "builds": ["conf_stage"]},
			"expo": {"name": "Expo Stand & Pavilion", "cost": 2, "builds": ["conf_expo", "conf_pavilion"]},
		}},
		{"check": [], "nodes": {}},
	],
}

# Gate conditions the map can't show, noted as they happen.
var got_away := false  # gate 4: set only once the player closed the notice about it
var got_away_pending := ""  # the park a thief we sent got away from, until GotAwayNotice has told us ("" = none)
var caught := false  # gate 5
var good_day := false  # gate 3
var opened := false  # every gate condition met once; stays open
var themes: Array[String] = []  # active themes, first one first
var tiers: Dictionary = {}  # theme -> highest open tier (1..3)
var owned: Dictionary = {}  # theme -> Array of bought node ids
var dropped: Array[String] = []  # themes given up: their buildings are frozen

## A park day ended with this average guest mood.
func note_day(mood: float) -> void:
	good_day = good_day or mood >= MOOD

## A thief we sent got away from `host`'s park: the notice is owed (once; never again after it was seen).
func escaped(host: String) -> void:
	if not got_away:
		got_away_pending = host

## The player closed the notice: now it counts.
func seen_escape() -> void:
	if got_away_pending != "":
		got_away = true
		got_away_pending = ""

## Gate condition `i` (index into GATE) is met.
func gate(i: int, map: ParkMap) -> bool:
	match i:
		0: return _ids(map, 2).size() >= 3
		1: return _ids(map, 1).filter(func(id: String) -> bool: return Buildings.get_def(id)["role"] in GATE_ROLES).size() >= 6
		2: return good_day
		3: return got_away
		4: return caught
	return false

## Open the gate and any tier whose checklist is met. Call after the park changes; cheap enough per second.
func update(map: ParkMap) -> void:
	opened = opened or range(GATE.size()).all(func(i: int) -> bool: return gate(i, map))
	for t in themes:
		while tiers[t] < 3 and not THEMES[t][tiers[t]]["nodes"].is_empty() \
				and THEMES[t][tiers[t]]["check"].all(func(c: Dictionary) -> bool: return met(c, map)):
			tiers[t] += 1

## Tier condition `c` is met by the map.
static func met(c: Dictionary, map: ParkMap) -> bool:
	match c["kind"]:
		"types": return _ids(map, 1).filter(func(id: String) -> bool: return id in c["ids"]).size() >= c["n"]
		"count": return map.buildings.values().filter(func(id: String) -> bool: return id in c["ids"]).size() >= c["n"]
		"level": return _ids(map, c["lv"]).any(func(id: String) -> bool: return id in c["ids"])
		"species":
			var seen := {}
			for h: Dictionary in map.habitats.values():
				if h.get("animal", "") != "" and h.get("count", 0) > 0:
					seen[h["animal"]] = true
			return seen.size() >= c["n"]
		"comfort":
			return map.habitats.values().any(func(h: Dictionary) -> bool:
				return h.get("animal", "") != "" and h.get("count", 0) > 0 and Animals.comfort(h["animal"], h) >= c["n"])
	return false

## Distinct building ids in the map at level `lv` or higher.
static func _ids(map: ParkMap, lv: int) -> Array:
	var out := {}
	for o: Vector2i in map.buildings:
		if map.levels.get(o, 1) >= lv:
			out[map.buildings[o]] = true
	return out.keys()

## Tree points left at park level `level` (one per level, minus the nodes bought).
func points(level: int) -> int:
	var spent := 0
	for t: String in owned:
		for n: String in owned[t]:
			spent += node(t, n)["cost"]
	return level - spent

## Node `n` of theme `t` with its "tier" (1..3), or {}.
static func node(t: String, n: String) -> Dictionary:
	for i in THEMES[t].size():
		if THEMES[t][i]["nodes"].has(n):
			var d: Dictionary = THEMES[t][i]["nodes"][n].duplicate()
			d["tier"] = i + 1
			return d
	return {}

## Theme `t` can start now: the gate is open, a slot is free, and any first theme is at tier 2.
func can_start(t: String) -> bool:
	return opened and THEMES.has(t) and not t in themes and themes.size() < MAX_THEMES \
		and (themes.is_empty() or tiers[themes[0]] >= 2)

func start(t: String) -> bool:
	if not can_start(t):
		return false
	themes.append(t)
	tiers[t] = 1
	owned[t] = []
	dropped.erase(t)
	return true

func can_buy(t: String, n: String, level: int) -> bool:
	var d := node(t, n) if THEMES.has(t) else {}
	return t in themes and not d.is_empty() and d["tier"] <= tiers[t] and not n in owned[t] and points(level) >= d["cost"]

func buy(t: String, n: String, level: int) -> bool:
	if not can_buy(t, n, level):
		return false
	owned[t].append(n)
	return true

## Give up theme `t`: its progress resets (the points come back) and its buildings freeze.
func drop(t: String) -> void:
	if not t in themes:
		return
	themes.erase(t)
	tiers.erase(t)
	owned.erase(t)
	if not t in dropped:
		dropped.append(t)

## Building `id` belongs to a dropped theme and no active theme's bought node builds it: it keeps working, but no new
## ones and no upgrades.
func frozen(id: String) -> bool:
	var of_dropped := dropped.any(func(t: String) -> bool: return _builds(t, id, false))
	return of_dropped and not themes.any(func(t: String) -> bool: return _builds(t, id, true))

## Some node of theme `t` (only bought ones if `bought`) builds `id`.
func _builds(t: String, id: String, bought: bool) -> bool:
	for tier: Dictionary in THEMES[t]:
		for n: String in tier["nodes"]:
			if id in tier["nodes"][n]["builds"] and (not bought or n in owned[t]):
				return true
	return false

func state() -> Dictionary:
	return {"got_away": got_away, "got_away_pending": got_away_pending, "caught": caught, "good_day": good_day, "opened": opened, "themes": themes.duplicate(),
		"tiers": tiers.duplicate(), "owned": owned.duplicate(true), "dropped": dropped.duplicate()}

## A tree from state(); unknown themes and nodes are dropped, so an older or newer save still loads.
static func of(d: Dictionary) -> ParkTree:
	var p := ParkTree.new()
	p.got_away = d.get("got_away", false) == true
	p.got_away_pending = str(d.get("got_away_pending", ""))
	p.caught = d.get("caught", false) == true
	p.good_day = d.get("good_day", false) == true
	p.opened = d.get("opened", false) == true
	for t: Variant in d.get("themes", []):
		if t is String and THEMES.has(t) and not t in p.themes and p.themes.size() < MAX_THEMES:
			p.themes.append(t)
			p.tiers[t] = clampi(int(d.get("tiers", {}).get(t, 1)), 1, 3)
			p.owned[t] = d.get("owned", {}).get(t, []).filter(func(n: Variant) -> bool: return n is String and not node(t, n).is_empty())
	for t: Variant in d.get("dropped", []):
		if t is String and THEMES.has(t) and not t in p.themes:
			p.dropped.append(t)
	return p
