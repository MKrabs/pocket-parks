class_name ParkLevel
# Park level (docs/design/game.md → Park level): XP from guests fills a ring; each level unlocks things.

const XP_SERVED := 1  # a guest finished their first visit
const XP_HAPPY := 1   # bonus when a guest leaves happy
const HAPPY := 60.0   # mood at or above this on the way out counts as happy (same as the HUD's happy face)
# Total XP needed to reach level i + 1 (index 0 = level 1).
const THRESHOLDS := [0, 30, 80, 150, 250, 380, 550, 760, 1000, 1300]
const MAX := 10
# The fences and animals park levels opened in 0.5.0. Since the park tree (0.8) these only say which ones the tree
# gates (ParkMap.opens_at, animal_locked); the caps come from ParkTree.cap.
const UNLOCKS := {
	2: {"fences": ["glass"], "animals": ["capybara"]},
	3: {"fences": ["wall"], "animals": ["klipspringer"]},
	4: {"fences": ["net"], "animals": ["hornbill"]},
	5: {"animals": ["platypus"]},
	6: {"animals": ["takin"]},
	8: {"animals": ["shoebill"]},
}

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

## Park level where `name` in list `key` (fences, animals) opened: 1 if it isn't listed.
static func opens(key: String, name: String) -> int:
	for l: int in UNLOCKS:
		if name in UNLOCKS[l].get(key, []):
			return l
	return 1
