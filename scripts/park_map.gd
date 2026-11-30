class_name ParkMap
extends RefCounted
# Pure placement rules: which building covers which cell, and the money counter.

const START_MONEY := 500
const PLOT := 4  # plot side in cells: the 20×20 world is 5×5 plots
const PLOT_PRICE := 200  # the first plot; each one bought adds this again
const START_PLOTS := Rect2i(1, 1, 3, 3)  # in plot coords: the 12×12 centre you start with

var money: int = START_MONEY
var buildings: Dictionary = {}  # origin cell (Vector2i) -> building id
var occupied: Dictionary = {}   # every covered cell -> origin cell
var levels: Dictionary = {}     # origin cell -> level 2..3 (absent = 1)
var rotations: Dictionary = {}  # origin cell -> quarter turns 1..3 (absent = 0)
var xp := 0                     # park XP (ParkLevel); the sim owns it while the day runs, like money
var specialties: Dictionary = {}  # builder shed origin -> Array of Specialties ids its builder picked
var spec_xp: Dictionary = {}  # builder shed origin -> {specialty id -> XP}; kept if a specialty is dropped and re-picked
var owned: Dictionary = {}  # plot coord -> true. Empty = no plots, every cell is yours (bot parks)
var bought := 0  # plots bought beyond the start area
# Painted habitats (docs/design/game.md → Habitats): origin (its smallest cell) -> {cells, fence, animal, items}.
# Each is also a building: buildings[origin] = its fence's habitat id, occupied[cell] = origin for every cell.
var habitats: Dictionary = {}
var tree: ParkTree  # what may be built, upgraded and bought (ParkSim sets its tree here); null = no limits (bot parks)
const HABITAT_MIN := 4
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Your park: own only the start area; the rest is for sale.
func start_small() -> void:
	for x in range(START_PLOTS.position.x, START_PLOTS.end.x):
		for y in range(START_PLOTS.position.y, START_PLOTS.end.y):
			owned[Vector2i(x, y)] = true

static func plot_of(cell: Vector2i) -> Vector2i:
	return Vector2i(floori(cell.x / float(PLOT)), floori(cell.y / float(PLOT)))  # -1 is plot -1, not 0

func owns(cell: Vector2i) -> bool:
	return owned.is_empty() or owned.has(plot_of(cell))

## Not yet owned, inside the world, and sharing an edge with land you own.
func buyable(plot: Vector2i) -> bool:
	if owned.is_empty() or owned.has(plot) or not IsoGrid.in_bounds(plot * PLOT):
		return false
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if owned.has(plot + d):
			return true
	return false

func plot_price() -> int:
	return PLOT_PRICE * (bought + 1)

## A capability from the park tree (building_level, sheds, specialties, plots, variants); no tree = no limit.
func cap(key: String) -> int:
	return tree.cap(key) if tree else 99

## 0 if you may buy another plot now, 1 if it waits for the park tree, -1 if there are no more ever.
func plot_needs() -> int:
	return 0 if bought < cap("plots") else (1 if bought < 5 else -1)

func can_buy(plot: Vector2i) -> bool:
	return buyable(plot) and money >= plot_price() and plot_needs() == 0

func buy(plot: Vector2i) -> bool:
	if not can_buy(plot):
		return false
	money -= plot_price()
	owned[plot] = true
	bought += 1
	return true

func park_level() -> int:
	return ParkLevel.of(xp)

## 0 if a new building `id` may be placed, 1 if it waits for more builder sheds in the park tree, -1 if never.
func shed_needs(id: String) -> int:
	if Buildings.get_def(id)["role"] != "staff":
		return 0
	var n := buildings.values().filter(func(b: String) -> bool: return Buildings.get_def(b)["role"] == "staff").size()
	return 0 if n < cap("sheds") else (1 if n < 4 else -1)

## 1 if building `id` (a gated fence style, a size variant) waits for the park tree, 0 if it's open.
func opens_at(id: String) -> int:
	if Buildings.get_def(id).has("habitat"):
		return 1 if tree and ParkLevel.opens("fences", Buildings.get_def(id)["habitat"]) > 1 and not tree.gives("build", id) else 0
	return 1 if Buildings.family(id).find(id) > cap("variants") else 0

## Building `id` is from a dropped theme: the placed ones keep working, but no new ones and no upgrades.
func frozen(id: String) -> bool:
	return tree != null and not tree.dropped.is_empty() and tree.frozen(id)

## Animal `a` waits for the park tree (one the old levels gated, not yet got from a theme node).
func animal_locked(a: String) -> bool:
	return tree != null and ParkLevel.opens("animals", a) > 1 and not tree.gives("animal", a)

func specs(shed: Vector2i) -> Array:
	return specialties.get(shed, [])

## Specialties the builder at `shed` may show: the ones it has, plus the active theme's while a slot is free. Never locked ones.
func spec_choices(shed: Vector2i) -> Array:
	var free := specs(shed).size() < cap("specialties")
	var offered := Specialties.for_theme(Buildings.active)
	for t: String in tree.themes() if tree else []:  # the park's themes bring their own specialties
		offered += Specialties.for_theme(t)
	return Specialties.ALL.keys().filter(func(s: String) -> bool: return s in specs(shed) or (free and s in offered))

## Pick `s` for the builder at `shed`, or drop it if it already has it. False if no slot is free.
func toggle_specialty(shed: Vector2i, s: String) -> bool:
	var have: Array = specialties.get_or_add(shed, [])
	if s in have:
		have.erase(s)
		return true
	if not s in spec_choices(shed):
		return false
	have.append(s)
	return true

## Footprint size after `rot` quarter turns (3x2 turned once is 2x3).
static func size(id: String, rot := 0) -> Vector2i:
	var fp: Vector2i = Buildings.get_def(id)["footprint"]
	return Vector2i(fp.y, fp.x) if rot % 2 == 1 else fp

## Cells covered by `id` turned `rot` times; `origin` stays the min corner.
static func footprint(id: String, origin: Vector2i, rot := 0) -> Array[Vector2i]:
	var fp := size(id, rot)
	var out: Array[Vector2i] = []
	for x in fp.x:
		for y in fp.y:
			out.append(origin + Vector2i(x, y))
	return out

## Origin that puts `cell` (under the cursor) in the middle of `id`'s footprint turned `rot` times.
## ponytail: even sides have no middle cell; the cursor takes the one just past it (2×2: origin + (1, 1)).
static func anchor(id: String, cell: Vector2i, rot := 0) -> Vector2i:
	return cell - size(id, rot) / 2

func rotation(origin: Vector2i) -> int:
	return rotations.get(origin, 0)

## Cells covered by the building at `origin`.
func cells(origin: Vector2i) -> Array[Vector2i]:
	if habitats.has(origin):
		var out: Array[Vector2i] = []
		out.assign(habitats[origin]["cells"])
		return out
	return footprint(buildings[origin], origin, rotation(origin))

## Cells of `rect` (end exclusive).
static func rect_cells(rect: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			out.append(Vector2i(x, y))
	return out

## A few rectangles that exactly cover `cs` (greedy: widest run from the first free cell, then as many full rows down).
static func rects(cs: Array) -> Array[Rect2i]:
	var left := {}
	for c: Vector2i in cs:
		left[c] = true
	var sorted := cs.duplicate()
	sorted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var out: Array[Rect2i] = []
	for c: Vector2i in sorted:
		if not left.has(c):
			continue
		var w := 1
		while left.has(c + Vector2i(w, 0)):
			w += 1
		var h := 1
		while range(w).all(func(i: int) -> bool: return left.has(c + Vector2i(i, h))):
			h += 1
		var r := Rect2i(c, Vector2i(w, h))
		for k in rect_cells(r):
			left.erase(k)
		out.append(r)
	return out

## Outline of a set of cells: [cell, dir] for every side whose neighbour is outside the set.
static func outline(cs: Array) -> Array:
	var out: Array = []
	for c: Vector2i in cs:
		for d in DIRS:
			if not c + d in cs:
				out.append([c, d])
	return out

## True if `cs` is one 4-connected region.
static func connected(cs: Array) -> bool:
	if cs.is_empty():
		return true
	var seen := {cs[0]: true}
	var todo: Array = [cs[0]]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in DIRS:
			if c + d in cs and not seen.has(c + d):
				seen[c + d] = true
				todo.append(c + d)
	return seen.size() == cs.size()

## The habitat painting `rect` with fence `id` would add to: the one the rectangle overlaps or touches, or
## (-1,-1) for a new one. (-2,-2) if it touches two, or one with another fence (not allowed).
func paint_target(id: String, rect: Rect2i) -> Vector2i:
	var found := Vector2i(-1, -1)
	for c in rect_cells(rect.grow(1)):
		if (c.x == rect.position.x - 1 or c.x == rect.end.x) and (c.y == rect.position.y - 1 or c.y == rect.end.y):
			continue  # diagonal corners don't count as touching
		var o: Variant = occupied.get(c)
		if o == null or not habitats.has(o) or o == found:
			continue
		if found.x >= 0 or buildings[o] != id:
			return Vector2i(-2, -2)
		found = o
	return found

## New cells painting `rect` would add, or [] if any cell can't be painted (not yours, taken, off the map).
func paint_cells(id: String, rect: Rect2i) -> Array[Vector2i]:
	var target := paint_target(id, rect)
	var out: Array[Vector2i] = []
	if target.x == -2:
		return out
	for c in rect_cells(rect):
		if occupied.get(c) == target and target.x >= 0:
			continue
		if not IsoGrid.in_bounds(c) or occupied.has(c) or not owns(c):
			return [] as Array[Vector2i]
		out.append(c)
	if target.x < 0 and out.size() < HABITAT_MIN:
		return [] as Array[Vector2i]
	return out

func can_paint(id: String, rect: Rect2i) -> bool:
	var n := paint_cells(id, rect).size()
	return n > 0 and money >= n * Buildings.get_def(id)["cost"] and opens_at(id) == 0

## Paint `rect` as habitat with fence `id` (new, or added to the one it touches). Returns its origin, or (-1,-1).
func paint(id: String, rect: Rect2i) -> Vector2i:
	if not can_paint(id, rect):
		return Vector2i(-1, -1)
	var add := paint_cells(id, rect)
	money -= add.size() * Buildings.get_def(id)["cost"]
	var target := paint_target(id, rect)
	var cs: Array = add.duplicate()
	if target.x >= 0:
		cs.append_array(habitats[target]["cells"])
	return _set_habitat(target, id, cs)

## Cells right-dragging `rect` would remove: origin -> cells left, or {} if a habitat would split or drop below the
## minimum (it may go to zero: then it's removed).
func unpaint_plan(rect: Rect2i) -> Dictionary:
	var plan := {}
	for c in rect_cells(rect):
		var o: Variant = occupied.get(c)
		if o != null and habitats.has(o) and not plan.has(o):
			plan[o] = habitats[o]["cells"].filter(func(k: Vector2i) -> bool: return not rect.has_point(k))
	for o: Vector2i in plan:
		var left: Array = plan[o]
		if (left.size() > 0 and left.size() < HABITAT_MIN) or not connected(left):
			return {}
	return plan

## Remove habitat cells in `rect`, refunding half their cost. Returns old origin -> new origin ((-1,-1) = gone),
## {} if nothing changed.
func unpaint(rect: Rect2i) -> Dictionary:
	var moved := {}
	var plan := unpaint_plan(rect)
	for o: Vector2i in plan:
		var id: String = buildings[o]
		var left: Array = plan[o]
		money += (habitats[o]["cells"].size() - left.size()) * Buildings.get_def(id)["cost"] / 2
		moved[o] = _set_habitat(o, id, left)
	return moved

## (Re)write habitat `old` ((-1,-1) = new) as `cs`; the origin moves to the smallest cell. Returns it, or (-1,-1) if empty.
func _set_habitat(old: Vector2i, id: String, cs: Array) -> Vector2i:
	var h: Dictionary = habitats.get(old, {"fence": Buildings.get_def(id)["habitat"], "animal": "", "count": 0, "items": []})
	if habitats.has(old):
		for c: Vector2i in habitats[old]["cells"]:
			occupied.erase(c)
		habitats.erase(old)
		buildings.erase(old)
	if cs.is_empty():
		return Vector2i(-1, -1)
	cs.sort()
	h["cells"] = cs
	# ponytail: items on removed cells just go (no refund); the cells' refund is already half
	h["items"] = h.get("items", []).filter(func(it: Dictionary) -> bool: return it["cells"].all(func(c: Vector2i) -> bool: return c in cs))
	var o: Vector2i = cs[0]
	habitats[o] = h
	buildings[o] = id
	for c: Vector2i in cs:
		occupied[c] = o
	return o

func fits(id: String, cell: Vector2i, rot := 0) -> bool:
	for c in footprint(id, cell, rot):
		if not IsoGrid.in_bounds(c) or occupied.has(c) or not owns(c):
			return false
	return true

## True if some in-bounds footprint cell is land you don't own (the ghost says so).
func on_unowned(id: String, cell: Vector2i, rot := 0) -> bool:
	return footprint(id, cell, rot).any(func(c: Vector2i) -> bool: return IsoGrid.in_bounds(c) and not owns(c))

func can_place(id: String, cell: Vector2i, rot := 0) -> bool:
	return fits(id, cell, rot) and money >= Buildings.get_def(id)["cost"] and shed_needs(id) == 0 and opens_at(id) == 0 and not frozen(id)

func place(id: String, cell: Vector2i, rot := 0) -> bool:
	if not can_place(id, cell, rot):
		return false
	money -= Buildings.get_def(id)["cost"]
	buildings[cell] = id
	if rot % 4 != 0:
		rotations[cell] = rot % 4
	for c in footprint(id, cell, rot):
		occupied[c] = cell
	return true

## Removes the whole building covering `cell`, refunds half of all it cost (upgrades too), or `back` if given.
## False if the cell is empty.
func remove_at(cell: Vector2i, back := -1) -> bool:
	if not occupied.has(cell):
		return false
	var origin: Vector2i = occupied[cell]
	for c in cells(origin):
		occupied.erase(c)
	money += refund(origin) if back < 0 else back
	buildings.erase(origin)
	levels.erase(origin)
	rotations.erase(origin)
	specialties.erase(origin)
	habitats.erase(origin)
	spec_xp.erase(origin)
	return true

## What removing the building at `origin` gives back: half of all it cost (1×, +1×, +2× per level).
func refund(origin: Vector2i) -> int:
	var cost: int = Buildings.get_def(buildings[origin])["cost"] * (habitats[origin]["cells"].size() if habitats.has(origin) else 1)
	for it: Dictionary in habitats.get(origin, {}).get("items", []):  # a habitat's decor goes with it
		cost += Animals.ITEMS[it["id"]]["cost"]
	return cost * (1 + (level(origin) - 1) * level(origin) / 2) / 2

func level(origin: Vector2i) -> int:
	return levels.get(origin, 1)

## Price of the next level (level 2 = 1× cost, level 3 = 2×), or -1 if this can't be upgraded.
## Why animal `a` can't be bought for habitat `o` ("" = it can): one species per habitat, up to Animals.MAX.
func animal_block(o: Vector2i, a: String) -> String:
	var h: Dictionary = habitats.get(o, {})
	if h.is_empty() or not a in Animals.picker(h["fence"]):
		return "Not for this fence"
	if animal_locked(a):
		return "Unlocks in the park tree"
	if h["animal"] != "" and h["animal"] != a and h.get("count", 0) > 0:
		return "This habitat has %ss" % Animals.ALL[h["animal"]]["name"]
	if h.get("count", 0) >= Animals.MAX:
		return "Full: %d is plenty" % Animals.MAX
	if money < Animals.ALL[a]["price"]:
		return "Need $%d more" % (Animals.ALL[a]["price"] - money)
	return ""

## The animals the habitat card offers for `fence`: its picker, unlocked ones only (locked ones come on the level-up card).
func offer(fence: String) -> Array:
	return Animals.picker(fence).filter(func(a: String) -> bool: return not animal_locked(a))

## Buy one animal `a` into habitat `o`. False if animal_block says no.
func buy_animal(o: Vector2i, a: String) -> bool:
	if animal_block(o, a) != "":
		return false
	money -= Animals.ALL[a]["price"]
	habitats[o]["animal"] = a
	habitats[o]["count"] = habitats[o].get("count", 0) + 1
	return true

## Why decor item `id` can't go at `cell` turned `rot` in habitat `o` ("" = it can): inside it, on free cells, paid.
func item_block(o: Vector2i, id: String, cell: Vector2i, rot := 0) -> String:
	if not habitats.has(o):
		return "Not a habitat"
	for c in footprint(id, cell, rot):
		if not c in habitats[o]["cells"]:
			return "Inside the habitat only"
		if item_at(o, c) >= 0:
			return "Something's already there"
	var cost: int = Animals.ITEMS[id]["cost"]
	return "Need $%d more" % (cost - money) if money < cost else ""

## Place decor item `id` in habitat `o`. False if item_block says no.
func place_item(o: Vector2i, id: String, cell: Vector2i, rot := 0) -> bool:
	if item_block(o, id, cell, rot) != "":
		return false
	money -= Animals.ITEMS[id]["cost"]
	habitats[o]["items"].append({"id": id, "cells": footprint(id, cell, rot), "turn": rot % 4})
	return true

## Index of habitat `o`'s item covering `cell`, or -1.
func item_at(o: Vector2i, cell: Vector2i) -> int:
	var its: Array = habitats.get(o, {}).get("items", [])
	for i in its.size():
		if cell in its[i]["cells"]:
			return i
	return -1

## Remove habitat `o`'s item `i`, refunding half its cost. False if there's no such item.
func remove_item(o: Vector2i, i: int) -> bool:
	var its: Array = habitats.get(o, {}).get("items", [])
	if i < 0 or i >= its.size():
		return false
	money += Animals.ITEMS[its[i]["id"]]["cost"] / 2
	its.remove_at(i)
	return true

func upgrade_cost(origin: Vector2i) -> int:
	if not buildings.has(origin) or not Buildings.upgradable(buildings[origin]) or level(origin) >= Buildings.MAX_LEVEL:
		return -1
	return Buildings.get_def(buildings[origin])["cost"] * level(origin)

## 1 if the next upgrade waits for the park tree, 0 if the tree already allows it.
func upgrade_needs(origin: Vector2i) -> int:
	return 0 if level(origin) < cap("building_level") else 1

func can_upgrade(origin: Vector2i) -> bool:
	var c := upgrade_cost(origin)
	return c >= 0 and money >= c and upgrade_needs(origin) == 0 and not frozen(buildings[origin])

func upgrade(origin: Vector2i) -> bool:
	if not can_upgrade(origin):
		return false
	money -= upgrade_cost(origin)
	levels[origin] = level(origin) + 1
	return true

## Draw order key: x+y of the footprint's front (largest) corner.
static func depth(id: String, origin: Vector2i, rot := 0) -> int:
	var fp := size(id, rot)
	return origin.x + origin.y + fp.x + fp.y - 2
