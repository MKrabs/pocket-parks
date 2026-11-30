class_name ParkLevel
# Park level (docs/design/game.md → Park level): XP from guests fills a ring; each level unlocks things.

const XP_SERVED := 1  # a guest finished their first visit
const XP_HAPPY := 1   # bonus when a guest leaves happy
const HAPPY := 60.0   # mood at or above this on the way out counts as happy (same as the HUD's happy face)
# Total XP needed to reach level i + 1 (index 0 = level 1).
const THRESHOLDS := [0, 30, 80, 150, 250, 380, 550, 760, 1000, 1300]
const MAX := 10
# What park levels opened in 0.5.0. Since the park tree (0.8) these only say what an old save already had
# (ParkTree.migrated) and which fences and animals the tree gates (ParkMap.opens_at, animal_locked); the caps come
# from ParkTree.cap. `plots` = land plots beyond the start area, `variants` = the biggest size variant (index in
# Buildings.family: 1 = the 2×1, 2 = the 2×2), `fences` / `animals` = what opened there.
const UNLOCKS := {
	2: {"building_level": 2, "plots": 1, "variants": 1, "fences": ["glass"], "animals": ["capybara"]},
	3: {"sheds": 2, "fences": ["wall"], "animals": ["klipspringer"]},
	4: {"building_level": 3, "plots": 2, "variants": 2, "fences": ["net"], "animals": ["hornbill"]},
	5: {"sheds": 3, "animals": ["platypus"]},
	6: {"specialties": 2, "plots": 3, "animals": ["takin"]},
	7: {"sheds": 4},
	8: {"plots": 4, "animals": ["shoebill"]},
	10: {"plots": 5},
}
const BASE := {"building_level": 1, "sheds": 1, "specialties": 1, "plots": 0, "variants": 0}

static func of(xp: int) -> int:
	var lv := 1
	while lv < MAX and xp >= THRESHOLDS[lv]:
		lv += 1
	return lv

## 0..1 of the way from this level to the next (1 at the max level).
static func progress(xp: int) -> float:
	var lv := of(xp)
	if lv >= MAX:
		return 1.0
	return float(xp - THRESHOLDS[lv - 1]) / (THRESHOLDS[lv] - THRESHOLDS[lv - 1])

## The value of `key` (building_level, sheds, specialties, plots) at park level `lv`.
static func cap(key: String, lv: int) -> int:
	var v: int = BASE[key]
	for l: int in UNLOCKS:
		if l <= lv and UNLOCKS[l].has(key):
			v = UNLOCKS[l][key]
	return v

## Park level where `name` in list `key` (fences, animals) opened: 1 if it isn't listed.
static func opens(key: String, name: String) -> int:
	for l: int in UNLOCKS:
		if name in UNLOCKS[l].get(key, []):
			return l
	return 1
