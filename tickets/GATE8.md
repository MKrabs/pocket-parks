---
id: GATE8
title: Owner replays chapter 1 into the tree after the playtest fixes
status: done
deps: FIX3, FIX4, FIX5, FIX6
area: decision
parent: fixes
human: true
owner: 
since: 2026-11-30T22:49:24
---
## Goal
Close the `fixes` bundle. Fresh park (`./gd run` after moving the save aside), play chapter 1 into the tree.
Then `./tix done GATE8` and `./tix close`. New notes go to the Inbox in tickets/BUNDLES.md.

## Checklist
Fresh park: `mv ~/.local/share/godot/app_userdata/"Pocket Parks"/park.json{,.bak}; ./gd run`

**Clicks (FIX3)**
- [x] With a card or popup open, a click on the map closes it and selects nothing underneath
- [x] The park-name popup closes on a click outside it
- [x] Click one building, then another: the card switches in one click; a click on empty grass closes it
- [x] Claim, Open the gate and other card buttons work on the first click, every time (never reproduced: watch closely)
- [x] Level-up card closes on a click outside, and that click doesn't hit the map

**Small fixes (FIX5)**
- [x] After the gate is repaired, the caretaker stops saying it "has seen better days"
- [x] Builder shed: one button "Carpenter Lv 2" with the XP bar under it, no second row

**Janitors (FIX6)**
- [x] Hire several and let a day run with guests: they spread out, no walking in one clump
- [x] With many janitors the park actually gets clean

**Tree screen (FIX4)**
- [x] Clicking a pin whose card is already open doesn't pop it again
- [x] The first-catch cutscene waits until the tree is closed
- [x] ✦ hub: lines start under the centre circle
- [x] Ribbons animate out and back in when a card opens (no vanishing); the hero ride is unchanged
- [x] The tree doesn't stutter (PERF3 has it just over budget in the headless check)

**Overall**
- [x] No crash and no dead click from a fresh start into the tree

**Not this bundle (known, planned for "Chapter 1 for strangers"):** missions ticking from things already in the park,
"Visit a park" can't be done alone, money below 0, and all of GATE7's clarity notes.
