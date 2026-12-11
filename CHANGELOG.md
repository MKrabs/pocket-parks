# Changelog

All notable changes to Pocket Parks. Newest first. Each version is also a
[GitHub release](https://github.com/MKrabs/pocket-parks/releases) with builds for macOS and Linux,
and the game shows the latest entry in its "What's new" card.

## [0.6.0] - 2026-12-11: First start and the park tree

### Added
- Finishing a chapter of the park tree is a celebration: the view pulls out to the whole chapter, a warm glow runs over
  its nodes, fireworks burst over it and "Chapter finished" shows over the sky. A crown sparkles up in the centre,
  circles it, flies like a comet to the chapter's ribbon and clicks in. The ribbon's colour drains away, then the next
  chapter's ribbon pops in and opens.
- When a claim in the park tree opens nodes off screen, the map zooms out just far enough to show them, then eases back. Dragging or zooming the map yourself cancels it.
- Claiming a node in the park tree sends a spinning star on a playful, curvy flight (sometimes an S bend or a loop)
  into the ✦ hub, which pops as it lands; any ✦ the node gives arrive with it.
- **The park tree:** click the ✦ next to your park name (or press P). A scroll rolls open onto a night sky full of
  stars: your goals, missions and things to buy, joined into constellations around your park points. Drag and zoom
  to look around, click a star for its card (what it gives, what it needs), and claim it once it glows. Chapters hang
  as ribbons on the left: A fresh start, Your park, and the themes you pick. A theme can be dropped from its first
  star: its points come back and its buildings freeze.
- **Your first catch plays as a slow-motion scene:** as a guard closes in, the park slows and the camera zooms in on
  the chase. At the catch everything freezes mid-shout (or mid-"!", or with the stolen bills in the air). The rest of
  the park fades so the guard, the troublemaker and the building stand out, and a comic panel fills the other half of
  the screen: the guard and the troublemaker holding up what they did it with. A bubble says what happened ("The snack
  stand was robbed!"); click through a few short tips on guards and on who sends troublemakers. After the last click
  everything slides away and the park speeds up again. It happens once per park.
- **A caretaker and six goals for a new park:** a small card under the park name shows the next step and its reward
  (repair the gate, fill the path, build a snack stand, open the gate, plant a tree, choose your direction). The
  caretaker by the gate says what to do. After the gate is fixed you name your park, and the last goal lets you turn
  it into a zoo, amusement park, conference, food festival or cinema park. Skip ends the goals at any time.
- **Habitat card:** the picker shows only the animals you can buy for that fence (new ones are announced when you
  level up). Once a habitat has animals, its card shows that species, how many live there (out of 4), their needs
  and "Buy one more". Animals and decor go in only once the fence is built.
- **Systems arrive over time in a new park:** friends send only honest guests until day 3, the caretaker warns you
  when the first troublemaker strikes, and the Visit button appears once the goals are done or skipped.

### Changed
- The park tree's chapter ribbons: the current chapter's ribbon shows its strong colour with an accent line along
  its edge, the others rest in grey and fade into their colour under the mouse. A round × on the scroll's top-right knob closes it (Esc and P still work).
- **A lighter node card:** a park tree card fades in and grows gently from its node's side, and fades out when you close
  it while the map glides back. It is narrower and only as tall as what it shows. An unpinned pin slides out of the pin
  list, and the Pin button bounces as it flips. The "Needs" heading now reads "To do".
- The park tree node whose card is open glows with a soft red halo and ring, fading in and out with the card.
- **The park tree says why:** a locked node's card shows the nodes to claim first as small icons (click one to go there), a node
  that costs park points shows a ✦ on its rim and "1 of 2 park points" on its card, and the day missions (mood,
  strolls, guests) show your best day so far. Once chapter one is done, "Choose a theme" pins itself, so its needs
  stay in view while you spend.
- **A gentler build bar for a new park:** a new park starts with the bar pinned open, and until the first chapter is
  done it offers only what it asks for (gate, path, snack cart, tree) plus what your park already has. A locked item
  (more sheds, bigger stands) reads "unlock in tree" with a little tree, and clicking it opens the park tree on the
  node that unlocks it. A building site no builder can work on (a Fountain with no Water builder) shows a pulsing coral
  dot inside its progress ring, and its card says which specialist it needs, with a "Requires Specialties" link into
  the park tree.
- **Themes add to your build bar instead of replacing it:** the bar always has the basic park buildings, plus what
  you've unlocked in the park tree for your themes (up to two). Drop a theme and its buildings keep working, but you
  can't build or upgrade more of them. The last first-start goal is now "Open the park tree" (the theme picker went
  away: themes come from the tree). Parks saved in a theme keep it as their first theme, with its first buildings
  unlocked.
- The last chapter-one node in the park tree is now called "Open the park tree", the same as the goal that
  points at it (it was "Your park book").
- **Branch out** (opens your second theme) now sits deeper in your first theme: it comes after the
  second big building on the main line (the Wall Habitat in the zoo), 4 ✦ in.
- In the park tree, the chapter ribbons now roll in when a card opens and roll back out when it closes, instead
  of vanishing; the lines from the centre ✦ start at the edge of its circle.
- Clicking a pin whose card is already open no longer pops the card again, and the first-catch scene waits until
  you close the park tree, then starts a moment later.
- **Cinema's Branch out can now be finished:** it asks for 3 attractions (screen rooms count again) instead of
  3 different ones, which the cinema doesn't have.
- **A new park starts run down:** the gate is wrecked, the path has gaps and there are no snack stands or habitat.
  The park stays closed (no guests, no groups from friends) until you open the gate.
  Existing parks are not affected.
- When a thief you sent gets away from a friend's park (even after you left), a picture tells you once you're back
  home: "Your thief got away from …'s park!". It counts for your park tree once you close it.
- Building levels, builder sheds, specialties, land plots, bigger stand sizes, the later habitat fences and most
  animals now open in the park tree instead of with your park level. Each level-up gives a park point to spend there.
  Parks saved before the tree start it fresh.
- Switching chapters in the park tree: the new chapter's lines now draw out from the centre, and each node fades in
  once its line reaches it.
- **The goal card is now pins:** the first-start goals are the tree's first chapter, "A fresh start". The current
  goal pins itself under your park name; once it's done the pin glows, and you claim its reward from the pin's card
  (Open the gate is there too). Pin up to 3 things from any tree card. A pin's card has **Open in tree**: the scroll
  rolls open and the card rides the roller to its place. What you claim from a pin lights up in the tree the next
  time you open it. The direction picker and Skip are gone.
- The park name in the top-left is shown in your colour (darkened so it stays readable) and follows a colour change.

### Fixed
- Six park tree missions can now be finished: Hire a guard, 10 lovely strolls in a day, 200 guests in a day,
  $500 in fines, Visit a park (bot parks count) and Send 5 guests.
- Build missions no longer finish themselves from what's already in your park: "Build a snack cart", "Plant a tree
  beside a path", "6 different building types", "3 different buildings at level 2" and the theme missions count only
  what you build after the mission appears.
- "Repair the gate" now needs the broken gate repaired; building a second gate no longer finishes it.
- The "Requires Specialties" link on a stalled building site's card now opens the park tree on the first click.
- A link or locked build button that points into a chapter you haven't opened yet now shows that chapter, greyed out
  and read-only, on the node's card, with what to claim first to open it.
- Once a first-start goal is done, the caretaker asks you to claim it from its pin instead of repeating the old line.
- The builder shed lists each specialty once, with its level on its button and its XP bar under it.
- **Janitors split up:** each heads for litter no other janitor is already on, so they no longer walk around as one
  group, and hiring more of them now really cleans the park faster.
- The caretaker's and players' speech bubbles are readable at any zoom, and a new park is called "Pocket Park" until
  you name it.
- **Lag:** the game no longer freezes for a second or so every two seconds on computers with several network
  connections (finding nearby parks waited on them), and busy parks with litter around stutter less.
- **Clicking outside a popup closes it:** a pinned goal's card, the park-name card, What's new and Level up close
  when you click beside them, and that click no longer also selects something on the map. While one is open, nothing
  in the park behind it lights up under the mouse. A building's card stays out of the way: click another building and
  the card switches to it, click empty ground and it closes.
- Buttons on a pinned goal's card (Claim, Open the gate, ...) sometimes ignored a click: the card rebuilt itself every
  second, swapping the button out under the mouse. It now only changes when something on it does.
- Cards, bars and buttons now own the mouse: scrolling a card no longer zooms the map at its ends, and hovering a
  panel no longer shows tooltips or highlights of the buildings behind it.
- Animals stay inside L- and U-shaped habitats: they walk round the bend instead of across the fence.
- Animals stop when the game is paused and hurry along on fast speed, like everyone else.
- The placing ghost of bigger buildings and habitat items sits centred on the cursor, and the click builds it right there.
- **Charm view explains itself:** its legend names the three colours (dull, pleasant, lovely) and says what raises and
  lowers charm. Hover a path in charm view to see why it scores what it does (decor, water, variety, open space, the
  same building repeated, clutter, litter, wrecks). The ♥ and ~ over guests after a stroll are bigger.
- **A new park is a plain park:** it starts in a neutral park set (gate, path, tree, bench, pond, snack cart in three
  sizes, builder shed) instead of the zoo. T cycles through it along with the other themes.
- Habitat fences, glass and walls are one continuous structure: pieces meet exactly at every corner (inner corners
  too) with rounded outer corners, and animals, decor, trees and buildings no longer poke through fences or aviary domes.

## [0.5.0] - 2026-11-27: Progression and polish

### Changed
- **Unlocks by park level:** new parks start with the plain Fence and one animal per fence type (otter, red panda,
  puffin). Glass opens at park level 2, Wall at 3, Net at 4; the other animals arrive between levels 2 and 8; the 2×1
  buildings open at level 2 and the 2×2 at level 4. Locked items stay in the bar and the animal picker, greyed, with
  "Unlocks at park level N", and the "Level up!" card lists what each level brings.
- **Plain Fence animals:** a wood Fence now holds a starter set (capybara, red panda, klipspringer); Glass, Wall
  and Net each hold their full category.
- **Builders use the paths:** they walk along your paths to a far site instead of cutting across grass and buildings.
- **Janitors** head for the litter that's nearest to walk to, not the one that only looks nearest.

### Fixed
- Two copies of the game started under the same computer login could get the same player id and mix up their characters. Ids are now much longer and stay unique.
- People still inside when the day ends now settle up: sent guests pay their sender's share, and thieves and spies
  deliver what they carried, as if they had left through the gate.
- **Big shops look their part:** the Burger Diner is a long diner with a giant burger and a terrace table, the Lobby
  Café a picture palace with a marquee and a blade sign, the Pavilion an open hall under a floating roof, the Food Hall
  two peaked tents, and the Cake Pavilion a three-tier cake.
- **Player characters stand out:** they are clearly bigger than guests, with a soft outline in their colour.
- **Land you can buy** is paler, so it's easy to tell from your own. The plot on an open "Land for sale" card glows.
- A long habitat card no longer slides under the money chip: it stops below it and its contents scroll.
- The bar's pin button looks like a push pin, not a magnifying glass.
- An L-shaped net habitat gets joined domes over its cells instead of one dome over the empty corner.
- "Lost the connection" and "Couldn't reach" toasts show an unplugged cable instead of the wrecked hammer.

## [0.4.0] - 2026-11-27: Habitats, animals and three new themes

### Added
- **Animals:** 9 of them, three per fence. Glass holds otters, capybaras and platypuses, Net holds shoebills,
  puffins and hornbills, and Wall (or a plain Fence) holds red pandas, takins and klipspringers. Click a habitat to open
  its card: pick an animal from the portraits, see what it needs (room, water, rocks, trees, a shelter, e.g. "needs
  20% more water"), check the comfort bar, and buy up to 4. Happy animals wander, rest and swim, and draw more guests.
  Unhappy ones hide or pace, and the habitat draws fewer. The starting habitat comes with two red pandas.
- **Habitat decor:** the habitat card has a row of items: Pool, Big Pool, Rocks, Rock Ridge, Tree, Shelter and
  Waterfall. Click one, then click inside the habitat to place it (R turns it, right-click or Esc cancels, Shift keeps
  placing). Each one adds water, rocks, trees or a shelter toward your animals' needs, and charms the paths nearby.
  Click a placed item to remove it for half its price back.
- **Amusement park theme:** press **T** once more after cinema. A Ticket Arch, Midway paths, a Coaster (only builders
  with the new **Rides** specialty can build it), Teacups, a Ferris Wheel, a Churro Cart that grows into a Sweet Stall
  and a Churro Parlour, plus balloons and bunting. Amusement parks also turn up in the Visit picker.
- **Conference theme:** a fourth theme with a Registration Desk entrance, carpet paths, a big Main Stage (needs the new
  Tech specialist), Booths in three sizes (Booth, Expo Stand, Pavilion), a Coffee Bar, office plants and roll-up
  banners. Press **T** to switch to it, and conference parks now turn up when you visit.
- **The food festival in full:** a Bandstand, String Lights, and a **Picnic Lawn** you paint like a habitat, with a low
  hedge and picnic blankets. Two new stall families in three sizes each: Lemonade Stand → Juice Bar → Tea Tent, and
  Candy-floss Cart → Waffle Stand → Cake Pavilion. The Big Grill now needs a builder with the new **Grill** specialty.
  Festival parks you visit have lawns and lights too.
- **Builders level up:** every finished job gives a builder XP, and more for jobs in their specialty. Each specialty
  goes from Lv 1 to Lv 3 and builds its buildings ×1.5, ×2, then ×3 as fast. A second specialty levels on its own. A
  toast says when someone levels up, and the shed card shows each specialty's level, speed and XP bar.

### Changed
- **Habitats instead of enclosures:** Attractions → Habitat, pick a fence (wood Fence, or Glass, Net and Wall for
  Water, Aviary and Heavy builders) and drag a rectangle on your land. A preview shows the outline, the cell count and
  the cost. Drag again from inside or along the edge to grow it into L shapes and more; right-drag removes cells.
  A builder puts up the fence, and bigger habitats draw more guests. The old Enclosure, Water Tank, Aviary and
  Reinforced Enclosure are gone; new parks start with a small fenced habitat.
- A new specialist now starts at ×1.5 on their specialty's buildings (it was ×2), and specialist-only buildings get the
  speed bonus too.

## [0.3.0] - 2026-11-27: A nicer park

### Added
- **Park charm:** guests now rate the walk between stops. A long walk past decor, water, open grass and a mix of
  buildings is a lovely stroll: they cheer up and spend more at the next stop. A long walk past rows of the same stand,
  packed paving, litter or wrecks is a dull walk: they grumble and spend less.
- **What's new:** the game's version sits in the bottom-left corner. After an update a card shows what changed, and
  clicking the version opens it again any time.
- **Charm view:** press **C** to tint every path from grey (dull) through green to a soft yellow glow (charming), with
  the other buildings faded. Guests show a little ♥ after a lovely stroll and a ~ after a dull one, and building cards
  say how charming the paths next to them are, with a tip when they're dull.
- **Bigger shops:** every food shop comes in three sizes. Zoo: Snack Cart, Hot-dog Stand, Burger Diner. Festival: Food
  Truck, Taco Truck, Food Hall. Cinema: Popcorn Stand, Candy Bar, Lobby Café. Bigger shops serve more guests at once and
  charge more. Switch sizes with the small ‹ › arrows on the shop's button, or press **1**/**2**/**3** while placing.
  A row of different sizes from the same family still counts as "the same stand" for park charm.

### Changed
- The zoo's Snack Stand is now called the Snack Cart.
- What guests spend depends on their mood. Happy guests pay in full, and unhappy ones often skip buying.
- **The build bar tucks itself away** to a small tab when you're not using it, and slides back up when the mouse nears
  the bottom edge or you press **B**. Use the pin on the bar to keep it open. It never hides while you're placing
  something.
- **Clearer enclosures:** the aviary is now a see-through dome with a few net arcs, the reinforced enclosure has one
  solid stone wall with buttresses, the water tank has glass sides with the water inside, and fences are a continuous
  rail with posts. When wrecked, the dome's net tears open and walls, fences and glass get a breach.

## [0.2.0] - 2026-11-27: Visit in person

### Added
- **Your identity:** choose your name, your park's name and your colour on first start. Change them any time by clicking the
  top-left of the HUD.
- **Your character** stands at your gate and walks the park you're in. At home, Shift+click a path to walk there. While
  visiting, a plain click walks. The camera follows softly; press **F** to turn that off.
- **Chat:** press **Enter** to talk. Lines show as speech bubbles over your character and in a small log, for everyone in
  that park.
- **Presence:** a chip under your money shows who's visiting you, and pop-ups say when friends arrive and leave. While
  visiting, "Also here:" lists everyone else.
- **Mischief in person:** next to a building in a park you visit, your character can Wreck, Litter, Steal or Spy. Your
  loot arrives once you walk out through the gate.
- **Blacklist:** get caught (a guard saw you, or the host accused you after a crime) and you're banned from that park for
  1–7 in-game days, chosen by the host. While banned you can't enter in person, sending people there costs ×2 and your
  send limit there is halved. The host can lift a ban early.
- **Send limit:** at most 3 + your park level of your people inside one park at a time.
- **Visit picker:** always at least 3 parks. Friends found on your network come first, and bot parks fill the rest. It
  refreshes live and shows a "Looking for friends…" status.
- **Join by address**, and your own address shown in the picker, for networks that block discovery.
- macOS builds ask for local network access, which macOS 15 needs to find other games.

### Fixed
- The Visit picker no longer grows each time you open it.
- Pop-ups no longer cover the presence chip.

## [0.1.0] - 2026-11-26: First playable

### Added
- Isometric park builder: paths, attractions, shops and decor. Rotate with **R**, upgrade buildings to level 3, buy
  land in 4×4 plots.
- Three themes: zoo, food festival and cinema. Press **T** to switch.
- Builders: every construction and upgrade takes time and a builder from a builder shed. Specialties (Landscaper, Water,
  Aviary, Heavy, Carpenter, Projection) build faster and unlock specialist-only buildings.
- Park level with XP, unlocking higher building levels, more sheds, more plots and a second specialty.
- A park day: guests walk, visit, spend and litter. Janitors and guards, with levels.
- Sending people: visit bot parks and send in guests (you get a share) or hooligans, litterbugs, thieves and spies,
  who hide until they strike.
- Defending: crime reports, pins over damaged buildings, accusing (a wrongful arrest costs you), damaged-building
  models.
- Local network play: parks find each other and you can visit a friend live and send people into their park.
- Saving every 30 s and on quit. **F9** starts a new park.
- Motion everywhere: cloud transition between parks, money pop-ups, crime effects, building squish.
