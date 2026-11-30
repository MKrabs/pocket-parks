# Bundles

One bundle at a time. A bundle is a goal you can play, 3–6 tickets plus a gate where the owner plays it.
The factory only builds tickets whose `parent` is the bundle in Now. New ideas go to the Inbox, never
straight into tickets; Claude sorts the Inbox into bundles when one closes. `./tix close` ships the Now
bundle (open tickets go to the Inbox) and moves the first Next bundle up.

## Now
- ch1 — Chapter 1 for strangers. Done when: a new player finishes chapter 1 and picks a first theme without help, and can't get stuck (✦ dead end, money below zero, missions that can't be done alone). From GATE7 → Clarity, plus bugs 4, 5, 12.

## Next
- tree — The tree feels finished. Done when: claims, chapter ends, cards and ribbons feel right to the owner. From GATE7 → Tree feel, plus TREE19, TREE21.

## Later
- life — Park life: day and night instead of the next-day popup, upgrades you can see, livelier park, staff homes. From GATE7 → Park life.
- themes — Rethink themes: dropping, cinema types, tier 3 signatures (THEME10, THEME11, TIER3).
- social — Play the social layer with a friend (GATE5).
- world — New worlds: biomes, an earned premium currency, starting as a visitor (BIOME, PREM, VISIT0).

## Inbox
- Owner question for ch1: do missions count only what's built after the quest appears? (GATE7 bug 4)
- Owner question for ch1: should Visit a park be doable alone (a bot park), or leave chapter 1? (GATE7 bug 5)
- Bug (GATE8): 6 tree missions can never complete. Only 'Open the park tree' and the mood mission are recorded; nothing in the game calls tree.note() for hired, strolls, guests_day, fines, visited, sent (since TREE7; tests call note() by hand). Covers 'Hire a guard' and GATE7 bug 5. For ch1.
- Balance (GATE8): queuing as many upgrades as possible feels overpowered. Same root as GATE7 'too much money mid-game'. Owner to decide the fix.

## Shipped
- fixes — Playtest fixes from GATE7 (2026-11-30, 5 tickets)
- 0.8 — The park tree (TREE1–20) (2026-11-30)
- 0.7 — First start: run-down park, caretaker, systems over time (2026-11-27)
- 0.3–0.6 — Charm, shapes, habitats and animals, progression, more themes (released as 0.5.0)
- 0.2 — The social layer
- 0.1 — The game up to the local network
