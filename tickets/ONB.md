---
id: ONB
title: Owner: pick how a new player starts (onboarding)
status: done
deps: 
area: decision
parent: 
human: true
owner: 
since: 2026-11-27T14:30:41
---
HUMAN. Wanted before friends play. Today a new player gets the name+colour card, then a finished zoo, and bot bad actors from second 30.
Options from the brainstorm (2026-11-27): (A) broken park + caretaker guide (Clash of Clans style), (B) inherited empty land,
(C) goal card with 1-3 next goals, (D) systems appear over time (crime, Visit, habitats), (E) ask for the name when it matters
(the gate sign), (F) start as a visitor in a grand park, (G) the first direction choice (TREE) at the end of the tutorial.
Claude's recommendation: A, made light, with C + D + E. Open question: does the start stay a zoo, or is it a neutral basic park (TREE)?
Biomes (BIOME): pick by look at the start; the tutorial is the same in each, only the dressing changes.

> **done 2026-11-27:** owner: build the onboarding. Written up in docs/design/game.md → "First start" (A light + C + D + E).
Default taken: the start stays the zoo on the meadow; TREE/BIOME change only the start map later. Build tickets: ONB1 → ONB2 → ONB3 (in a row, they all touch main.gd).

> **owner 2026-11-27:** the start is a neutral park, not the zoo. Added NEU1 (neutral pack); goal 6 = choose your direction; ONB2 now waits for NEU1.
