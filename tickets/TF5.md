---
id: TF5
title: Two bugs from reviews: the stalled card's Specialties link misses clicks; Repair the gate needs the broken gate
status: todo
deps: 
area: sim
parent: tree
human: false
owner: 
since: 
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
