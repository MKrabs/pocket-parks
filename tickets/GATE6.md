---
id: GATE6
title: Owner: judge 0.3–0.6 (charm, shapes, habitats, progression, themes)
status: done
deps: HAB3, PRG2, TH1, TH2, TH3
area: decision
parent: 0.6
human: true
owner: 
since: 2026-11-27T18:06:15
---
HUMAN. Play the latest release. Is painting habitats nice or a hassle? Is the charm twist fun and readable? Do the new shapes work? Write the next tickets from here.

## Owner checklist (2026-11-27)
First pass: an otter habitat looked great, but the feel isn't tuned yet (see FEEL1). Still to try:
- [ ] Paint a habitat with each fence type (L shapes, right-drag to remove). Nice, or a hassle on the trackpad?
	- works and placing objecs works too with where and no overlapping
	- the animals can walk in a U shaped place from tip to tip outside of the cage.
	- scrolling inside the side menu from an enclosure or else is wonky: the scroll goes through the menu when at the extremities and zooms the main map zoom
	- hovering the cursor over a menu shows the name of buildings behind it like path or snack cart or trees etc.
	- There are weird artifact issues like wrong z levels and objects clipping half way through the outer barrier or a tree from outside clips under the dome of the airian cage. We would need a way to enable 3D Autotiling / Neighbor-Bitmasking to allow creating lets say a glas dome from multiple pieces like edges, corners, inner corners, faces, etc or a roller coaster that has struts and the main room and these are connected automatically with tracks, or a cinema showroom that is tileable wide with edge pieces etc. 
	- the walls are individual pieces of wall that overshoot and or overlap badly. Is is difficult to have one complex wall or a composition of wall pieces?
- [ ] Decorate one: place, rotate (R), cancel (Esc or right-click), Shift to keep placing, remove an item for half back.
	- rotate work but the block that is "attached to the cursor" is attached from the top corner and not the center of that block. Do you understand?
	- multiple with shift works
- [ ] Watch the animals: happy ones wander and swim, unhappy ones pace or hide. Does comfort read without the card?
	- pausing does not make the animals stop? Why are they not part of the game ticks?
	- I see "only" 2 puffins and "happy and out"
	- Also there should not be an animal selection when there is an animal in the enclosure already. It currently says This habitat has Otters. Is it possible to have multiple different animals in one enclosure?
- [ ] A long habitat card: does scrolling with the mouse or trackpad work?
	- yes
- [ ] Charm: press C, build a lovely and a dull walk, look for the ♥ and ~ marks. Can you tell why?
	- it shows the buildings as ghosts and the paths are different colours. With a random legend Does not show more idk
- [ ] Builders: do they walk the paths in a way that looks natural?
	- yes and when no path then walk best way nice
- [ ] Level up to 4: do the greyed items and the level-up card explain what opens?
	- yes
- [ ] Switch themes with T (amusement, conference, food festival): do the shops read as different buildings?
	- yes
- [ ] The bottom bar: does auto-hide plus the pin feel right in `./gd run`?
	- yes
Then write the next tickets (or mark done with notes).

We can build while the enclosure is being build before its done.

And we should have a better action flow for animals: i dont want to see what is impossible to buy like future ideas like unicorn. These should be collectable or unlockables.

and the game lags for no reason?
> **Claude 2026-11-27:** notes turned into FIX1 (animals inside, pause, ghost centred), FIX2 (panels own the mouse), PERF (lag),
ANI2 (only buyable animals, stocked habitat card), CHV2 (charm view explains), TILE1 (autotiled fences, no clipping).
Open: build during construction?; "only 2 puffins, happy and out"?; mixed species per habitat?

> **done 2026-11-27T18:06:15:** notes turned into FIX1, FIX2, PERF, ANI2, CHV2, TILE1; build during construction is a bug (ANI2); puffins fine; one species
