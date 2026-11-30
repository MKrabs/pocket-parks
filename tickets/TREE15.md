---
id: TREE15
title: Branch out sits deeper: zoo_branch needs Wood-fence Habitat (not Three species); same depth for every theme
status: done
deps: TREE7
area: progression
parent: 0.8
human: false
owner: worker-TREE15
since: 2026-11-30T12:33:42
---
## Goal
Owner, 2026-11-30 (TREE7 review): Branch out (opens the 2nd theme pick) must be deep in the first theme, not off a free
root mission. Make zoo_branch a child of zoo_habitat (+ its quest of 3 attractions); for the other themes, hang it after
their first buy node. No-soft-lock test stays green. ./gd check ok.

> **review 2026-11-30T10:57:01:** Branch out now sits deeper in every theme. zoo_branch's parent is zoo_habitat (Wood-fence Habitat) instead of zoo_species, so it is gate → habitat → Branch out. Every other theme had a parentless Branch out; it now hangs off the first buy node after its gate (festival_band, cinema_room, amusement_teacups, conference_booth), which is the same depth everywhere. The quest (3 different attractions of the theme) is unchanged.
Files: scripts/park_tree.gd (one parent line), tests/test_tree_model.gd (new check: zoo_branch→zoo_habitat, amusement_branch→amusement_teacups, and in every theme Branch out's parent has exactly one parent, the gate), docs/design/game.md (Branch out placement), CHANGELOG.md (Changed line). The commit also picks up 3 .uid files that the import generated for the TREE8 tree_layout scripts.
./gd check: every test ok, including 'no soft-lock in 200 random walks'.
Guess: I read 'their first buy node' as the first node after the gate (the 2nd entry in SIMPLE tier 1), not the gate itself. That matches the zoo's depth, which is what the title asks for. If you meant the gate, change keys()[1] to keys()[0].
Not verified on screen: no screen draws ParkTree yet (show_tree_layout uses a test graph), so there is no screenshot.
Worked example: fresh zoo. Claim zoo_gate (1 ✦), then zoo_habitat (1 ✦). zoo_branch goes from locked to open, and it becomes claimable once 3 different zoo attractions are on the map. Before this change it opened after the free Three species mission.
Demo: logic only

> **todo 2026-11-30T11:26:04:** Owner: Branch out goes deeper, after the 2-✦ node on each theme's main line (gate → first attraction → 2-✦ node → Branch out, 4 ✦ in). Notes: (1) Rebase onto master first. TREE14 deleted ParkTree.SIMPLE, so this branch merges without a conflict but doesn't compile ('Identifier SIMPLE not declared'). (2) Name the parents directly: zoo_wall, festival_lawn, cinema_lobby, amusement_wheel, conference_expo (each needs park_spec; for the zoo, take the main-line Wall Habitat, not Glass). (3) Update the test (each theme's Branch out parent is that node), the game.md line and the CHANGELOG line. (4) Don't touch the cinema quest (2 attractions): the owner covers it in another ticket. (5) Run ./gd check on the rebased branch.

> **review 2026-11-30T11:38:11:** Rebased onto master (fixes the 'SIMPLE not declared' break). Branch out now hangs off each theme's 2-✦ main-line node: zoo_wall (Wall Habitat, not Glass), festival_lawn, cinema_lobby, amusement_wheel, conference_expo. So it's gate → first attraction → 2-✦ node → Branch out, 4 ✦ in, in every theme. The parents are named directly in a small map. The quests are unchanged, cinema's included.
Files: scripts/park_tree.gd (the parent map), tests/test_tree_model.gd (checks that each theme's Branch out parent is that node and that the node costs 2 ✦), docs/design/game.md (Branch out line), CHANGELOG.md (Changed line reworded).
./gd check on the rebased branch: 53 ok lines and nothing else, including 'no soft-lock in 200 random walks'.
Not verified on screen: the Branch out placement isn't drawn anywhere I could screenshot, so there's no shot.
Worked example: fresh zoo. Claim zoo_gate (1 ✦), zoo_habitat (1 ✦) and zoo_wall (2 ✦, which needs park_spec). zoo_branch opens, and you can claim it once 3 different zoo attractions are on the map. Before this change it opened right after zoo_habitat.
Demo: logic only

> **todo 2026-11-30T12:16:14:** Owner: logic approved as is, only rebase. (1) Rebase onto master: docs/design/game.md conflicts with DOC3 (it rewrote the theme-chapter paragraph). (2) Redo the Branch out line inside DOC3's paragraph in its style, no nested brackets, e.g. 'Branch out (a mission: 3 different attractions of that theme) hangs off the 2 ✦ node of the main line (zoo: wall habitat), 4 ✦ in, same depth in every theme; it opens the picker for a second theme.' (3) Code, test and CHANGELOG stay unchanged. (4) Owner decision: a second theme needing park_spec (via the 2-✦ node) is intended. (5) ./gd check on the rebased branch, and confirm 'git merge-tree --write-tree master t/TREE15' is clean.

> **review 2026-11-30T12:24:53:** Rebased onto master (after DOC3). Resolved the docs/design/game.md conflict by keeping DOC3's theme-chapter paragraph and swapping in the Branch out line in its style: 'Branch out (a mission: 3 different attractions of that theme) hangs off the 2 ✦ node of the main line (zoo: wall habitat), 4 ✦ in, same depth in every theme; it opens the picker for a second theme.' Code (scripts/park_tree.gd parent map), test (tests/test_tree_model.gd) and CHANGELOG are unchanged from the approved version. Diff vs master: 4 files, +13/-2.
git merge-tree --write-tree master t/TREE15: clean (exit 0, tree 56cc568).
./gd check on the rebased branch (3 runs): 108 ok lines each time. In 2 of the 3 runs there was also 'FAIL tests/show_tree_nodes.gd frame mean 4.46-4.53 ms (budget 4)'. That's not from this branch: show_tree_nodes.gd/tree_node_view.gd (TREE10, already on master) don't use ParkTree, and this diff doesn't touch them. It sits right on the 4 ms budget edge and flips between runs, so it probably needs its own ticket.
Not committed: 4 untracked .uid files the import generated for master's TREE10 files.
Not verified on screen: no screen draws the Branch out placement.
Worked example: fresh zoo. Claim zoo_gate (1), zoo_habitat (1), zoo_wall (2, needs park_spec). zoo_branch opens and can be claimed once 3 different zoo attractions are on the map.
Demo: logic only
