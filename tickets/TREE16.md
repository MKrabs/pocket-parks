---
id: TREE16
title: Cinema Branch out can never be met (only 2 attractions): give each theme a Branch out quest that fits what it has
status: done
deps: TREE14, TREE15
area: progression
parent: 0.8
human: false
owner: worker-TREE16
since: 2026-11-30T13:10:58
---
## Goal
Owner, 2026-11-30 (TREE14 review): don't break a theme's play to fit the others. Cinema's '3 different attractions' is impossible; pick a quest that fits each theme (e.g. a count it can reach). No-soft-lock test: also assert every Branch out quest can be met.

> **review 2026-11-30T12:38:58:** Branch out quest now fits each theme. Built in scripts/park_tree.gd (nodes()): a theme with at least 3 kinds of attraction keeps '3 different attractions' (types). A theme with fewer gets '3 attractions' (count, repeats allowed). Today that is only cinema, which has just Screen Room and Big Screen. So 3 Screen Rooms, or 2 Screen Rooms + the Big Screen, meet it. Attraction kinds per theme: zoo 5, festival 4, conference 4, amusement 3, cinema 2. tests/test_tree_model.gd adds two checks. (1) For every theme, a map holding everything that theme's own other nodes unlock (3 of each) meets its Branch out quest. This fails for cinema on the old code: I ran it against the old file. (2) 3 cin_room alone meet cinema's. CHANGELOG line under Changed. ./gd check: all ok. Guesses: I kept the count at 3 so cinema's Branch out is as demanding as the others. Repeats are allowed, not '2 different', because a 2-different quest would force the 3-✦ + 2000 Big Screen before Branch out. Not verified: nothing visual changed (only the quest text), so no screenshot. Worked example: cinema map with cin_room x3 -> ParkTree.met({kind: count, n: 3, ids: [cin_room, cin_big]}) = true; with cin_room x2 = false.
Demo: logic only

> **owner 2026-11-30 (review):** keep cinema's "3 attractions, repeats allowed" even though it falls between the 2- and 4-screen-room missions; themes will get more things to work towards later. Pre-existing test_palette failure → TEST1.
