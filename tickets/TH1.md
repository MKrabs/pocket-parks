---
id: TH1
title: Amusement park theme
status: done
deps: HAB1
area: world
parent: 0.6
human: false
owner: worker-TH1
since: 2026-11-27T08:29:48
---
## Goal
A theme pack in the shape language (CLAUDE.md, Look), every role covered: rollercoasters: a Coaster (3×3 loop track of thin rails with a small car, specialist-only: new **Rides** specialty), Teacups (2×2), Ferris Wheel (2×2, a thin ring with gondolas), a Churro Cart and its variants, balloons and bunting as decor, a ticket arch entrance. Bot parks support it, the Visit picker offers it, and T cycles to it. Variants (VAR1) and unlocks (PRG2) apply.
## Acceptance
`tests/test_themes.gd` covers it. Shot: every building, plus a bot park. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.
> **note:** started before PRG2 (unlocks). Leave gating to PRG2; just add the content.

> **todo 2026-11-27T04:17:44:** usage limit hit; retry after 2026-11-27 08:10:00

> **review 2026-11-27T08:18:20:** Built the amusement theme pack in scripts/themes/amusement.gd, registered in Buildings.themes() as 'amusement' (T order is now zoo, festival, cinema, amusement). Contents: Ticket Arch (entrance), Midway (CLAY path), Coaster (3x3: a raised loop of thin rails on posts, a station in the middle, a car on the front straight; specialty 'rides', mode 'only'), Teacups (2x2, 4 cups round a teapot hub, rides 'faster'), Ferris Wheel (2x2, thin ring with spokes, an A-frame and 8 gondolas, rides 'faster'), Churro Cart, then Sweet Stall (2x1) and Churro Parlour (2x2) as variants (carpenter 'faster'), Balloons and Bunting (decor), Builder Shed. New Rides specialty (R, CORAL, amusement only) in specialties.gd. building_view.gd gets two new shaped kinds, 'wheel' (upright, plane follows half's long axis so it turns with the building) and 'balloons' (3 round balloons on strings), plus a 'rails' ring style: fence code with two close rails and thin STONE posts that stop under them. Bot parks and the Visit picker pick the theme up automatically: the picker shows 3 of the 4 themes, shuffled. Tests: test_themes covers 4 themes, coaster Rides-only, 3x3, churro family, Rides only in amusement. test_bot_park runs amusement too. test_visit_flow now checks 3 distinct themes and that amusement shows up across seeds. ./gd check: all ok (38). One run had a test_avatar timeout (net) that passed on the rerun: flaky, not touched by this diff. Shot: shots/TH1.png via ./gd shot shots/TH1.png 1 res://tests/show_amusement.gd shows every building in a row plus a large amusement bot park, all on screen, colours from the palette. Could not verify: how it looks wrecked (wheel and balloons ignore the wreck amount and just stay standing) and in-game T cycling by hand. Guesses: names, costs, appeal and capacity numbers; the Midway path colour (CLAY); 3 of 4 themes in the picker instead of growing it to 4 offers. Unlock gating left to PRG2 per the note.
