# Game definition (working title: Pocket Parks)

Status labels: **Decided** = owner agreed. **Default** = Claude's pick, open to change. **Open**. **Parked** = don't design or scaffold it.

## Pitch
Build a small park, run its days, make money from guests. Visit friends' parks and send
people in: honest guests who spend money there, and bad actors who blend into the crowd,
strike, hide again, and press their luck.

## Pillars
1. **Park, not zoo (Decided).** The game is about a generic park. A **theme** is a data pack:
   its buildings, names and colours. Zoo is the first theme. Later candidates (Open): amusement
   park with rollercoasters, conference with booths, food festival. The prototype ships zoo plus a
   tiny **food festival** theme, only to prove that themes swap.
2. **Main loop = build + manage (Decided).** Place buildings, hire staff, balance money and guest
   happiness across a day.
3. **No raid mode (Decided 2026-11-26, replaces the raid screen).** Conflict is implicit: while visiting
   a park you send guests in, and some of them are bad actors. There's no timer, no stars, no finish card.
4. **Soft and readable.** Pastel, squircles, tiny guests you can watch. Every crime has to be visible the moment it happens.

## Building roles (every theme maps its buildings to these)
| Role | Does | Zoo | Festival |
|---|---|---|---|
| entrance | guests spawn and leave here, entry fee | Zoo Gate | Festival Arch |
| path | walkable | Path | Boardwalk |
| attraction | appeal draws guests, has a capacity | Enclosure, Pond | Stage, Big Grill |
| shop | guests pay here, produces litter | Snack Stand | Food Truck |
| decor | raises happiness nearby | Tree | Lantern Tree |

## A park day (Default)
- Fixed-tick simulation: 10 ticks/s, seeded RNG, so it's deterministic. A day = 120 s of game time.
- Guests arrive at the entrance (rate grows with total appeal), walk the paths, visit
  attractions and shops, pay, sometimes drop litter, and leave when satisfied or unhappy.
- Happiness 0–100 per guest: + visits and nearby decor, − litter nearby, closed buildings, crowding.
- Staff are hired units, paid a wage per day. **Janitor:** cleans litter. **Guard:** patrols, catches bad actors.
- End of day: income, guests, average happiness.

## Sending people (Decided by owner; numbers are Defaults)
While **visiting** a park (a bot park until M4, then a friend's), you open a Send panel and send people
in through its gate, over time:
- **Guests:** normal guests. They spend money in that park, so the host earns.
- **Bad actors:** hooligan (wrecks an attraction or shop for a while), litterbug (litters),
  thief (steals from a shop's till), spy (copies a building's blueprint).

A bad actor's life:
1. **Hidden.** It looks and behaves like a normal guest, walking and queueing.
2. **Strike.** It does its crime. It's exposed only for those few seconds.
3. **Hide again.** It blends back in. Then it either **leaves** (and the loot reaches the sender) or
   **stays for another round**. Its urge to stay shrinks with every crime (stay chance about 80% → 55% → 30% → 10%).
4. **Caught.** Arrests need evidence:
   - an actor caught **during or after a crime**: the sender pays the host a fine that grows with every
     crime (base × crimes), and any loot it carries goes back to the host (loot is delivered only when the actor leaves);
   - a **wrongful arrest** (an honest guest, or an actor with no crime yet): the **host pays the sender**.
     A risk the host has to take. (Decided by owner 2026-11-26.)
   - **Guards** only arrest on evidence: they catch an actor mid-crime, or one they saw commit a crime
     (it's marked *wanted* and they chase it). So guards never cause wrongful arrests.
   - **The host** can click any guest to accuse it. That's the gamble.

Honest guests you send pay you **20% of what they spend** (Default).

**Crime reports (UI).** Every crime is reported to the host as it happens: a toast ("Snack Stand was
robbed: −$24"), and clicking it pans the camera there. The report says *what* and *where*, never *who*,
unless a guard saw it. Working out who it was is the host's job.

**Building pins (UI).** A small map-pin-style bubble with an icon floats above a building that needs
something: *wrecked, needs rebuilding* (click: pay to repair now, or it reopens by itself after a while),
*littered, needs cleaning* (janitors), *robbed* (info, fades). Future: damaged building models (see Roadmap).

So every bad actor is a push-your-luck bet. Damage is temporary: wrecked buildings reopen after a
while, and janitors clean the litter.
**Both directions:** bot visitors also send mixed groups into *your* park, so defending (guards,
catching, collecting fines) is playable solo.

## Building (Decided by owner 2026-11-26; numbers are Defaults)
- **Placing:** a neutral **Select** mode is the default. A build item turns on place mode with a preview; Esc,
  right-click or the same button again cancels. **R** rotates before placing. Paths and trees stay active for painting;
  other buildings return to Select after one placement (Shift keeps placing).
- **Construction and upgrades take time** (game time, since the park only runs while the game is open). The site
  shows a scaffold and a progress ring and is closed until done. Path instant, tree 5 s, shop 20 s, pond 40 s,
  enclosure 60 s; upgrades ×1.5 (Lv 2) / ×2.5 (Lv 3). Money is still paid up front.
- **Builders do the work.** A **builder shed** houses exactly one builder; more sheds mean more parallel jobs. The first
  shed and builder are free. A job needs a free builder, who walks to the site (a bean with a hard hat).
- **Specialties:** every builder builds all normal buildings at speed 1. A builder can pick **one specialty**
  (a **second** at a higher park level). For simplicity, **all specialties are available**: no XP or training for now.
  Buildings in a specialty are either *specialist-only* (only that specialist can build or upgrade them) or
  *faster with a specialist* (anyone at 1×, the specialist at 2×). The UI only shows specialties a builder can
  choose or already has, never locked ones.
  Zoo specialties: **Landscaper** (trees, hedges, gardens), **Water** (ponds, fountains, water-tank enclosure),
  **Aviary** (bird enclosures), **Heavy** (reinforced enclosures, stone), **Carpenter** (stalls, fences, decks).
- **Lending builders** (needs networking): a friend requests one of your builders, and **the owner sets the price**.
  The builder works in their park. Parked until M4.

## Money (Decided by owner 2026-11-30)
Money **can go negative**. Early on, players should be afraid of losing money; that pressure is wanted, not a bug. Today
only wages can push it below 0. Bills and other money pressure get designed later (the `economy` bundle). Buying still
needs the money up front.

## Park level (changed 2026-11-30)
Guests served and happiness fill an XP ring. **Each level-up gives 1 park point (✦)** and nothing else (Default). Everything
the level used to unlock (sheds, maximum building level, specialties, plots, size variants, fences, animals) moves into the
park tree. The send limit (3 + level) stays.

## The park tree (Decided by owner 2026-11-30, replaces the 2026-11-27 gate and tiers; Claude's fills marked Default)
The tree is the one place for progress: missions, unlocks and build paths. The goal card goes away. Players open it to
check progress and to plan.

**Model**
- **Park points (✦)** sit in the centre. They are not the park level. They come from level-ups and mission nodes, and
  purchase nodes spend them.
- **A node** has *needs* and *gets*:
  - **needs:** its parent nodes in the graph; quests (build X, a day with mood 70, ...); resources (✦, money);
    nodes in another chapter;
  - **gets** at least one thing (Default: no empty nodes, which feel like chores): ✦, money, XP, a building, an animal,
    a capability (building level, a shed, a specialty, a plot, a size variant), a chapter;
  - **parents:** one node can lead to several, and a node needs **any one** or **all** of its parents (per node);
  - a **cross-chapter need** can't be drawn as a line, so it shows as one more requirement dot ("Specialties in Your park").
- **States** (each looks different; see Look):
  - *hidden*: further than one step past an open node; no lines are drawn to it;
  - *locked*: right after an open node, but its parents aren't done; shows a lock;
  - *open*: the parents are done and the needs are in progress; empty dots, one per quest or resource, or a "2/6" chip
    for 4 or more;
  - *claimable*: every need is met; the player has to click it;
  - *claimed*: claiming is instant: it spends the ✦ and money, pays the gets, and lights the way on.
- **Rewards are paid once per park, ever** (Default). Re-picking a dropped theme doesn't pay its missions again, so
  dropping can't be farmed.
- **Dropping a theme** (on its root node's card) refunds **every ✦** spent in that chapter. Its buildings freeze (as
  before), its tab goes away, and picking it again starts it fresh.
- **Budget** (Default, to be tuned for fun): at 0.8, about **25 ✦** in total = the cheapest path to the far end of
  *Your park* (11) + the far end of one theme (8) + 6 spare. Sources: levels 2–10 give 9, chapter 1 gives 2, *Your park*
  missions give 8, theme missions about 6. So not everything can be bought, and parks differ. By 1.0 there should be
  enough for most of what a player wants.
- **No soft-lock** (Default, a rule the tests check): from any state, a node that earns ✦ is reachable without spending
  any. Defence and visiting are never bought: guards, janitors and Visit stay free, and their branches are missions only.

**Chapters**
- Vertical tabs, stacked bottom-up in the order they opened. The **most recently opened** chapter is shown by default.
  A finished chapter is grey with a crown, and can still be opened.
- A chapter opens when a node's *gets* is that chapter, so there is no fixed order after the first two.
- **Finished** (Default, Open): ch. 1 is finished when all its nodes are claimed. Any other chapter is finished when the
  far end of any one of its branches is claimed (the budget never buys a whole chapter).
- **1. A fresh start** (the old onboarding goals, a straight line; each node auto-pins in turn):
  repair the gate → name your park + $100 · connect the gate to the path → $100 · build a snack cart → $150 ·
  open the gate → the first guests + 1 ✦ · plant a tree beside a path → the Fountain · open the park tree →
  1 ✦, chapter 2, the Visit button.
- **2. Your park** (neutral). Its branches go out from the centre (Default numbers):
  - *Builders* (buy): building level 2 (1) → 2nd shed (1 + $300) → specialties (1) → building level 3 (2) → 3rd shed
    (2 + $800) → 2nd specialty (2) → 4th shed (2). That's 11 ✦ to the far end.
  - *Land* (buy): plot 1 (1) → plot 2 (1) → plot 3 (2) → plot 4 (2) → plot 5 (2). Plots still cost money when you place
    them.
  - *Bigger stands* (buy): 2×1 variants (1) → 2×2 variants (2; needs **all** of: 2×1 and building level 3).
  - *Guests* (missions): 6 different building types (+1 ✦) → a day with average mood 70 (+1) → 10 lovely strolls in a
    day (+1) → 200 guests in a day (+1).
  - *Order* (missions): hire a guard ($200) → catch a bad actor (+1 ✦; the First catch scene) → $500 in fines (+1).
  - *Neighbours* (missions): visit a park ($100) → send 5 guests (+1 ✦) → a thief you sent gets away (+1; the notice).
  - **Choose a theme** (1 ✦): needs **all** of mood 70, catch a bad actor and a thief got away, plus the quest "3
    different buildings at level 2". These are the 2026-11-27 gate's five conditions. Gets: a theme picker → a theme
    chapter.
- **Theme chapters** (5 themes, at most 2 at once). The old tier checklists become quests on single nodes. Zoo, as an example:
  zoo gate, paths and shed (1) → wood-fence habitat + capybara (1) → wall habitat + takin (2, needs specialties in *Your
  park*) → **red panda** (3 ✦ + $2,000 + "a wall habitat at comfort 80", needs **all** of: wall habitat, trees &
  fountain). That's 8 ✦ to the far end. The other branches: glass habitat (2) → otter, platypus; aviary (3) → the birds;
  snack cart (1) → hot dogs & burgers (2). Missions, 6 ✦ in two chains that are open (and free) the moment the theme is
  picked: 3 species (+1) → 5 species (+1) and 8 trees, fountains or ponds (+1); a habitat at comfort 80 (+1) → 4 habitats
  (+1) → a habitat at level 2 (+1).
  The other 4 themes follow the zoo's shape: gate, paths and shed (1) → first attraction (1) → a 2 ✦ node (needs
  specialties) → the **signature** (3 ✦ + $2,000 + an old tier-2 check, needs **all** of: the 2 ✦ node and the decor node
  (1)). That's 8 ✦ to the far end, plus food branches beside it and 6 ✦ of missions (the old tier checklists). Festival:
  arch → bandstand → picnic lawn → **stage**. Cinema: ticket booth → screen room → candy bar & lobby café → **big
  screen**. Amusement: ticket arch → teacups → Ferris wheel → **coaster**. Conference: registration desk → booth → expo
  stand & pavilion → **main stage**. A theme may play around its name in its node names ("Premiere", "Spin faster",
  "Churros!", "Coffee for all").
  **Branch out** (a mission: 3 different attractions of that theme; a theme with fewer than 3 kinds, today cinema, asks for any 3) hangs off the 2 ✦ node of the main line (zoo: wall
  habitat), 4 ✦ in, same depth in every theme; it opens the picker for a second
  theme. Tier 3 signatures stay with TIER3.

**The tree screen**
- **Background:** a dark night sky like a real star map: seeded stars, some pulsing slowly, and now and then a
  constellation fading in and out. It's part of the map, so it moves with drags and zooms (no parallax). Background
  constellations are thinner, fainter and cooler than node lines and keep clear of nodes, so they never read as part of
  the tree (Default).
- **Layout:** fixed. Ring = depth from the centre, branches = sectors, and an "all of" node sits between its parents. It's
  worked out from the graph, so it's the same every time (Default). Hidden nodes show as small faint icons with no
  lines, like stars not yet joined into a constellation; their card shows what they give, not how to get there.
- **Moving:** drag in any direction (mouse drag, or a two-finger swipe as in the park). Wheel or pinch zooms 0.5–2×.
  The map is clamped to the graph plus a margin, and Home or a double click recentres on the ✦ (Default).
- **Chapter switch:** the nodes fade out ring by ring from the outside in, like onion layers; then the new chapter's
  nodes come in ring by ring from the centre out. The ✦ in the centre stays put.
- **Node card:** clicking a node opens a half-half view, the same split as First catch. The map pans so the node is
  centred in its half, and the card sits centred in the other half (node right of centre: card on the left), at most
  420 px wide and as tall as its content. It fades in and grows from its node's side; closing fades it out and the map
  pans back. It shows a big icon, the name, Gets, and To do with live progress, plus Claim and Pin (and Drop on a theme's root). Esc or a click on the
  sky closes it. While the card is open it covers the chapter tabs.
- **The ✦ chip** next to the park name opens the tree (also **P**). It shows a count of claimable nodes (Default).

**Look of a node (Default, the owner judges)**
- **Shape = kind:** a *round* node is something you do (a mission: a star you light up by playing). A *squircle* node is
  something you buy (a solid thing, as in the shape language). A node that has quests and a price is round.
- **State = fill and light**, never colour alone:
  - *hidden*: a faint small icon;
  - *locked*: dim, with a lock badge; the line to it is an unlit fuse (a dotted cord);
  - *open*: a lit outline (hollow = not yet filled), the icon, and dots on the rim that fill as needs are met (or
    the "2/6" chip);
  - *claimable*: full colour with a slow pulse and a sparkle; the only node that moves, because it's the only one asking
    for a click;
  - *claimed*: solid and calm, with a small glint; the lines out of it are solid and warm.
- **"All of" joins:** the incoming lines meet in a small knot just before the node, and the knot lights only once
  all of them are lit.
- **Icons:** one big glyph for what you get, plus a small badge for how. For example: up arrow + small building =
  building level; hard hat + "+" = a shed; wrench = a specialty; tile + "+" = a plot; building silhouette = a new
  building; paw = an animal; coin = money; ring star = XP; ✦ = points; ribbon = a chapter; a mission's verb (hammer,
  path, heart, shield, footprints) for what it asks.
- **Motion:**
  - *claim*: the node pops (Motion's overshoot), and the gets fly to the ✦ or to the HUD;
  - then a spark burns along each outgoing fuse like a firework fuse;
  - each child's lock pops its shackle, drops and fades, and the child opens;
  - the newly reachable lines draw in like a constellation.
  Claims made outside the tree queue their fuse animations, which play the next time the tree opens (Default).

**Pins**
- The player pins nodes they're working on (Default: up to 3). Pins show under the park name, where the goal card
  was: icon, name and progress dots. A pin glows when its node becomes claimable.
- Clicking a pin opens the same card (Claim works there too) with **Open in tree**. That runs a hero transition: the tree
  scroll opens and the card travels to where it opens in the tree.

**Opening and closing: a scroll**
- **Open:**
  1. A closed scroll (both rollers together, vertical) rises from the bottom centre to the centre and overshoots a
     little on a spring.
  2. At the top of the overshoot, while it settles down and after, the rollers part sideways and reveal the sky map.
  3. The chapter tabs are ribbons hanging off the left roller (Default).
- **Close:** the same, reversed.
- **Hero card:** during the reveal it sticks to the inner edge of the roller on its side (right of the left roller, or
  left of the right one) until it reaches its place, then stops there while the roller goes on.

**First catch (Decided by owner 2026-11-29, second pass; replaces the earlier cut-in).** A guided slow-motion scene. The
first time a bad actor is caught in your park, the camera moves to the spot just before it happens and the park slows down.
The view splits in two: the action is centred in one half (the half on its side of the screen: action on the right means
the right half), and the other half holds the picture. The camera zooms and pans into the action. The effects (shout, "!",
bills flying) play to about 90% and freeze at their peak. Then the picture comes in (a close-up of the guard and the actor
with the crime's prop), with the effects still held. Next, a text bubble says what happened ("The snack stand was robbed!").
The things involved stay in colour and the rest of the park fades towards grey. The player clicks through one or more
explanation bubbles. After the last click, everything animates out and the speed comes back. The bubbles, effects,
animations and panels are our own small reusable library for later moments. Open: what visitors do during the slowdown.

## Screen layout (Default)
Top-left: park name, level with its XP ring, a thin day bar. Top-right: money, guests, mood face; crime toasts
below. Bottom centre: build bar with category tabs (Paths, Attractions, Shops, Decor, Staff). Bottom-right: a big
round Visit button. Bottom-left: pause / play / fast. Right side: the info card for whatever is selected
(building or person). Actions such as Upgrade, Repair, Demolish, Rotate and Accuse live in the cards, not in the bar.

## Visiting in person, limits and the blacklist (Decided by owner 2026-11-27; numbers are Defaults)
- **You can visit in person** (your character, M5). You can just walk around and interact, or do mischief
  yourself, with the same crimes as the actors.
- **Caught fair and square** (a guard saw you strike, or the host accused you after a crime) puts you on that
  park's **blacklist**:
  - you can't enter that park in person any more;
  - sending people there costs more (×2), and fewer people take the job: your send limit for that park is halved.
- A wrongful accusation never blacklists anyone. It still pays the sender, as today.
- **Send limit:** how many of your people can be inside one park at once. Default: 3 + your park level, halved while
  you're blacklisted there. Other conditions can be added later.
- **Duration:** the host chooses **1–7 in-game days** when the catch happens (Decided 2026-11-27). Arrests by guards
  while the host isn't deciding use the host's default (a setting, starting at 3 days).

## Park charm: why a nice park beats a spammed one (Proposed 2026-11-27, numbers are Defaults)
**How other games do it**
- *RollerCoaster Tycoon*: scenery near paths raises happiness, and long walks make guests tired and lost.
- *Planet Coaster*: every ride and shop gets a *scenery rating* from the decoration around it, and a high rating
  lets you charge more.
- *Parkitect*: a decoration level per area, and a penalty when guests see the back of house.
- *Two Point* games: each room has an *attractiveness* score from the items in it, and variety counts.
- *Planet Zoo*: habitat appeal comes from how happy the animals are.

The common pattern is "decoration near X makes X better". It's solid but well-worn.

**Our one twist: strolls matter.** Guests don't just rate buildings, they rate the **walk between stops**:
- Every path tile has a **charm** value from what's around it (within about 2 tiles):
  - **+** decor, water, and a **variety** of different buildings in view;
  - **+** some **open space** (grass tiles with nothing on them nearby);
  - **−** the **same building type repeated** close by ("seen it"; this is the anti-spam rule);
  - **−** packed clutter with no open space;
  - **−** litter, and wrecked buildings.
- When a guest reaches their next stop, the walk is scored by its average charm and its length:
  - **long and charming:** a "lovely stroll", a mood boost, and they spend more at that stop (up to +30%);
  - **long and dull:** an "ugh, that walk", a mood drop, and they spend less;
  - **short walks** are neutral, so you can't avoid charm by building tightly.
- **Spending:** what a guest will pay scales with mood. Happy guests buy at full price plus the stroll bonus; unhappy
  ones skip purchases.
- **Making it visible**, since a system you can't see isn't fun:
  - press **C** for a *charm view* that tints path tiles from dull to glowing;
  - guests show a tiny ♥ after a lovely stroll and a ~ after a dull one;
  - building cards show the charm of the paths leading to them.

## Shape language (Decided by owner 2026-11-27)
Squircles stay the signature for **solid objects**: buildings, blocks, trees, UI. Where the real thing has another
shape, use that shape as **one clear silhouette instead of many small blocks**:
- **domes:** one smooth translucent dome with a few thin net arcs, not beaded posts;
- **walls:** one continuous extruded wall following the outline, with a cap and some definition (buttresses, a darker
  base), not a ring of pillars;
- **glass:** translucent panels with a highlight stripe;
- **water:** sits *inside* a basin, below the rim, with a surface highlight, never a floating blob;
- **nets and rails:** thin lines;
- **fences:** a continuous rail with posts at intervals.

## Habitats and animals (Proposed 2026-11-27; the owner judges the feel at the end)
Instead of fixed enclosure buildings, the zoo **paints habitats**, and an animal lives in each one.

**How you use it** (built to be quick with a mouse *or* a trackpad):
1. Bottom bar → Attractions → **Habitat**, then pick a **fence type**:
   - **Fence** (wood): anyone can build it;
   - **Glass** (water habitats): needs a Water specialist;
   - **Net** (birds, a dome): needs an Aviary specialist;
   - **Wall** (reinforced): needs a Heavy specialist.
2. **Drag** a rectangle on the grid. A live preview shows the outline, the cell count and the cost.
   - **Drag again from inside or along the edge** to add more: L shapes and other outlines come from adding rectangles.
   - **Right-drag** removes cells.
   - Release, and a builder fences it (a normal construction job).
3. The **habitat card** opens on the right, where the info card lives:
   - an **animal picker**: only animals this fence type allows, each with a small drawn portrait;
   - a **needs checklist** for the chosen animal: size, water, rocks, trees, shelter;
   - one **comfort bar**.
4. **Decorate** from the card: click an item (pool, rocks, tree, shelter, waterfall), then click inside the habitat.
   It's the same ghost placement as buildings, limited to the habitat. No drag-and-drop, which is fiddly on a trackpad.

**Animals: 3 categories × 3**, avoiding the usual top picks:
| Category | Fence | Animals |
|---|---|---|
| Water | Glass | Asian small-clawed otter, capybara, platypus |
| Highlands | Wall | red panda, takin, klipspringer |
| Birds | Net | shoebill, Atlantic puffin, hornbill |

- **Needs** per animal: a minimum size, plus terrain shares (water, rocks, trees) and a shelter.
- **Comfort** sets how the animal behaves:
  - *happy*: out and active, and the habitat's appeal to guests rises;
  - *unhappy*: hides and paces, and appeal drops.
- **Park level unlocks** new animals and fence types.

**Shops are not free-shaped** (the owner's question). Free shapes suit areas (habitats, paths) but make buildings look
accidental. Instead, building types get **size variants**:
- Snack: Cart (1×1) → Hot-dog Stand (2×1) → Burger Diner (2×2);
- the festival and cinema themes get their own;
- bigger means more capacity and a higher price;
- one build-bar button per type with a small variant switcher (arrows, or 1/2/3 while placing).

## Bottom bar (Decided by owner 2026-11-27)
The build bar **auto-hides**:
- it slides down to a slim handle when you're not using it;
- it slides up when the mouse comes near the bottom edge, or with **B**;
- a pin toggle keeps it open.

## Versions and changelog (Decided by owner 2026-11-27)
- Every playable step is a **version** (`application/config/version`), with an entry in `CHANGELOG.md` and a GitHub
  release with notes.
- The game shows its version and a **"What's new"** card: once after an update, and any time from the version label.

## First start (Decided by owner 2026-11-27; steps and numbers are Defaults)
A new player gets a **run-down, neutral park and a caretaker**, not a finished zoo and a form. The park becomes a zoo,
an amusement park, a convention, a food festival or a cinema park only when the player picks a direction (goal 6). The tutorial teaches the verbs
(repair, path, build, open, decorate); strategy (charm, specialties, crime, sending) is found by playing.
- **Only for a new park.** Existing saves never see it. F9 (new park) starts it again. A **Skip** on the goal card
  marks every goal done.
- **The neutral park:** a basic theme pack of its own (gate, path, tree, bench or fountain, pond, snack cart, builder
  shed), no theme flavour, no habitats.
- **The run-down start:** today's seeded layout, in the neutral pack, with the gate **wrecked**, gaps in the path, no snack stands and no
  habitat. The builder shed and its builder are there. $500. The gate is **closed**: no guests arrive until goal 4.
- **The caretaker:** a bean standing by the gate. One speech-bubble line per goal, nothing to click through.
- **Goals** (since 2026-11-30 these are chapter 1 of the park tree, "A fresh start"; the goal card becomes pins): a small card under the park name shows the current goal and its reward (money or XP):
  1. *Repair the gate* (its pin → Repair): pins, builders, time. Then the **identity card opens as "Name your park"**.
  2. *Connect the gate to the path*: paths.
  3. *Build a snack stand*: the bar and placing.
  4. *Open the gate*: the first guests and the first end-of-day card.
  5. *Plant a tree beside a path*: the first ♥, and a hint at C (charm view).
  6. *Open the park tree* (30 XP): the caretaker points at the ✦ by the park name (or P). Themes come from the tree and
     add to the build bar (neutral pack + owned nodes). Then: "It's yours now." The card goes away.
- **Systems arrive over time:** bot friends send only honest guests until **day 3**. The first bad actor gets a
  caretaker line ("Some guests aren't who they seem. A guard helps."). The **Visit** button appears once the goals are
  done.
- **Default:** the direction pick is a one-time theme switch, the stand-in for TREE. When TREE and BIOME are designed,
  goal 6 becomes the first step of the tree and the start map gets its biome dressing; the other goals stay.

## Roadmap (updated 2026-11-27, evening)
**Done:**
- 0.1: everything up to the local network;
- 0.2: the social layer: identity, characters, chat, presence, send limits, in-person mischief, blacklist;
- 0.3–0.6: charm, shapes, bottom bar, variants, habitats and animals, progression, three more themes (released up to 0.5.0).

**Next**
1. **0.7, first start:** the onboarding above, before friends play.

2. **0.8, the park tree:** see "The park tree" (redesigned 2026-11-30).

**Ideas, not designed yet** (tickets): biomes (BIOME), an earned premium
currency (PREM), starting as a visitor in a grand park (VISIT0).

**Parked**
- Lending builders between friends. Edge cases: a dropped connection or a player leaving mid-job. Revisit with a design
  where the builder never leaves the owner's save (a contract the host runs, paid per finished job).
- Roguelike runs, meta progression, leagues and likes. Sound.

## Decided: networking (2026-11-26)
**Peer-to-peer on the local network, no server.** Each player's game is the authority for its own park:
it runs the day sim, judges the bad actors sent into it, and passes presence and chat between its visitors. Games find
each other by UDP broadcast and connect directly (Godot ENet, one channel for "my park" and one for "the
park I'm visiting"). **Parks whose owner is offline, or on another network, are unavailable. That is
accepted, not a problem to solve.** Friends elsewhere can join a shared virtual network (e.g. Tailscale);
that's their setup, not a feature. Cheating isn't a concern (friends only).
Would reverse it: the game is meant for players who don't know each other.
