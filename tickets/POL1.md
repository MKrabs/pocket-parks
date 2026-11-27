---
id: POL1
title: Visual and UI polish from reviews
status: done
deps: PRG2
area: ui
parent: 0.5
human: false
owner: worker-POL1
since: 2026-11-27T09:18:02
---
## Goal
Fix the rough edges collected during reviews (each was seen in a screenshot):
1. **The info/habitat card grows under the money chip** when it has many rows. Cap its height between the top-right column
   (`hud.right_bottom()`) and the Visit button, and make the body scroll.
2. **The bar's pin icon reads as a magnifying glass.** Draw a clear pushpin.
3. **The 2×2 shops look alike across themes** (zoo Burger Diner, cinema Lobby Café, conference Pavilion, festival halls). Give
   each a distinct silhouette in its theme's language.
4. **The net dome covers the empty corner of L-shaped habitats.** Draw one dome per rectangle of the habitat (a few domes
   joined), or follow the outline.
5. **Owned and for-sale land look too alike.** More contrast, still pastel.
6. **Player characters are barely bigger than guests.** Make them clearly bigger and give them a subtle outline in their colour.
7. **The "lost connection" toast borrows the wrecked hammer glyph.** Give it its own glyph (an unplugged cable or a cloud with a gap).
8. **The plot card doesn't show which plot it means.** Highlight the plot on the map while its card is open.
## Acceptance
A before/after shot per item where visual. `./gd check` ok. Add a Fixed/Changed line to CHANGELOG.md.
9. **Show scripts that render the build bar** (e.g. `tests/show_unlocks.gd`) now show only the tucked handle, because the bar auto-hides with no mouse nearby. Pin or open the bar in show scripts.

> **review 2026-11-27T09:09:52:** All 9 items done, one commit (ba341ee). ./gd check: 41/41 ok.
1 Card height: scripts/info_card.gd wraps the body in a ScrollContainer, capped between hud.right_bottom()+margin (main sets card.ceiling each frame) and the Visit button. While it scrolls it gets a thin STONE scrollbar and grows a bar wider, keeping its right edge. Shot (show_habitat_card): the card runs from under the money chip to above Visit and the decor row scrolls.
2 Pin: build_bar.gd draws a tilted push pin (cap, waist, flange, needle) in CORAL.
3 Shops (theme data only, scripts/themes/*): Burger Diner = long low diner, giant burger on a pole, parasol table; Lobby Café = stepped palace, BUTTER marquee, tall blade sign; Pavilion = stone plinth, 4 wood columns, glass core, floating roof; Food Hall = two peaked tents with flags; Cake Pavilion = three-tier cake. New tests/show_shops.gd shows them side by side, and all five read differently. Tea Tent and Churro Parlour are unchanged (not named in the ticket).
4 Net dome: new pure ParkMap.rects(cells) (greedy rectangle cover, tested in test_habitats) gives one dome per rectangle, drawn back to front. show_shapes.gd (raised to max park level so every fence style shows) has an L with two joined domes and its corner open.
5 Land: Palette.GRASS_PALE #CCD9C0 -> #DFE0CF (paler, greyer).
6 Avatars: bean 6.5x8 -> 8.5x10.5 with a 2px outline in shade(colour, 0.35). Name tag and bubble moved up to match.
7 New 'offline' glyph (unplugged plug + socket, STONE). Used for Lost connection and all three Couldn't reach toasts. Shot: tests/show_toasts.gd.
8 GridView.lit_plot: the plot whose card is open glows BUTTER (main sets it from card.plot).
9 BuildBar.step() does nothing while Engine.get_write_movie_path() is set, so every ./gd shot shows the bar open (one fix for all show scripts).
Not verified: real mouse scrolling of the card, the feel of hiding the bar in ./gd run (unchanged outside movie mode). No before shots in the commit: stash was blocked by permissions, so 'before' is the main branch (I did take before shots of the shops and the plots).
Guesses: the Couldn't reach toasts get the cable too; plot glow colour BUTTER, to match the sale sign; Pavilion counted as a 2x2 shop even though its role is attraction.
