---
id: TF5
title: Two bugs from reviews: the stalled card's Specialties link misses clicks; Repair the gate needs the broken gate
status: done
deps: 
area: sim
parent: tree
human: false
owner: worker-TF5
since: 2026-12-04T17:33:18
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

> **review 2026-12-03T00:34:24:** Both bugs fixed. Each has a test that I ran and saw fail before the fix and pass after it.
1) Link missed clicks: InfoCard._process now hides the link only when the card isn't showing a building (scripts/info_card.gd). _building still decides whether it shows. New tests/test_card_link.gd: a run-down park, a Fountain placed with no Water builder (a stalled site), its card opened, then a real left press and release pushed through root.push_input one frame apart at the link's centre. It checks that action 'unlock' fires and the park tree opens. Before the fix nothing fired.
2) Repair the gate: Goals.done(0) now looks only at entrances in 'old' (the buildings that stood when start_gate opened, ParkTree.before). One of them must still be there and not closed. Before, it checked sim._entrance, which a new gate can take over. tests/test_goals.gd now puts a second park_gate at (2,2) (written straight into map.buildings, since placing needs money, land and the tree) and checks that start_gate stays 'open' and the caretaker still talks about the gate. Before the fix it went 'claimable'.
CHANGELOG: two Fixed lines.
./gd check: every test ok. Some show scripts went over the frame budget, a different set on each run (habitat_card, habitat_items, janitors, specialty_card) while the load average was 14 on 12 cores with other workers running. Run alone with ./gd frame: janitors 3.37/5.48 ms, specialty_card 2.67/5.44 ms, both under budget. The diff adds no per-frame work.
Guess: if a player demolishes the broken gate and builds a new one on the same tile, that counts as repaired (same origin). I left that edge case alone.
How to see it in ./gd run: (1) start a new park, finish chapter 1, place a Fountain with no Water builder, open its card and click 'Requires Specialties' once: the tree opens. (2) on a new park, before repairing, build a second gate: goal 1 stays open; repair the old gate and it becomes claimable.
Not verified by hand: mouse feel in a real window (the test pushes real input events, but headless).
Demo: logic only

> **todo 2026-12-03T00:56:34:** Owner: the gate fix works, keep it. The link click now goes through, but when Specialties sits in a chapter that isn't open yet ('Your park' before chapter 1 is finished), the tree only opens on the current chapter and shows nothing about it. Owner's choice: peek at the locked chapter. Notes: TreeScreen.open_on (scripts/tree_screen.gd) falls back to open('') when the node's chapter isn't in sim.tree.opened. Instead, open that chapter read-only and greyed out, on the node's card, using the existing 'claim first' icons so the player sees how to get there. Nothing in a closed chapter can be claimed or bought. The build bar's locked buttons use open_on too, so they get the same behaviour. This is visible now, so add a show script (a run-down park, a stalled Fountain, the link pressed) plus a test that open_on for a node in a closed chapter shows that chapter and the node's card. Not decided yet, so don't guess: whether the closed chapter also gets a tab.

> **review 2026-12-04T14:32:09:** Gate fix kept as it was. New: TreeScreen.open_on now opens the node's chapter even when it isn't open yet. That is a 'peek' (TreeScreen.peek()): the chapter is drawn at half alpha, every node shows as locked and every line as an unlit fuse, and the title reads 'Your park · not open yet'. The node's card opens. It shows Gets and a 'Claim first' row of the nodes that open the chapter (new TreeScreen.openers(ch): nodes whose gets open the chapter; for a theme, every theme-pick node, shown as 'Claim one of these first'). A peeked card has no Claim, Locked or Pin button, so nothing can be claimed or bought. Clicking the Claim-first icon goes to that node in its own chapter. The build bar's locked buttons call open_on too, so they get the same behaviour. No tab for the closed chapter (not decided, so I left it out); the ribbons still list only open chapters.
Files: scripts/tree_screen.gd (open_on, peek, refresh, _build title/alpha, waits_for/openers, card_info one_of, big card icon drawn locked in a peek), tests/test_card_link.gd (after the real click: chapter == park, peek, card on park_spec, waits == [start_book], no Claim/Locked/Pin button), tests/test_tree_screen.gd (closed chapter's card: waits [start_book], no needs; a theme's card is 'one of'), tests/show_card_link.gd (new), CHANGELOG (one Fixed line).
Both new tests fail on the old tree_screen.gd (test_card_link hangs on the missing peek and gets killed; test_tree_screen fails to parse, openers() is missing) and pass now.
./gd check: all ok. On the first run builder_xp, habitat_items and janitors went over the frame budget under load from other workers. On the second run every line was ok.
Screenshot (shots/TF5.png): the scroll is open on a dark, greyed Your park with locked nodes and dotted fuses. On the left is the Specialties card: 'Gets: Builder specialties', 'Claim first' with the Open the park tree icon (locked), and only a Close button.
Guesses: (a) In the Claim-first icon row, a node that is still hidden is drawn locked so it reads as a node (Open the park tree is hidden in a run-down park). This also applies to that row in open chapters. (b) A peeked card shows no Needs, as hidden cards already don't. (c) The title suffix ' · not open yet'. It sits under the card while the card is open, just as the title always does.
Not verified: mouse feel in a real window. The test and demo push real input events, but headless.
In ./gd run: the gate fix is as in the last handoff. For the peek: start a new park, place a Fountain (or click a tree-locked build button) before chapter 1 is finished, then click 'Requires Specialties'.
Frame: mean 1.95 ms, worst 3.96 ms (show_card_link)
Demo: ./gd demo res://tests/show_card_link.gd (the Fountain's card, then after 1.5 s the link is clicked: the tree opens on greyed 'Your park · not open yet' with the Specialties card and its Claim-first icon; it repeats every ~6.5 s)

> **todo 2026-12-04T17:28:16:** Owner: the peek's title must say what it is, or the player gets confused. Replace ' · not open yet' with something like 'chapter locked (preview)', e.g. 'Your park · chapter locked (preview)' (scripts/tree_screen.gd _build). Update tests/test_card_link.gd if it checks the title, and the CHANGELOG line if it names it. Everything else is approved as is: the gate fix, the link fix, the half-alpha peek, no tab for closed chapters (owner's decision), and hidden nodes drawn locked in the Claim-first row, also in open chapters (owner OK).

> **review 2026-12-04T17:31:10:** Title fix done: a peeked chapter's title now reads 'Your park · chapter locked (preview)' instead of 'Your park · not open yet' (scripts/tree_screen.gd _build, one line). tests/test_card_link.gd did not check the title before; it now checks that the title ends with '· chapter locked (preview)'. The CHANGELOG line doesn't name the title, so it is unchanged. Everything else (gate fix, link fix, peek) is as approved.
./gd check: every line ok (one full run).
Screenshot (shots/TF5.png from show_card_link): the greyed Your park peek with the Specialties card, Claim first icon and a Close button. As before, the title sits behind the open card, so only the '...ew)' end shows. It reads in full once the card is closed.
Not verified: mouse feel in a real window.
In ./gd run: start a new park, place a Fountain before chapter 1 is finished, click 'Requires Specialties' on its card, then close the card to read the title.
Frame: mean 2.41 ms, worst 5.26 ms (show_card_link)
Demo: ./gd demo res://tests/show_card_link.gd (after the link click the tree opens on the greyed peek; close the card to read 'Your park · chapter locked (preview)')
