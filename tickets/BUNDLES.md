# Bundles

One bundle at a time. A bundle is a goal you can play, 3–6 tickets plus a gate where the owner plays it.
The factory only builds tickets whose `parent` is the bundle in Now. New ideas go to the Inbox, never
straight into tickets; Claude sorts the Inbox into bundles when one closes. `./tix close` ships the Now
bundle (open tickets go to the Inbox) and moves the first Next bundle up.

## Now
- ch1 — Chapter 1 for strangers. Done when: a new player finishes chapter 1 and picks a first theme without help, and can't get stuck (✦ dead end, missions that can't be done alone). Money may go negative (owner, 2026-11-30). From GATE7 → Clarity, plus bugs 4, 5.

## Next
- tree — The tree feels finished. Done when: claims, chapter ends, cards and ribbons feel right to the owner. From GATE7 → Tree feel, plus TREE19, TREE21.

## Later
- life — Park life: day and night instead of the next-day popup, upgrades you can see, livelier park, staff homes. From GATE7 → Park life.
- themes — Rethink themes: dropping, cinema types, tier 3 signatures (THEME10, THEME11, TIER3).
- social — Play the social layer with a friend (GATE5).
- economy — Money pressure: players should fear losing money at first; going negative is allowed, bills and the like to design here. Also too much money mid-game, queuing every upgrade is overpowered (GATE7, GATE8).
- world — New worlds: biomes, an earned premium currency, starting as a visitor (BIOME, PREM, VISIT0).

## Inbox
- Tree card: rename the "Needs" section, the name is bad (owner, NEW4 review)
- "Repair the gate" should need the original broken gate; building a second gate finishes it now (owner, NEW2 review)
- Show scripts are too fast to watch and the name dialog covers them: skip the dialog, give the owner ~10 s before the change (owner, NEW2 review)
- Stalled-site card: the "Requires [icon] Specialties" link misses clicks, because InfoCard._process hides it every frame and _building shows it again, so Godot drops the press. Only hide it when the card isn't showing a building, and add a test with a real press/release a frame apart (owner, NEW5 review)

## Shipped
- fixes — Playtest fixes from GATE7 (2026-11-30, 5 tickets)
- 0.8 — The park tree (TREE1–20) (2026-11-30)
- 0.7 — First start: run-down park, caretaker, systems over time (2026-11-27)
- 0.3–0.6 — Charm, shapes, habitats and animals, progression, more themes (released as 0.5.0)
- 0.2 — The social layer
- 0.1 — The game up to the local network
