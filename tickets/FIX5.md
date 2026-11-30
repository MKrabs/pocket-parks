---
id: FIX5
title: Small fixes: caretaker still talks about the broken gate, builder shed lists Carpenter twice
status: done
deps: 
area: ui
parent: fixes
human: false
owner: worker-FIX5
since: 2026-11-30T20:19:06
---
## Goal
From the owner's playtest (GATE7 bugs 2, 10).
1. After the gate is repaired, the caretaker still says the gate "has seen better days". The keeper line must follow
   the current ch. 1 step (TREE13 noted line 1 lags until the next claim).
2. The builder shed shows "Carpenter" and "Carpenter Lv 2" as separate rows. One row per specialty, with its level.

## Acceptance
A test for the caretaker line per step (tests/test_goals.gd), a shot of the shed card.

> **review 2026-11-30T18:36:00:** Built: (1) Caretaker line: new Goals.line(map, sim) (scripts/goals.gd) says the current goal's line, or Goals.CLAIM_LINE 'Well done! Click its pin to claim it.' once the park already meets that goal but its ch. 1 node isn't claimed yet. main.gd _tick_goals uses it in place of LIST[step].line, so after the repair the caretaker stops talking about the broken gate. Test (tests/test_goals.gd): before the repair the line is goal 1's line; at each of the 6 steps, once met, it is the claim line; after each claim it is the next goal's line. (2) Builder shed (scripts/info_card.gd): the picked specialty's toggle now reads 'Carpenter Lv 2 · ×2 · 12/30 XP' (spec_line), with its XP bar under it, and the separate text line in the body is gone. Unpicked choices still read just 'Carpenter'. The 'pick one below' / 'Pick a second specialty below' / 'Specialties open in the park tree' hints stay. tests/show_builder_xp.gd was broken by the park tree (no specialty slot, so no Carpenter showed): it now claims ch. 1 + park_spec first. CHANGELOG: two Fixed lines. ./gd check: all ok (one earlier run had show_builder_xp and show_habitat_card over the mean budget while load avg was ~7 from other workers; the rerun was all ok). Shot shots/FIX5.png: the shed card shows Bo resting, then one butter-brown button 'Carpenter Lv 2 · ×2 · 12/30 XP' with its XP bar, and no duplicate row. Not verified: how the two-specialty button row wraps on the 260 px card (two long labels likely take a row each, which reads fine). Guesses: the claim-line wording is mine. The XP/speed text moved onto the button instead of being dropped. Note: the branch's ./tix crashed on tickets/BUNDLES.md (KeyError 'id'), so I submitted with the main checkout's newer tix. Frame: mean 2.19 ms, worst 3.42 ms (show_builder_xp)
Demo: ./gd demo res://tests/show_builder_xp.gd (the shed card on the right: one Carpenter row with level, speed and XP)

> **todo 2026-11-30T18:59:16:** Owner: the shed button text is too much. Make it 'Carpenter Lv 2 ×2' (owner wrote 'capenter lvl 2 x2'; use the 'Lv' spelling used elsewhere). Drop the '12/30 XP' text from the button; keep the XP bar under it. Everything else is approved as is: the caretaker claim line 'Well done! Click its pin to claim it.' stays. Update the CHANGELOG line (no 'XP on its button'). Note: show_builder_xp ran at 5.68 ms mean on one ./gd check under load 7.5; recheck it on a quiet machine.

> **review 2026-11-30T19:08:58:** Shed button text shortened per owner: InfoCard.spec_line (scripts/info_card.gd) now returns 'Carpenter Lv 2 ×2' (name, Lv, speed). The '· 12/30 XP' / 'max' text is gone; the XP bar under the button is unchanged. tests/test_builder_xp.gd expects the new string. CHANGELOG line now reads 'lists each specialty once, with its level and speed on its button and its XP bar under it.' Caretaker claim line left as approved. ./gd check: all ok, 117 ok lines, run 3 times. Shot shots/FIX5.png (show_builder_xp): the shed card shows one butter-brown button 'Carpenter Lv 2 ×2' with the thin XP bar under it, and no duplicate row. Perf recheck: show_builder_xp is at mean 2.17 ms, worst 3.59 ms with load avg ~5.6, so the earlier 5.68 ms was load. The machine wasn't fully quiet for this recheck. Not verified: nothing new. Guesses: none. Note: the branch's ./tix still crashes on tickets/BUNDLES.md (KeyError 'id'), so I submitted with the main checkout's tix.
Frame: mean 2.17 ms, worst 3.59 ms (show_builder_xp)
Demo: ./gd demo res://tests/show_builder_xp.gd (shed card on the right: one 'Carpenter Lv 2 ×2' button with its XP bar under it)

> **todo 2026-11-30T19:27:53:** Owner: the shed button still looks overcrowded. Drop the '×2' speed text too: the button reads just 'Carpenter Lv 2', with the XP bar under it unchanged. Update InfoCard.spec_line (and its doc comment), the expected string in tests/test_builder_xp.gd, and the CHANGELOG Fixed line (level on its button, XP bar under it; no 'speed'). Everything else stays approved.

> **review 2026-11-30T19:35:40:** Shed button text cut down further, as the owner asked: InfoCard.spec_line (scripts/info_card.gd) now returns just 'Carpenter Lv 2' (name and level). The '×2' speed text is gone and its doc comment is updated. The XP bar under the button is unchanged. tests/test_builder_xp.gd expects 'Carpenter Lv 2'. The CHANGELOG Fixed line now reads 'lists each specialty once, with its level on its button and its XP bar under it.' ./gd check: all ok (117 ok lines). Shot shots/FIX5.png (show_builder_xp): the shed card shows one butter-brown button 'Carpenter Lv 2' with the thin XP bar under it, and no duplicate row. Load avg was ~5.9 during the check, so the frame numbers are a bit higher than last run, but still under budget. Not verified: nothing new. Guesses: none. Note: the branch's ./tix still crashes on tickets/BUNDLES.md (KeyError 'id'), so I submitted with the main checkout's tix.
Frame: mean 3.11 ms, worst 6.60 ms (show_builder_xp)
Demo: ./gd demo res://tests/show_builder_xp.gd (shed card on the right: one 'Carpenter Lv 2' button with its XP bar under it)
