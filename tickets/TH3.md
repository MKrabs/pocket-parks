---
id: TH3
title: Food festival in full
status: done
deps: HAB1
area: world
parent: 0.6
human: false
owner: worker-TH3
since: 2026-11-27T08:36:40
---
## Goal
A theme pack in the shape language (CLAUDE.md, Look), every role covered: grow today's small pack: more stalls with variants, a Picnic Lawn (area, like a mini habitat without animals, if HAB1 makes that easy, otherwise a 3×3), string lights, a Bandstand, and a Grill specialty for the Big Grill. Bot parks support it, the Visit picker offers it, and T cycles to it. Variants (VAR1) and unlocks (PRG2) apply.
## Acceptance
`tests/test_themes.gd` covers it. Shot: every building, plus a bot park. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.
> **note:** started before PRG2 (unlocks). Leave gating to PRG2; just add the content.

> **review 2026-11-27T08:19:34:** Built: festival pack grown in scripts/themes/festival.gd: Bandstand (2x2 attraction, stepped roof on slim posts), String Lights (1x1 decor, new shaped kind 'lights' = two poles + one sagging wire with pastel bulbs, BuildingView._lights), Picnic Lawn (fest_lawn: painted like a habitat via HAB1, new fence style 'hedge' = low continuous MOSS strip, LAWN floor + a few picnic blankets, in habitat_view.gd; new Palette.LAWN), two new shop families x3 sizes (Lemonade Stand/Juice Bar/Tea Tent, Candy-floss Cart/Waffle Stand/Cake Pavilion), new festival specialty 'grill' (Specialties.ALL, glyph G, CORAL); Big Grill is now grill-only. Festival shops/stage/bandstand/shed got carpenter 'faster', lantern tree + lawn landscaper 'faster'. Bot parks: no code change, they already paint any habitat-keyed def, so festival parks now paint 1-2 lawns (test_bot_park updated). Visit picker and T already iterate Buildings.themes(), unchanged. tests/test_themes.gd: festival has the new ids, lawn is hedge-painted, 3 stall families of 3 with rising price, grill is festival-only, Big Grill requires it. tests/show_buildings.gd now wraps rows and draws habitat defs as a 3x2 patch (zoo showcase benefits too). ./gd check: all ok. Shots: show_festival.gd shows all 18 festival buildings incl. the lawn, look soft/pastel, nothing overlapping; show_bot_parks.gd shows a large festival bot park with a hedged lawn and string lights (the right park is partly cut off by the existing showcase layout, pre-existing). Not verified: painting a lawn by mouse in a live game, and how HAB2's animal picker will treat a hedge lawn (should exclude it). Guesses: lawn costs 12/cell, appeal/capacity 1 per cell like habitats; Grill is mode 'only' (like Projection for Big Screen), so a festival park needs a Grill builder for the Big Grill; stall names/prices are mine. Unlock gating left to PRG2 per note.
