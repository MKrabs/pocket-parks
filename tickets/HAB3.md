---
id: HAB3
title: Habitat decor items
status: done
deps: HAB2
area: zoo
parent: 0.4
human: false
owner: worker-HAB3
since: 2026-11-27T08:49:21
---
## Goal
`docs/design/game.md` → "Habitats and animals", step 4. From the habitat card: click an item, then click inside the habitat
to place it (the same ghost as buildings, limited to that habitat's cells; R rotates; right-click cancels).
- Items: **Pool** (1×1 and 2×2, water), **Rocks** (1×1 and 2×1, rocks), **Tree** (1×1, trees), **Shelter** (1×1), **Waterfall**
  (2×1, water + rocks, a highlight stream). Each counts toward the needs shares (HAB2) and adds charm to nearby paths (CH1).
- Items can be selected and removed (refund half), and they're saved and replicated.
## Acceptance
`tests/test_habitat_items.gd`: placing is limited to the habitat; shares update comfort; remove refunds. Shot: a decorated
habitat with happy animals. `./gd check` ok. Add your player-facing change under `## [Unreleased]` in CHANGELOG.md.

> **review 2026-11-27T08:47:34:** Built habitat decor items. Animals.ITEMS (scripts/animals.gd) defines Pool 1x1, Big Pool 2x2, Rocks 1x1, Rock Ridge 2x1, Tree 1x1, Shelter 1x1 and Waterfall 2x1 (a cliff with a water stream falling into a basin) as part lists, so BuildingView draws them and the ghost reuses the building code. Buildings.get_def falls back to ITEMS; role 'item' keeps them off the build bar. ParkMap has item_block/place_item/item_at/remove_item (half refund). Items are stored as {id, cells, turn} in habitats[o].items, so save and net replication already carry them. Unpainting cells drops the items on them with no refund. Demolishing a habitat refunds half its items too. ParkSim._charm_of counts items in view as decor appeal, and pools/waterfall count as water. ZooView has item mode (place_item, a ghost limited to that habitat with the reason as a label, R rotates). Main: right-click/Esc cancels, a click places and goes back to the card (Shift keeps placing), clicking an item cell selects it, the hover tooltip names the item. InfoCard: a row of small drawn item buttons with prices (name in the tooltip); a clicked item swaps that row for 'Remove X · +$n back'. To fit the card under the money pill I shrank the animal portraits 72->62px and folded the Comfort line into the checklist label. Tests: tests/test_habitat_items.gd (limited to the habitat, edges, rotation, overlap; shares raise comfort to 100; remove refunds half; unpaint drops items; charm rises; a save round trip). ./gd check: all ok. Shot (tests/show_habitat_items.gd, zoomed): the start habitat with 4 trees, rocks, a shelter and a waterfall, 3 red pandas happy and out, card at comfort 100 with the decor row. The card's top edge still sits just under the money pill (the title is readable). Not verified: mouse feel of placing and cancelling, and how the Remove-button card state looks (not shot). Guesses: prices (30/100/20/35/20/40/90) and charm appeal points (2/4/1/2/2/1/6); placing is instant, with no builder job.
