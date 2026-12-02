---
id: NEW1
title: Missions record what you do: hire a guard, strolls, guests, fines, visit, send
status: done
deps: 
area: sim
parent: ch1
human: false
owner: worker-NEW1
since: 2026-12-01T21:29:39
---
## Goal
From GATE8 ("can't do the hire a guard mission") and GATE7 bug 5. Six tree missions can never be finished: their
quest kinds are in `ParkTree.FACTS`, but nothing in the game calls `tree.note()` for them. Only `book` (tree_screen.gd)
and `mood_day` (note_day) are wired. The tests call `note()` by hand, so they never noticed. Wire each one where it
happens in the game:
- `hired`: staff hired (`ParkSim.hire`), guards for "Hire a guard" (count guards, or hires: pick one and name it);
- `strolls`: lovely strolls in a day; `guests_day`: guests in a day (at the day's end, like note_day);
- `fines`: fines collected (running total);
- `visited`: a park visited, **bot parks count** (Visit a park is meant to be doable alone; bot parks are already on offer);
- `sent`: guests sent into another park (running total; bot parks count).

## Acceptance
- A test per kind that drives the real game path (hire, run a day, fine, visit, send) and never calls `note()`
  itself, then checks the mission is claimable.
- The existing test_tree_model checks still pass.
- A `Demo:` show script, or a test-only handoff if there's nothing to see (say which).

## Guesses allowed
Where each call goes; whether `hired` counts guards only. "A thief you sent gets away" already works through `escaped()`:
check it and say so.

> **review 2026-11-30T23:09:22:** Wired the six dead fact missions to the places they happen in the game. None of them calls note() by hand.
- hired: ParkSim.hire adds 1 to 'hired', for guards only (my guess: the mission says 'Hire a guard'; a janitor doesn't count).
- strolls / guests_day: ParkSim keeps lovely_today (+1 in _judge_stroll, reset in new_day). At day end, next to note_day, it notes lovely_today and spawned (the same number day_report shows as guests).
- fines: ParkSim._arrest adds the fine to a running total. Fines from bot senders count too (guess). Only 'caught' stays real-players-only, as before.
- visited: main._enter_visit adds 1, for bot parks and live parks alike.
- sent: main.send adds 1 after a send is accepted, any kind of person (guess: 'Send 5 guests' counts every send). Guess: on a live park the send counts when it goes out. If the host then refuses it at the limit, it was still counted. That is rare, because the panel already blocks sends at the limit.
- New ParkTree.add(kind, n) for running totals (note() keeps the best value).
- got_away: checked, it already works. A bot park sets it in main.gd:478 (sent_by got_away -> tree.escaped), a live host in net.gd:396. It counts once the GotAwayNotice is closed (seen_escape). No change.
Files: scripts/park_sim.gd, scripts/park_tree.gd, main.gd, tests/test_tree_facts.gd (new), CHANGELOG.md (Fixed line).
./gd check: all ok, including test_tree_model and test_tree_feed. show_habitat_card went over the budget once (mean 4.09 ms) but passed at 1.85 ms on the rerun, and this ticket doesn't touch it.
test_tree_facts drives these paths:
- hire a janitor and then a guard;
- a full busy day on a tree-lined path (177 lovely strolls, 475 guests, noted only at the day's end);
- accuse thieves sent by 'Rival' until fines pass $500;
- main.visit to a bot park, then main.send stepping the world until 5 sends are accepted (the level-1 limit of 4 inside is reached first).
Each mission checks as claimable, with its parents claimed in the test.
Not verified: the tree screen's look after a claim (nothing visual changed). No screenshot, because nothing new is drawn.
Worked example: a fresh park with $500 hires a guard ($40) -> facts.hired = 1 -> park_guard claimable (gives $200). Two thieves with 1 crime each caught by accusation -> fines go up by BASE_FINE[thief] each -> claimable at >= 500.
Demo: logic only (test_tree_facts.gd)

> **owner 2026-12-01:** Confirmed the guesses: "Hire a guard" counts guards only; fines from bot-sent thieves count; "Send 5 guests" counts every send, bad actors too.
