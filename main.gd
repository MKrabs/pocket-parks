extends Node2D
# Entry point. Build child nodes in code here; keep main.tscn as the only scene file.

# Inside the owned 12×12 start area (cells 4..15). Every attraction and shop touches the path along y=11 from the gate.
const SEED := [
	["zoo_gate", Vector2i(4, 11)], ["pond", Vector2i(14, 9)], ["snack_stand", Vector2i(12, 12)],
	["snack_stand", Vector2i(9, 12)], ["tree", Vector2i(14, 6)], ["tree", Vector2i(15, 14)], ["tree", Vector2i(7, 15)],
	["tree", Vector2i(11, 15)], ["tree", Vector2i(10, 5)], ["builder_shed", Vector2i(6, 12)],
]
const SEED_HABITAT := Rect2i(6, 8, 3, 3)  # a small wood-fence habitat on the path
const SEED_GAPS := [6, 7, 8]  # path x missing on y=11 in the run-down start
const SEED_PARK := {"zoo_gate": "park_gate", "pond": "park_pond", "tree": "park_tree", "builder_shed": "park_shed", "path": "park_path"}  # run-down start: the neutral pack
# Bot "friends" stand in for real ones: every SEND_EVERY ticks one sends a mixed group into your park.
const BOTS := ["Mia", "Theo"]
const SEND_EVERY := 30 * ParkSim.TPS
const PICK_RADIUS := 12.0  # screen px around a person for hover and click in Select mode
const PAINT_ROLES := ["path", "decor"]  # stay in place mode after placing (paths, trees); others go back to Select
const AUTOSAVE := 30 * ParkSim.TPS  # sim ticks between saves

var grid := GridView.new()
var bar := BuildBar.new()
var zoo := ZooView.new()
var hud := Hud.new()
var sim: ParkSim
var walkers := WalkerView.new()
var visit_panel := VisitPanel.new()
var offers: Array[Dictionary] = []
var visits: Array[Dictionary] = []  # parks we sent people into: {offer, map, sim, paid}; first = the one on screen
var visiting := false
var _visit_zoo: ZooView
var _visit_walkers: WalkerView
var debug_visit := false  # tests/show_visit.gd: start inside a visit with a few people sent
var pins := PinView.new()
var fx := Feedback.new()
var first := FirstCatch.new()  # the first catch in your park: a guided slow-motion scene
var got_away := GotAwayNotice.new()  # back home: "your thief got away"; closing it counts for the park tree
var charm := CharmView.new()
var toasts := CrimeToasts.new()
var cam := IsoCamera.new()
var transition := CloudTransition.new()
var tree_screen := TreeScreen.new()  # the park tree: the ✦ chip by the park name, or P
var card := InfoCard.new()
var net := Net.new()
var chat := ChatLog.new()
var identity := IdentityCard.new()
var live := false  # the park on screen is a real one over the network (net.visit_sim), not a bot park
var _joining := {}  # a typed-address offer waiting for its park to answer (we stay home meanwhile)
var run_down := false  # a test or shot asking for the real game's new park (docs/design/game.md → First start)
var bots := true  # bot friends send groups into your park (tests switch them off)
var _acc := 0.0  # sim ticks owed
var _reported := 0  # sim.events already toasted
var _rng := RandomNumberGenerator.new()
var save_path := ""  # set in _ready when this is the real game (not a test, not a ./gd shot)
var seen_version := ""  # the version whose What's new card was last shown (in the save)
var _unsaved := 0  # sim ticks since the last save
var follow := true  # F: the camera follows your character while it walks
const FOLLOW_RATE := 3.0  # camera catch-up per second
var _chasing := false
var _ban_told := false  # this visit's "you're blacklisted here" toast is out
var _struck := false    # we did a crime in person this (live) visit: Back home walks out through the gate first
var _walking_out := false
var _present: Array = []  # names of the characters in our park but ours, last frame (arrive / leave toasts)
var goals := Goals.new()  # first-start goals; all done for tests, shots and saves from before them
const SHOW_HOLD := 10.0  # s a tests/show_*.gd script holds each step before the next change, so the owner can watch it
const LINE_EVERY := 20.0  # s between repeats of the caretaker's line while a goal waits
const KEEPER_AT := Vector2(0.0, 2.0)  # the caretaker stands beside the gate, off the path (cells)
var ask_name := true  # claiming the gate asks for the park's name; off in show scripts (the park counts as named)
var _line_in := 1.0  # s until the caretaker says the current goal's line

## T (debug) cycles the active theme (park → zoo → festival → cinema → amusement → conference): a theme shows its whole
## pack in the bar, "park" the neutral pack + the tree's nodes; placed buildings stay.
## Esc leaves place mode, or closes the card in Select mode. 1/2/3 while placing pick a size variant.
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not k.pressed or k.echo:
		return
	if tree_screen.is_open():  # the tree owns the keys while it's up: P or Esc closes it (Home recentres, in StarMap)
		if k.physical_keycode == KEY_ESCAPE:
			tree_screen.back()
		elif k.physical_keycode == KEY_P:
			tree_screen.close()
		return
	if tree_screen.pin_mode and k.physical_keycode == KEY_ESCAPE:
		tree_screen.back()  # a pin's card
	elif k.physical_keycode == KEY_P and not visiting:
		tree_screen.open()
	elif k.physical_keycode in [KEY_ENTER, KEY_KP_ENTER]:
		chat.open()
	elif k.physical_keycode == KEY_T:
		var ts: Array = Buildings.themes().keys()
		Buildings.use(ts[(ts.find(Buildings.active) + 1) % ts.size()])
		net.theme = Buildings.active
		bar.fill()
	elif k.physical_keycode in [KEY_1, KEY_2, KEY_3, KEY_4] and bar.placing:
		bar.variant(k.physical_keycode - KEY_1)
	elif k.physical_keycode == KEY_R:
		zoo.rotate_ghost(-1 if k.shift_pressed else 1)
	elif k.physical_keycode == KEY_ESCAPE:
		escape()
	elif k.physical_keycode == KEY_F:
		follow = not follow
	elif k.physical_keycode == KEY_B:
		bar.toggle()
	elif k.physical_keycode == KEY_C and not visiting:
		charm.toggle()
	elif k.physical_keycode == KEY_F9:
		hud.confirm_new_park()

## Say a line through our character: a real park's host relays it, a bot park just shows it, at home our net does both.
func say(text: String) -> bool:
	if visiting and not live:
		_hear(net.shown(), net.color, text.strip_edges().left(Net.SAY_MAX))
		return true
	return net.say(text)

## A line said in the park on screen: a bubble over the speaker and a row in the log.
func _hear(name: String, color: Color, text: String) -> void:
	chat.add(name, color, text)
	(_visit_walkers if visiting else walkers).say(name, text)

func escape() -> void:
	if zoo.item != "":
		zoo.place_item(GridView.NONE, "")
	elif zoo.selected != "":
		bar.clear()
	else:
		card.close()

## Right-click anywhere on the world cancels place mode.
func _unhandled_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT and not zoo.painting():
		bar.clear()  # painting a habitat: right-drag removes cells instead (Esc leaves)
		zoo.place_item(GridView.NONE, "")

func _ready() -> void:
	zoo.map.start_small()
	var runner: Script = get_tree().get_script()
	ask_name = runner == null or not runner.resource_path.begins_with("res://tests/show_")
	grid.map = zoo.map
	add_child(grid)
	if get_tree().current_scene == self and not OS.has_feature("movie"):
		save_path = OS.get_environment("PARK_SAVE") if OS.has_environment("PARK_SAVE") else SaveGame.PATH  # a second window on one machine
	var saved := SaveGame.read(save_path) if save_path != "" else {}
	if saved.is_empty():
		var full := not run_down and save_path == ""  # tests and shots keep the finished park
		_seed(full)
		if full:
			goals.step = Goals.LIST.size()
		else:
			goals.fresh = true
			bar.pinned = true  # chapter 1 starts with the bar pinned open; the player can unpin it
	else:
		goals = Goals.of(saved.get("goals", {}))
		Buildings.use("park")  # the bar is the neutral pack + the tree; the saved theme went into the tree (SaveGame.restore)
		sim = SaveGame.restore(saved, zoo.map)
		hud.day = saved["day"]
		bar.stolen.assign(saved["stolen"].filter(func(id: Variant) -> bool: return id is String and not Buildings.get_def(id).is_empty()))
		net.load_state(saved.get("net", {}))
		bar.pinned = saved.get("bar_pinned", false) == true
		seen_version = str(saved.get("seen_version", ""))
	sim.bots = BOTS
	zoo.sim = sim
	_rng.seed = 1
	zoo.money_changed.connect(_on_map_changed)
	add_child(zoo)
	grid.cell_hovered.connect(zoo.on_hover)
	grid.cell_clicked.connect(_on_cell_clicked)
	grid.released.connect(zoo.drag_end)

	walkers.sim = sim
	add_child(walkers)
	pins.sim = sim
	pins.map = zoo.map
	pins.cam = cam
	pins.clicked.connect(_on_pin_clicked)
	add_child(pins)
	fx.sim = sim
	fx.zoo = zoo
	fx.walkers = walkers
	fx.hud = hud
	zoo.fx = fx
	first.sim = sim
	first.map = zoo.map
	first.cam = cam
	add_child(first)  # before fx: it marks the first arrest held before Feedback puffs it
	add_child(fx)
	charm.zoo = zoo
	add_child(charm)

	bar.picked.connect(func(id: String) -> void:
		zoo.select(id)
		grid.tile_hover = id != ""
		if id != "":
			card.close())
	bar.hire.connect(func(kind: String) -> void: sim.hire(kind))
	bar.map = zoo.map
	bar.beginner = not goals.finished()
	bar.unlock.connect(func(id: String) -> void:
		if not visiting:
			tree_screen.open_on(id))
	add_child(bar)
	card.sim = sim
	card.map = zoo.map
	card.action.connect(_on_card_action)
	add_child(card)
	hud.sim = sim
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	offers = Visit.offers(rng)
	hud.visit_pressed.connect(open_picker)
	hud.new_park.connect(new_park)
	hud.name_pressed.connect(open_identity)
	hud.tree_pressed.connect(func() -> void:
		if not visiting:
			tree_screen.toggle())
	tree_screen.sim = sim
	tree_screen.changed.connect(func() -> void:
		bar.fill()  # a claim, pick or drop changes what may be built
		hud.pin_bar.show_pins(sim.tree)
		save())
	hud.pin_bar.pressed.connect(func(id: String) -> void:
		if not visiting:
			tree_screen.open_pin(id))
	hud.set_identity(net.park_name, IdentityCard.colour_of(net.colour))
	add_child(hud)
	hud.pin_bar.show_pins(sim.tree)
	hud.visit.visible = goals.finished()
	if not goals.finished():
		walkers.keeper = {"pos": Vector2(sim._entrance) + KEEPER_AT}
	identity.saved.connect(func(nick: String, park: String, colour: String) -> void:
		net.nick = nick
		net.park_name = park
		net.colour = colour
		hud.set_identity(park, IdentityCard.colour_of(colour))
		for a in sim.avatars:  # our character (keyed by the stable id) shows the new name and colour
			if a["name"] == net.player:
				a["label"] = net.shown()
				a["color"] = net.color
		save())
	add_child(identity)
	if save_path != "" and net.nick == "" and goals.finished():
		open_identity.call_deferred()  # a save from before SOC1: choose who you are (a new park asks after goal 1)
	elif save_path != "" and Changelog.should_show(seen_version, Changelog.version(), saved.is_empty()):
		hud.open_whats_new.call_deferred()
	seen_version = Changelog.version()
	net.sim = sim
	net.map = zoo.map
	net.theme = Buildings.active if sim.tree.themes().is_empty() else sim.tree.themes()[0]
	net.map_changed.connect(func() -> void:
		if live:
			_visit_zoo.rebuild())
	net.lost.connect(func() -> void:
		if live:
			toasts.add("offline", "Lost the connection: back home")
			travel_home()
		elif not _joining.is_empty():
			toasts.add("offline", "Couldn't reach %s" % _joining["name"])
			_joining = {})
	net.joined.connect(func() -> void:
		if not _joining.is_empty():
			travel_to(_joining)
			_joining = {})
	visit_panel.join_address.connect(join_address)
	net.stolen.connect(_learn)
	net.said.connect(func(name: String, color: Color, text: String, home: bool) -> void:
		if home != visiting:  # lines from our own park while we're away elsewhere aren't for this screen
			_hear(name, color, text))
	chat.typed.connect(say)
	add_child(net)  # net.player is set from here on
	sim.join_avatar(net.player, net.color, net.shown())
	visit_panel.picked.connect(travel_to)
	visit_panel.sent.connect(send)
	visit_panel.home.connect(leave_park)
	visit_panel.crime.connect(strike)
	add_child(visit_panel)
	add_child(transition)
	toasts.clicked.connect(func(o: Vector2i) -> void: cam.position = IsoGrid.to_screen(o))
	add_child(toasts)
	add_child(chat)
	got_away.closed.connect(func() -> void:
		sim.tree.seen_escape()
		save())
	add_child(got_away)
	add_child(tree_screen)

	# centre of the board top, nudged down by half the slab depth, sized to sit between the two bars
	cam.position = IsoGrid.project(Vector2(IsoGrid.SIZE) / 2.0 - Vector2(0.5, 0.5)) + Vector2(0, GridView.SLAB / 2)
	cam.zoom = Vector2.ONE * 0.74  # the whole 20×20 world, for-sale land included, between the bars
	add_child(cam)

	if debug_visit:
		visit({"name": "Clover Fields", "theme": "festival", "seed": 7, "size": "small", "guards": 1})
		for k: String in ["guest", "guest", "thief", "spy", "litterbug", "guest", "hooligan", "guest", "guest", "guest"]:
			send(k)

## The start park, free. `full`: the finished zoo. Otherwise the run-down start: wrecked gate, path gaps,
## no shops, no habitat, and closed until it opens.
func _seed(full: bool) -> void:
	zoo.map.money = 1 << 30  # seed without running out
	if not full:
		Buildings.use("park")
	var id := func(z: String) -> String: return z if full else SEED_PARK[z]
	for s in SEED:
		if full or Buildings.get_def(s[0])["role"] != "shop":
			zoo.map.place(id.call(s[0]), s[1])
	if full:
		var hab := zoo.map.paint("habitat", SEED_HABITAT)
		for i in 2:
			zoo.map.buy_animal(hab, "red_panda")
	for x in range(5, 16):
		if full or not x in SEED_GAPS:
			zoo.map.place(id.call("path"), Vector2i(x, 11))
	zoo.map.money = ParkMap.START_MONEY  # the seeded zoo is free
	sim = ParkSim.new(zoo.map, 1)
	if not full:
		sim.closed[SEED[0][1]] = ParkSim.UNTIL_REPAIRED
		sim.open = false

## Your park to disk (no-op in tests and shots).
func save() -> void:
	if save_path != "":
		var d := SaveGame.pack(zoo.map, sim, hud.day, bar.stolen, net.state())
		d["bar_pinned"] = bar.pinned  # ponytail: a UI pref riding in the park save; own settings file if more prefs come
		d["seen_version"] = seen_version
		d["goals"] = goals.state()
		SaveGame.write(save_path, d)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()

## F9, confirmed: forget the saved park and start over from the run-down one in the neutral park pack.
func new_park() -> void:
	if save_path != "":
		DirAccess.remove_absolute(save_path)
	save_path = ""  # this instance must not save the old park on its way out
	get_tree().reload_current_scene()  # _seed's run-down start switches to the park pack

func _process(delta: float) -> void:
	first.hold = tree_screen.is_open()
	AnimalView.speed = 1 if visiting else hud.speed * first.scale()  # animals follow the sim's speed, like walkers
	_acc += delta * ParkSim.TPS * first.scale()  # slow motion only happens at home
	while _acc >= 1.0:
		step_world()
		_acc -= 1.0
	zoo.show_wrecked(sim.closed)
	toasts.floor_y = card.top() if card.is_open() else INF
	grid.lit_plot = card.plot
	card.ceiling = hud.right_bottom() + Hud.MARGIN
	zoo.map.money = sim.money  # the sim owns money while the day runs; building spends from the map
	toasts.top = maxf(CrimeToasts.TOP, hud.right_bottom() + 10)
	zoo.map.xp = sim.xp
	net.level = ParkLevel.of(sim.xp)
	_presence(Net.others(sim, net.player))
	if visiting:
		_visit_zoo.show_wrecked((net.visit_sim.closed if net.visit_sim else {}) if live else visits[0]["sim"].closed)
		visit_panel.show_ledger(_inside(), sim.money)
		visit_panel.show_crimes(here().crimes_for(net.player) if here() else [])
		var days := _banned()
		if days > 0 and not _ban_told:
			_ban_told = true
			toasts.add("wrecked", "Blacklisted here for %d day%s: your character went home" % [days, "" if days == 1 else "s"])
			sim.join_avatar(net.player, net.color, net.shown())
			_walking_out = false
		var me_ := my_avatar()
		if _walking_out and (me_.is_empty() or me_["cell"] == here()._entrance and me_["path"].is_empty()):
			_walking_out = false
			travel_home()
		visit_panel.show_here(Net.others(here(), net.player))
	else:
		_hover(get_global_mouse_position(), get_viewport().get_mouse_position())
		_tick_goals(delta)
		if sim.tree.got_away_pending != "" and not got_away.is_open() and first.phase == "" and not transition.visible:
			got_away.open(sim.tree.got_away_pending)
	var me := my_avatar()
	if me.is_empty() or not follow or transition.visible or first.phase != "":
		_chasing = false
	elif not me["path"].is_empty() or _chasing:  # keeps easing in after the walk ends
		var at := IsoGrid.project(me["pos"])
		cam.position = cam.position.lerp(at, 1.0 - exp(-FOLLOW_RATE * delta))
		_chasing = not me["path"].is_empty() or cam.position.distance_to(at) > 2.0

## First-start goals: they move on as chapter 1's nodes are claimed (from their pins or the tree; claiming the gate
## then asks for the park's name), and the caretaker says the waiting goal's line every LINE_EVERY s.
func _tick_goals(delta: float) -> void:
	if goals.finished():
		return
	var was := goals.step
	if goals.follow(sim.tree):
		if was == 0 and ask_name:
			open_identity("Name your park")
		_goal_changed()
		return
	_line_in -= delta
	if _line_in <= 0.0:
		_line_in = LINE_EVERY
		walkers.say(WalkerView.KEEPER, goals.line(zoo.map, sim))

func _goal_changed() -> void:
	hud.visit.visible = goals.finished()
	_line_in = 0.8
	save()
	if goals.finished():
		_keeper_says(Goals.FAREWELL)
		bar.beginner = false
		bar.fill()  # everything else appears

## The caretaker steps out by the gate (if gone), says `line` and leaves once the goals are done.
func _keeper_says(line: String) -> void:
	walkers.keeper = {"pos": Vector2(sim._entrance) + KEEPER_AT}
	walkers.say(WalkerView.KEEPER, line)
	get_tree().create_timer(WalkerView.BUBBLE_TIME).timeout.connect(func() -> void:
		if goals.finished():
			walkers.keeper = {})

## Who is in our park in person: the HUD chip, and a toast as each one arrives or leaves (only while we're home).
func _presence(list: Array) -> void:
	var names := list.map(func(p: Array) -> String: return p[0])
	if not visiting:
		for n: String in names:
			if not n in _present:
				toasts.add("visiting", "%s is visiting" % n)
		for n: String in _present:
			if not n in names:
				toasts.add("visiting", "%s left" % n)
	_present = names
	hud.set_visitors(list)

## The park on screen: ours, the bot park we visit, or the live mirror (null while it connects).
func here() -> ParkSim:
	return net.visit_sim if live else visits[0]["sim"] if visiting else sim

## Our character in the park on screen, {} if it isn't there (yet).
func my_avatar() -> Dictionary:
	var s := here()
	for a in s.avatars if s else []:
		if a["name"] == net.player:
			return a
	return {}

## Walk our character to `cell` along paths. A real park's host does the walking.
func walk_to(cell: Vector2i) -> bool:
	return net.move_avatar(cell) if live else here().move_avatar(net.player, cell)

## Select mode: lift the person or building under the mouse and name it in the tooltip.
func _hover(world: Vector2, screen: Vector2) -> void:
	var free := zoo.selected == "" and zoo.item == "" and not get_viewport().gui_get_hovered_control()  # nothing through panels
	var g := person_at(world) if free else -1
	var s := staff_at(world) if free and g < 0 else -1
	var cell := IsoGrid.to_cell(world)
	var o: Vector2i = zoo.map.occupied.get(cell, GridView.NONE) if free and g < 0 and s < 0 else GridView.NONE
	walkers.hovered = g
	walkers.hovered_staff = s
	if o != zoo.lifted:
		zoo.highlight(o)
	var text := ""
	if g >= 0:
		text = InfoCard.guest_title(_guest(g))
	elif s >= 0:
		text = (sim.staff[s]["kind"] as String).capitalize()
	elif charm.visible and o != GridView.NONE and Buildings.get_def(zoo.map.buildings[o])["role"] == "path":
		text = CharmView.breakdown(sim.charm_terms(cell), sim.charm(cell))
	elif o != GridView.NONE:
		var i := zoo.map.item_at(o, cell)
		text = InfoCard.building_name(zoo.map, o) if i < 0 else Animals.ITEMS[zoo.map.habitats[o]["items"][i]["id"]]["name"]
	card.hover(text, screen)

func _guest(id: int) -> Dictionary:
	for g in sim.guests:
		if g["id"] == id:
			return g
	return {}

## One world tick: your park (at the HUD speed at home, 1× while away) and every visited park at 1×.
## Money the visited parks owe us (or we owe them) moves into our sim; stolen blueprints join the build bar.
func step_world() -> void:
	advance(1 if visiting else hud.speed)  # your park: bot senders + crime toasts
	sim.step_avatars()  # characters walk at 1×, paused or not
	for v in visits.duplicate():
		var vs: ParkSim = v["sim"]
		vs.step()
		vs.step_avatars()
		if vs.tick >= ParkSim.DAY_TICKS:
			vs.new_day()  # ponytail: bot parks loop their day; our people still inside are dropped
		_collect(v)
		_learn(vs.blueprints.get(Visit.ME, []) + vs.blueprints.get(net.player, []))
		var t := vs.sent_by(Visit.ME)
		if t["got_away"]:
			sim.tree.escaped(v["offer"]["name"])
		if not (visiting and not live and v == visits[0]) and t["guests"] + t["hidden"] + t["wanted"] == 0:
			visits.erase(v)  # left behind and nobody of ours is inside any more

## Stolen blueprints join the build bar (each id once).
func _learn(ids: Array) -> void:
	var fresh := ids.filter(func(id: Variant) -> bool: return id is String and not id in bar.stolen and not Buildings.get_def(id).is_empty())
	if not fresh.is_empty():
		bar.stolen.append_array(fresh)
		bar.fill()

## visit() behind the cloud transition (the swap happens at full cover).
func travel_to(offer: Dictionary) -> Tween:
	return transition.play(cam, offer["name"], visit.bind(offer), true)

## go_home() behind the cloud transition, clouds rolling the other way.
func travel_home() -> Tween:
	return transition.play(cam, net.park_name, go_home, false)

## Swap the view to the offer's park (reusing its sim if we were already there). A live offer connects to its game.
func visit(offer: Dictionary) -> void:
	if offer.get("live", false):
		_visit_live(offer)
		return
	var v: Dictionary = {}
	for w in visits:
		if w["offer"]["name"] == offer["name"]:
			v = w
	if v.is_empty():
		var opened := Visit.open(offer)
		v = {"offer": offer, "map": opened[0], "sim": opened[1], "paid": 0}
	visits.erase(v)
	visits.push_front(v)
	visits.resize(mini(visits.size(), Visit.KEEP + 1))  # the visited one + up to KEEP left behind
	_visit_zoo = ZooView.new()
	_visit_zoo.map = v["map"]
	_visit_walkers = WalkerView.new()
	_visit_walkers.sim = v["sim"]
	_visit_walkers.me = Visit.ME
	(v["sim"] as ParkSim).join_avatar(net.player, net.color, net.shown())
	_enter_visit(offer["name"])

## The identity card, filled with who we are now (a first start suggests the login as the name).
func open_identity(title := "Who are you?") -> void:
	var login := OS.get_environment("USER") if OS.has_environment("USER") else OS.get_environment("USERNAME")
	identity.open(net.nick if net.nick != "" else login.capitalize().left(IdentityCard.NAME_MAX), net.park_name, net.colour, title)

## The Visit picker, with our own address for a friend to type.
func open_picker() -> void:
	visit_panel.source = func() -> Dictionary:
		var ip := Net.local_address(IP.get_local_addresses())
		return {"nearby": net.offers(), "bots": offers, "listening": net.udp_port, "player": net.shown(),
			"own": "%s:%d" % [ip, net.port] if ip != "" and net.port > 0 else ""}
	visit_panel.open()

## A typed address: connect while staying home, travel once it answers (net.joined), toast if it never does.
func join_address(text: String) -> void:
	var a := Net.parse_address(text)
	if a.is_empty():
		toasts.add("wrecked", "Not an address: %s" % text)
		return
	var shown: String = a["ip"] if a["port"] == Net.GAME_PORT else "%s:%d" % [a["ip"], a["port"]]
	if not net.join(a["ip"], a["port"]):
		toasts.add("offline", "Couldn't reach %s" % shown)
		return
	_joining = {"name": shown, "player": "", "theme": "", "ip": a["ip"], "port": a["port"], "live": true, "joined": true}

## A real nearby park: an empty mirror now, the views fill as its map and live state arrive.
func _visit_live(offer: Dictionary) -> void:
	var ok_ := net.visit_map != null if offer.get("joined", false) else net.join(offer["ip"], offer["port"])
	if not ok_:  # a typed address is already connected (or dropped during the clouds)
		toasts.add("offline", "Couldn't reach %s" % offer["name"])
		return
	live = true
	_visit_zoo = ZooView.new()
	_visit_zoo.map = net.visit_map
	_visit_zoo.sim = net.visit_sim  # construction sites show their scaffold
	_visit_walkers = WalkerView.new()
	_visit_walkers.sim = net.visit_sim
	_enter_visit("%s · %s" % [offer["name"], offer["player"]] if offer["player"] != "" else offer["name"])

func _enter_visit(title: String) -> void:
	card.close()
	card.hover("", Vector2.ZERO)
	bar.clear()
	grid.map = null  # bot parks own all their land
	if charm.visible:
		charm.toggle()  # charm view is for your own park
	for n in [zoo, walkers, pins, fx, first, bar, hud]:
		n.hide()
	sim.leave_avatar(net.player)  # we're away: our character is in the other park
	add_child(_visit_zoo)
	add_child(_visit_walkers)
	visiting = true
	sim.tree.add("visited", 1)  # bot parks count: "Visit a park" is doable alone
	_ban_told = false
	_struck = false
	_walking_out = false
	visit_panel.watch(title)

## Days we're still blacklisted in the park on screen (0 = not). A real host tells us with our ledger.
func _banned() -> int:
	return int(net.visit_ledger.get("banned", 0)) if live else int(visits[0]["sim"].blacklist.get(net.player, 0))

## Our character does `kind` (ParkSim.CRIMES) at the building beside it, in the park on screen.
func strike(kind: String) -> bool:
	if not visiting:
		return false
	_struck = _struck or live
	return net.strike(kind) if live else here().avatar_strike(net.player, kind)

## Back home: after a crime in a real park our character first walks out through the gate, so the host hands over
## the loot while we're still connected (a bot park settles at once in go_home).
func leave_park() -> void:
	if live and _struck and not my_avatar().is_empty() and walk_to(net.visit_sim._entrance):
		_walking_out = true
	else:
		travel_home()

## Send one person of `kind` into the park on screen. False if not visiting, too poor, at the send limit, or a real
## park that hasn't answered yet. The park charges the price through its ledger (send_paid): a bot park's is paid
## here at once, a real host's arrives with its next ledger message, and a send the host refuses costs nothing.
func send(kind: String) -> bool:
	if not visiting or sim.money < Visit.PRICES[kind] or not VisitPanel.can_send(_inside()):
		return false
	if live:
		if not net.send_person(kind):
			return false
	else:
		var v: Dictionary = visits[0]
		if not v["sim"].send_paid(kind, Visit.ME, ParkLevel.of(sim.xp)):
			return false
		_collect(v)
	sim.tree.add("sent", 1)  # anyone sent counts; ponytail: a live host refusing it at our limit still counted
	return true

## What we have inside the park on screen, with our send limit there.
func _inside() -> Dictionary:
	return net.visit_ledger if live else visits[0]["sim"].sent_by(Visit.ME)

## Money a bot park's ledger moved since we last looked comes into (or out of) our sim.
func _collect(v: Dictionary) -> void:
	var owed: int = v["sim"].ledger.get(Visit.ME, 0) + v["sim"].ledger.get(net.player, 0)  # our people + our character
	sim.money += owed - v["paid"]
	v["paid"] = owed

## Back to your park; the visited one keeps running while our people are inside.
func go_home() -> void:
	if not visiting:
		return
	visiting = false
	if not live:
		(visits[0]["sim"] as ParkSim).leave_avatar(net.player)
	sim.join_avatar(net.player, net.color, net.shown())  # back at our gate
	grid.map = zoo.map
	live = false
	net.leave()
	_visit_zoo.queue_free()
	_visit_walkers.queue_free()
	visit_panel.close()
	for n in [zoo, walkers, pins, fx, first, bar, hud]:
		n.show()

## Run `ticks` sim steps: bots send their groups on schedule, new crimes become toasts.
func advance(ticks: int) -> void:
	for i in ticks:
		sim.step()
		if bots and sim.open and sim.tick % SEND_EVERY == 0 and sim.tick < ParkSim.DAY_TICKS:
			var kinds: Array = []
			for k in _rng.randi_range(2, 4):
				kinds.append("guest")
			for k in 0 if goals.honest_only(hud.day) else _rng.randi_range(0, 2):
				kinds.append(ParkSim.KINDS[_rng.randi_range(1, ParkSim.KINDS.size() - 1)])
			send_group(BOTS[_rng.randi() % BOTS.size()], kinds)
	_unsaved += ticks
	if _unsaved >= AUTOSAVE:
		_unsaved = 0
		save()
	for e: Dictionary in sim.events.slice(_reported):
		toasts.add(e["kind"], _report(e), e["origin"], e)
	if goals.fresh and not goals.warned and sim.events.size() > _reported:
		goals.warned = true
		_keeper_says(Goals.WARNING)
	_reported = sim.events.size()
	for u: Dictionary in sim.leveled:
		toasts.add("levelup", "%s is now a Lv %d %s specialist" % [u["name"], u["level"], Specialties.ALL[u["spec"]]["name"]], u["shed"])
		if zoo.view_at(u["shed"]):
			Motion.bounce(zoo.view_at(u["shed"]))
	sim.leveled.clear()

## A bot friend sends people in (shuffled, so actors hide among the guests).
func send_group(bot: String, kinds: Array) -> void:
	var order := kinds.duplicate()
	for i in range(order.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t: Variant = order[i]
		order[i] = order[j]
		order[j] = t
	for k: String in order:
		sim.send(k, bot)

func _report(e: Dictionary) -> String:
	var name := _name(e["origin"])
	match e["kind"]:
		"robbed": return "%s was robbed: −$%d" % [name, e["amount"]]
		"wrecked": return "%s was wrecked" % name
		"littered": return "Litter around %s" % name
		_: return "Someone studied the %s" % name

func _name(origin: Vector2i) -> String:
	return Buildings.get_def(zoo.map.buildings[origin])["name"] if zoo.map.buildings.has(origin) else "a building"

## Accuse a person by sim id; the outcome becomes a toast. {} if nobody has that id.
## Bots settle at once: the sim already moved the fine or the payment into your money.
func accuse(person_id: int) -> Dictionary:
	var r := sim.accuse(person_id)
	if r.is_empty():
		return r
	if r["wrongful"]:
		toasts.add("wrongful", "Wrongful arrest: you paid $%d" % r["fine"])
	else:
		var back := ", $%d back" % r["loot"] if r["loot"] > 0 else ""
		toasts.add("caught", "Caught a %s: +$%d fine%s" % [r["kind"], r["fine"], back])
	zoo.map.money = sim.money
	return r

## Accuse another player's character: caught after a crime (fined, blacklisted for `days`) or wrongful (we pay).
func accuse_visitor(name: String, days: int) -> Dictionary:
	var r := sim.accuse_avatar(name, days)
	if r.is_empty():
		return r
	if r["wrongful"]:
		toasts.add("wrongful", "Wrongful accusation: you paid %s $%d" % [name, r["fine"]])
	else:
		toasts.add("caught", "Caught %s: +$%d, blacklisted for %d day%s" % [name, r["fine"] + r["loot"], r["days"], "" if r["days"] == 1 else "s"])
	zoo.map.money = sim.money
	return r

## Id of the nearest guest drawn within PICK_RADIUS screen px of a world point, or -1.
func person_at(world: Vector2) -> int:
	var drawn := sim.guests.filter(func(g: Dictionary) -> bool: return g["state"] != "visit")  # inside = not drawn
	var i := _nearest(world, drawn.map(func(g: Dictionary) -> Vector2: return WalkerView.spot(g)))
	return drawn[i]["id"] if i >= 0 else -1

## Name of the nearest other player's character within PICK_RADIUS screen px, or "".
func visitor_at(world: Vector2) -> String:
	var others := sim.avatars.filter(func(a: Dictionary) -> bool: return a["name"] != net.player)
	var i := _nearest(world, others.map(func(a: Dictionary) -> Vector2: return a["pos"]))
	return others[i]["name"] if i >= 0 else ""

## Index of the nearest staff member within PICK_RADIUS screen px, or -1.
func staff_at(world: Vector2) -> int:
	return _nearest(world, sim.staff.map(func(s: Dictionary) -> Vector2: return s["pos"]))

func _nearest(world: Vector2, cells: Array) -> int:
	var best := -1
	var best_d := PICK_RADIUS / cam.zoom.x
	for i in cells.size():
		var d := world.distance_to(IsoGrid.project(cells[i]) - Vector2(0, WalkerView.LIFT + 5))
		if d < best_d:
			best = i
			best_d = d
	return best

## Left-click on the ground: place in place mode (back to Select unless painting or Shift), else select.
func _on_cell_clicked(cell: Vector2i, button: MouseButton, shift := false) -> void:
	if zoo.painting() and not visiting and button in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		zoo.drag_start(cell, button == MOUSE_BUTTON_RIGHT)
		return
	if button != MOUSE_BUTTON_LEFT:
		return
	if visiting:
		walk_to(cell)  # someone else's park: you walk and send people, you don't build or accuse
		return
	if zoo.item != "":  # decorating a habitat: back to its card unless Shift keeps placing
		var o := zoo.item_in
		if zoo.on_click(cell) and not (shift or Input.is_key_pressed(KEY_SHIFT)):
			zoo.place_item(GridView.NONE, "")
			card.show_building(o)
		return
	var id := zoo.selected
	if id == "" and (shift or Input.is_key_pressed(KEY_SHIFT)):
		walk_to(cell)  # Shift+click: plain clicks stay for selecting
	elif id == "":
		select_at(cell, get_global_mouse_position())
	elif zoo.on_click(cell) and not Buildings.get_def(id)["role"] in PAINT_ROLES and not (shift or Input.is_key_pressed(KEY_SHIFT)):
		bar.clear()

## Select mode click: a person near `world` gets the card, else the building on `cell`, else the card closes.
func select_at(cell: Vector2i, world: Vector2) -> void:
	var g := person_at(world)
	var s := staff_at(world)
	var v := visitor_at(world)
	if v != "":
		card.show_visitor(v)
	elif g >= 0:
		card.show_person(g)
	elif s >= 0:
		card.show_staff(s)
	elif zoo.map.occupied.has(cell):
		card.show_building(zoo.map.occupied[cell])
		card.item = zoo.map.item_at(card.origin, cell)  # a habitat's decor item: the card offers to remove it
	elif zoo.map.buyable(ParkMap.plot_of(cell)):
		card.show_plot(ParkMap.plot_of(cell))
	else:
		card.close()

func _on_pin_clicked(origin: Vector2i, _kind: String) -> void:
	card.show_building(origin)

func _on_card_action(what: String) -> void:
	var o := card.origin
	if what.begins_with("spec_"):
		zoo.map.toggle_specialty(o, what.trim_prefix("spec_"))
		return
	if what.begins_with("item_"):  # decorate: the ghost, limited to this habitat
		bar.clear()
		card.close()
		zoo.place_item(o, what.trim_prefix("item_"))
		return
	match what:
		"unlock":  # a stalled site's "Requires" link
			if not visiting:
				tree_screen.open_on(card.link_node)
		"remove_item":
			zoo.map.money = sim.money
			if zoo.map.remove_item(o, card.item):
				card.item = -1
				zoo.rebuild()
		"buy":
			zoo.map.money = sim.money
			if zoo.map.buy(card.plot):
				sim.money = zoo.map.money
				grid.queue_redraw()
				card.close()
		"buy_animal":
			if sim.buy_animal(o, card.pick):
				zoo.rebuild()  # hands money and layout (comfort → appeal) back to the sim
		"upgrade":
			if card.staff >= 0:
				sim.upgrade_staff(card.staff)  # map money follows in _process
			else:
				zoo.upgrade(o)
		"demolish":
			if zoo.demolish(o):
				card.close()
		"repair":
			var before := sim.money
			if sim.repair(o):
				toasts.add("repaired", "Repaired %s: −$%d" % [_name(o), before - sim.money], o)
				zoo.map.money = sim.money
		"accuse":
			if card.visitor != "":
				accuse_visitor(card.visitor, card.days)
			else:
				accuse(card.person)
			card.close()

## ZooView rebuilt after a place/remove: the map paid for it, hand money and layout back to the sim.
func _on_map_changed(money: int) -> void:
	sim.money = money
	sim.load_map(zoo.map)
