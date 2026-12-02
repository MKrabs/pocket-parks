---
id: TF5
title: Two bugs from reviews: the stalled card's Specialties link misses clicks; Repair the gate needs the broken gate
status: review
deps: 
area: sim
parent: tree
human: false
owner: worker-TF5
since: 2026-12-03T00:34:24
---
## Goal
1. (Owner, NEW5 review) On a stalled site's card, the "Requires [icon] Specialties" link misses clicks.
   InfoCard._process hides it every frame and _building shows it again, so Godot drops the press. Only hide it when the
   card isn't showing a building. Add a test with a real press and release a frame apart.
2. (Owner, NEW2 review) "Repair the gate" is finished by building a second gate. It should count only the repair of the
   original broken gate.

## Acceptance
- A test for each that fails before the fix.
- `./gd check` passes. No show script needed; say in the handoff how the owner sees each fix in `./gd run`.

> **review 2026-12-03T00:34:24:** Both bugs fixed. Each has a test that I ran and saw fail before the fix and pass after it.
1) Link missed clicks: InfoCard._process now hides the link only when the card isn't showing a building (scripts/info_card.gd). _building still decides whether it shows. New tests/test_card_link.gd: a run-down park, a Fountain placed with no Water builder (a stalled site), its card opened, then a real left press and release pushed through root.push_input one frame apart at the link's centre. It checks that action 'unlock' fires and the park tree opens. Before the fix nothing fired.
2) Repair the gate: Goals.done(0) now looks only at entrances in 'old' (the buildings that stood when start_gate opened, ParkTree.before). One of them must still be there and not closed. Before, it checked sim._entrance, which a new gate can take over. tests/test_goals.gd now puts a second park_gate at (2,2) (written straight into map.buildings, since placing needs money, land and the tree) and checks that start_gate stays 'open' and the caretaker still talks about the gate. Before the fix it went 'claimable'.
CHANGELOG: two Fixed lines.
./gd check: every test ok. Some show scripts went over the frame budget, a different set on each run (habitat_card, habitat_items, janitors, specialty_card) while the load average was 14 on 12 cores with other workers running. Run alone with ./gd frame: janitors 3.37/5.48 ms, specialty_card 2.67/5.44 ms, both under budget. The diff adds no per-frame work.
Guess: if a player demolishes the broken gate and builds a new one on the same tile, that counts as repaired (same origin). I left that edge case alone.
How to see it in ./gd run: (1) start a new park, finish chapter 1, place a Fountain with no Water builder, open its card and click 'Requires Specialties' once: the tree opens. (2) on a new park, before repairing, build a second gate: goal 1 stays open; repair the old gate and it becomes claimable.
Not verified by hand: mouse feel in a real window (the test pushes real input events, but headless).
Demo: logic only
