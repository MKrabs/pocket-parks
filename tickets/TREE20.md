---
id: TREE20
title: Rename the tree node 'Your park book' to match goal 6's 'Open the park tree' wording (owner, TREE13 review)
status: done
deps: TREE13
area: ui
parent: 0.8
human: false
owner: worker-TREE20
since: 2026-11-30T15:17:29
---
## Goal
Owner decision in TREE13 review: the chapter 1 node that goal 6 points at reads 'Your park book', goal 6 says 'Open the park tree'. Rename the node so the two match.

> **review 2026-11-30T15:06:37:** Renamed the last chapter-1 node (start_book) from 'Your park book' to 'Open the park tree' in scripts/park_tree.gd NAMES. I also changed its quest text 'Open your park book' to the same words, so the card's Needs line matches. Updated the comment in scripts/tree_screen.gd and added a Changed line to CHANGELOG.md. ./gd check: all ok. Screenshot (CH=start CARD=start_book on show_tree): the card title reads 'Open the park tree' and so does its Needs line. The 'A fresh start' heading overlapping the top node in that still was there before this change; it comes from the scroll position. Guesses: the node takes the goal's exact wording, the same way 'Open the gate' does. The internal id start_book, the quest kind 'book' and the design-doc phrase 'open your park book (the tree)' stay as they were. Could not verify: nothing else to check, it's a text change.
Frame: mean 0.55 ms, worst 0.78 ms (show_tree)
Demo: CH=start CARD=start_book ./gd demo res://tests/show_tree.gd (the card title and its Needs line read 'Open the park tree')

> **owner 2026-11-30 (review):** Node titles don't need to describe their quest; the current ones are placeholders. The owner writes the node titles after the 0.8 milestone (TREE21). game.md ch. 1 line updated to "open the park tree".
