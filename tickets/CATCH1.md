---
id: CATCH1
title: First catch: slow motion, camera on the guard and the actor, a crime prop
status: todo
deps: ONB3
area: gameplay
parent: 0.7
human: false
owner: 
since: 2026-11-27T19:15:49
---
## Goal
`docs/design/game.md` → "The park tree", First catch. The first time a bad actor is caught in your park (guard or accusation),
ease the game speed down to 0.1× over ~1 s, ease the camera to frame the guard (or the spot) and the actor, show the actor's prop
(spray can / money bag / notepad / crumpled wrapper, drawn with polygons in Palette colours), hold ~2-3 s real time, then ease
back to the speed the player had. Once per park, saved. Clicks during it are ignored or end it early (your guess; name it).
## Acceptance
Tests: the slow-down curve and restore are pure and checked; it fires once and is saved. Shots: the four props side by side; a
frame mid-intermission. `./gd check` ok. CHANGELOG line. Not verifiable in a still: the easing feel.

> **todo 2026-11-27T19:15:49:** paused by the owner (offline); unfinished work is uncommitted in this worktree: read git status and continue from it
