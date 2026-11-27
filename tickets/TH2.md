---
id: TH2
title: Conference theme
status: done
deps: HAB1
area: world
parent: 0.6
human: false
owner: worker-TH2
since: 2026-11-27T08:31:13
---
## Goal
A theme pack in the shape language (CLAUDE.md, Look), every role covered: booths: a Main Stage (3×2), Booth (1×1) and variants Expo Stand (2×1) / Pavilion (2×2), a Coffee Bar, plants and banners as decor, a registration-desk entrance; a **Tech** specialty for the Main Stage. Bot parks support it, the Visit picker offers it, and T cycles to it. Variants (VAR1) and unlocks (PRG2) apply.
## Acceptance
`tests/test_themes.gd` covers it. Shot: every building, plus a bot park. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.
> **note:** started before PRG2 (unlocks). Leave gating to PRG2; just add the content.

> **todo 2026-11-27T04:17:45:** usage limit hit; retry after 2026-11-27 08:10:00

> **review 2026-11-27T08:13:57:** Built: scripts/themes/conference.gd (ConferenceTheme) with Registration Desk (entrance: arch over two badge desks), Carpet (path), Main Stage 3x2 (attraction, Tech-only: platform, back wall + screen, speakers, lectern), Booth 1x1 / Expo Stand 2x1 / Pavilion 2x2 (one attraction variant family, carpenter faster), Coffee Bar (shop 1x1), Office Plant + Roll-up Banner (decor), Builder Shed. Registered in Buildings.themes() (T order zoo>festival>cinema>conference), Tech specialty in specialties.gd (conference-only, CLAY, glyph T). Tests: test_themes (4 themes, stage 3x2, Tech scoping, booth family), test_bot_park now loops all themes, test_visit_flow: 3 distinct themes + every theme comes up over 8 seeds. Showcase tests/show_conference.gd. CHANGELOG Added line. ./gd check: all ok. Shot shots/TH2.png (./gd shot shots/TH2.png 1 res://tests/show_conference.gd): all 11 buildings in a row, clean pastel squircles, and a large conference bot park with stages, booths, coffee, plants and banners along carpet paths. Guesses: (1) booths are ATTRACTIONS with the size variants (visitors browse them), Coffee Bar is the single shop with no variants; (2) Main Stage is Tech 'only' like the cinema Big Screen, so booths are the attractions you can build without a specialist; (3) Visit still offers 3 parks, so with 4 themes each offer set shows 3 of them, and conference turns up most of the time but not always; (4) Tech colour CLAY. Not verified: placing/rotating the 3x2 stage by mouse in play, and the build-bar look of the booth variant arrows on the Attractions tab. Unlock gating left to PRG2.
