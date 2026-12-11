class_name TreeScreen
extends CanvasLayer
# The park tree screen (docs/design/game.md → The tree screen). A scroll (ScrollReveal) opens over the park onto a night
# sky (StarMap); the chapters are ribbons off its left roller. One chapter's nodes (TreeNodeView) sit around the ✦ hub,
# laid out by TreeLayout. A click on a node opens the half-half card (InsetPanel.place): gets, needs with live
# progress, Claim, the theme picker on a claimed picker node, Drop on a theme's root. A claim plays TreeMotion's pop →
# fuse → lock → reveal; a chapter switch plays the onion (out ring by ring; in, the lines lead and the nodes follow). The pure helpers at the bottom are what the tests read.

signal changed  # a claim, a pick or a drop: main saves
signal closed

const RING_GAP := 120.0
const PICK_R := 34.0  # map px around a node that count as clicking it
const KNOT_AT := 18.0  # px before an "all of" node where its lines meet
const HUB_R := 40.0  # the hub's circle; its lines start at its rim
# The node card (owner tunes these by feel): it fades in and grows from its side nearest the node; closing mirrors it.
const CARD_W := 420.0  # at most this wide, centred in its half, as tall as its content
const CARD_IN := 0.22  # s
const CARD_OUT := 0.16  # s
const CARD_FROM := 0.92  # the scale it grows from and shrinks back to
const CARD_IN_TRANS := Tween.TRANS_BACK  # a hint of overshoot (about 1 % over a grow this short)
const CARD_OUT_TRANS := Tween.TRANS_CUBIC
const FOLLOW_PAD := 60.0  # map px kept around a claim's nodes when the map zooms out to show them (node + falling lock)

var sim: ParkSim  # the tree is sim.tree (a restore replaces it)
var chapter := ""
var scroll: ScrollReveal
var sky := SkyArea.new()
var map := StarMap.new()
var card := PanelContainer.new()
var card_id := ""
var _title := Label.new()
var _layer := Node2D.new()  # the chapter's lines and nodes (the hub stays put)
var _hub := Hub.new()
var _pos := {}
var _depth := {}
var _dots := {}  # id -> Dot
var _lines := {}  # [from, to] -> Line; from "" = the hub, to "knot:<id>" = into an all-of knot
var _knots := {}  # id -> Knot
var _anim := {}  # a claim playing: {id, t, before: id -> state}
var _switch := {}  # a chapter switch playing: {t, to}
var _moment := {}  # a chapter finished by the claim playing: {ch, next, by, t, crowned, next_in, ...}; steps after the claim
var _finish_text := Label.new()
var _fireworks := Fireworks.new()
var _refresh_in := 0.0
var _confirm_drop := false
var _float := Control.new()  # holds the card above the scroll (in screen px), so it can ride a roller
var pin_mode := false  # the card was opened from a pin, over the park, with Open in tree
var queue: Array = []  # claims made outside the tree, still to play: {id, before: ParkTree}
var _hero := {}  # Open in tree playing: {from, to} card x
var _shown := false  # the scroll is fully open
var _card_key: Array = []  # what the card's rows were built from (_fill_card)
var _back: Control  # Hud.modal's backdrop, up behind the pin card
var _card_tw: Tween  # the card coming in or going out
var _card_side := 0.5  # where the card grows from, as a share of its width: 1 = its right edge (node on the right)
var _mid_y := 0.0  # the card's vertical centre, screen px
var _pan_home: Variant = null  # the map's pan before the card opened; it pans back there when the card closes
var _bump_pin := false  # Pin / Unpin was just pressed: the new button bounces
var _home := {}  # {pan, zoom}: the view before a claim zoomed out to follow its children, until the map is back
var star_seed := -1  # the claim star's path (StarPath.build); -1 = a new one each claim (a show script fixes it)

class SkyArea extends Control:  # the scroll's content: passes clicks, drags and wheels to the map, not the park
	var screen: TreeScreen
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouse and screen.scroll.tab_at(screen.scroll.get_local_mouse_position()) >= 0:
			return  # a ribbon: the scroll takes it
		screen.map._unhandled_input(event.xformed_by(get_global_transform()))
		accept_event()

class Dot extends Node2D:  # one node; redraws itself every frame only while claimable
	var d: Dictionary
	var state := ""
	var done := 0
	var total := 0
	var lock := true
	var pts := Vector2i.ZERO  # the ✦ need's progress (ParkTree.points_need)
	var t := 0.0
	var sel := 0.0:  # 0..1, the red "selected" glow; TreeScreen._glow fades it with the card
		set(v):
			sel = v
			queue_redraw()
	var tw: Tween
	func show_as(s: String, n: Vector2i, with_lock := true, p := Vector2i.ZERO) -> void:
		if s != state or n != Vector2i(done, total) or with_lock != lock or p != pts:
			state = s
			done = n.x
			total = n.y
			lock = with_lock
			pts = p
			queue_redraw()
	func _process(delta: float) -> void:
		if state == "claimable":
			t += delta
			queue_redraw()
	func _draw() -> void:
		TreeNodeView.draw_node(self, Vector2.ZERO, d["kind"], state, d["icon"], d["badge"], done, total, t, lock, pts, sel)

class Line extends Node2D:  # mode: "" (not drawn), lit, fuse, burn (spark at k), reveal (drawing in to k)
	var a: Vector2
	var b: Vector2
	var mode := ""
	var k := 0.0
	var grow := 1.0:  # a lit line or fuse drawing in from a during a chapter switch
		set(v):
			if v != grow:
				grow = v
				queue_redraw()
	func show_as(m: String, at := 0.0) -> void:
		if m != mode or at != k:
			mode = m
			k = at
			queue_redraw()
	func _draw() -> void:
		match mode:
			"lit", "fuse": if grow > 0.0: TreeNodeView.draw_edge(self, a, a.lerp(b, grow), mode == "lit")
			"burn": TreeMotion.draw_burning(self, a, b, k)
			"reveal": if k > 0.0: TreeNodeView.draw_edge(self, a, a.lerp(b, k), false)

class Knot extends Node2D:
	var lit := false
	func _draw() -> void:
		TreeNodeView.draw_knot(self, Vector2.ZERO, lit)

class Lock extends Node2D:  # a breaking lock during a claim
	var pose := Vector3(0, 0, 1)
	func _draw() -> void:
		TreeNodeView.draw_lock(self, Vector2(0, pose.y), pose.x, pose.z)

class Hub extends Node2D:  # the ✦ in the centre with the points to spend
	var points := 0:
		set(v):
			points = v
			queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, HUB_R,Color(Palette.BUTTER, 0.12), true, -1.0, true)
		TreeNodeView.draw_icon(self, "point", Vector2(0, -6), 24.0, Palette.BUTTER)
		var s := str(points)
		var w := Palette.FONT_BOLD.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string(Palette.FONT_BOLD, Vector2(-w / 2.0, 42), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Palette.STAR)

class Glow extends Node2D:  # chapter finished: a warm ring runs out from the hub, each node glows as it passes
	var spots: Array = []  # the chapter's node positions
	var reach := 1.0  # the farthest one's distance
	var t := 0.0:
		set(v):
			t = v
			queue_redraw()
	func _draw() -> void:
		var k := (t - TreeMotion.WAVE_AT) / TreeMotion.WAVE_TIME
		if k > 0.0 and k < 1.0:
			var rr := lerpf(HUB_R, reach, k)
			draw_arc(Vector2.ZERO, rr, 0.0, TAU, 128, Color(Palette.BUTTER, 0.12 * (1.0 - k)), 26.0, true)
			draw_arc(Vector2.ZERO, rr, 0.0, TAU, 128, Color(Palette.BUTTER, 0.5 * (1.0 - k)), 3.0, true)
		for p: Vector2 in spots:
			var a := TreeMotion.glow(t, p.length() / reach)
			for j in 3 if a > 0.0 else 0:  # soft: three discs, wider each
				draw_circle(p, TreeNodeView.R * (1.3 + 0.45 * j), Color(Palette.BUTTER, 0.22 * a), true, -1.0, true)

class Fireworks extends Node2D:  # chapter finished, in sky px: rockets rise and burst into sparks that slow, fall, fade
	var bursts: Array = []  # {at, t: s since its burst (negative: the rocket still rising), cols: [main, glitter]}
	func add(at: Vector2, cols: Array) -> void:
		bursts.append({"at": at, "t": -TreeMotion.ROCKET_TIME, "cols": cols, "turn": randf() * TAU})
	func _process(delta: float) -> void:
		if bursts.is_empty():
			return
		for b: Dictionary in bursts:
			b["t"] += delta
		bursts = bursts.filter(func(b: Dictionary) -> bool: return b["t"] < TreeMotion.BURST_LIFE)
		queue_redraw()
	func _draw() -> void:
		for b: Dictionary in bursts:
			var t: float = b["t"]
			var at: Vector2 = b["at"]
			var cols: Array = b["cols"]
			if t < 0.0:  # the rocket: a bright head on a short warm tail
				var p := at + Vector2(0.0, -TreeMotion.ROCKET_RISE * t / TreeMotion.ROCKET_TIME)
				draw_line(p, p + Vector2(0.0, 28.0), Color(Palette.BUTTER, 0.45), 3.0, true)
				draw_circle(p, 3.5, Palette.CLOUD, true, -1.0, true)
				continue
			if t < 0.25:  # the flash
				draw_circle(at, 18.0 + 60.0 * t, Color(cols[0], 0.35 * (1.0 - t / 0.25)), true, -1.0, true)
			for j in TreeMotion.SPARKS:
				var dir := Vector2.from_angle(b["turn"] + TAU * j / TreeMotion.SPARKS)
				var speed := TreeMotion.SPARK_SPEED * (0.7 + 0.15 * (j % 3))  # three shells, one inside the other
				var s := TreeMotion.spark(t, dir, speed)
				var s0 := TreeMotion.spark(maxf(t - 0.09, 0.0), dir, speed)  # a short streak behind
				var c: Color = cols[j % 2]
				draw_line(at + Vector2(s0.x, s0.y), at + Vector2(s.x, s.y), Color(c, s.z * 0.7), 2.5, true)
				draw_circle(at + Vector2(s.x, s.y), 0.6 + 2.8 * s.z, Color(c, s.z), true, -1.0, true)  # shrinks as it fades

class Crown extends Node2D:  # chapter finished, in screen px: sparkles up in the hub, laps it, flies to the ribbon, clicks in
	var t := 0.0  # s since TreeMotion.CROWN_AT
	var hub := Vector2.ZERO
	var dest := Vector2.ZERO
	var col := Palette.BUTTER
	var trail: Array[Vector2] = []  # where it was, newest first
	func step(at: float) -> void:
		t = at
		trail.push_front(TreeMotion.crown_path(t, hub, dest))
		if trail.size() > 18:
			trail.pop_back()
		queue_redraw()
	func landed() -> float:  # s since it clicked in, negative before
		return t - (TreeMotion.LAND_AT - TreeMotion.CROWN_AT)
	func _draw() -> void:
		var after := landed()
		if after >= 0.0:  # the click-in puff: sparks fly out of the ribbon's crown and fade
			var k := clampf(after / TreeMotion.PUFF_TIME, 0.0, 1.0)
			for j in 10:
				var p := dest + Vector2.from_angle(TAU * j / 10.0) * (10.0 + 30.0 * ease(k, 0.4))
				draw_colored_polygon(TreeNodeView._star4(p, 6.0 * (1.0 - k) + 1.0, 0.35), Color(Palette.BUTTER if j % 2 else Palette.CLOUD, 1.0 - k))
			return
		var n := trail.size()
		for j in range(1, n):  # the comet's tail: little stars, smaller and fainter
			var f := 1.0 - float(j) / n
			draw_colored_polygon(TreeNodeView._star4(trail[j], 2.0 + 6.0 * f, 0.35), Color(Palette.BUTTER if j % 2 else Palette.CLOUD, 0.75 * f))
		if t < 0.6:  # the sparkle it appears from, turning
			draw_set_transform(hub, t * 4.0)
			draw_colored_polygon(TreeNodeView._star4(Vector2.ZERO, 34.0 * sin(PI * t / 0.6) + 1.0, 0.22), Palette.CLOUD)
			draw_set_transform(Vector2.ZERO)
		var p := trail[0] if n > 0 else hub
		var s := TreeMotion.crown_scale(t)
		draw_circle(p, 10.0 * s + 4.0, Color(Palette.BUTTER, 0.15), true, -1.0, true)
		if s > 0.05:
			draw_colored_polygon(ScrollReveal.crown_points(p, s), col)

func _ready() -> void:
	layer = 5
	sky.screen = self
	sky.mouse_filter = Control.MOUSE_FILTER_PASS
	sky.clip_contents = true
	scroll = ScrollReveal.new(sky)
	scroll.tab_pressed.connect(func(i: int) -> void: show_chapter(sim.tree.chapters()[i]))
	scroll.close_pressed.connect(close)
	scroll.closed.connect(func() -> void:
		map.process_mode = Node.PROCESS_MODE_DISABLED
		closed.emit())
	scroll.opened.connect(func() -> void:
		_shown = true
		_hero = {})
	map.next_constellation = 6.0
	map.content.add_child(_layer)
	map.content.add_child(_hub)
	map.clicked.connect(_on_sky_click)
	map.handled.connect(func() -> void: _home = {})  # a drag or wheel mid-follow: the player's view wins, no ease back
	sky.add_child(map)
	_title.add_theme_font_override("font", Palette.FONT_BOLD)
	_title.add_theme_font_size_override("font_size", 22)
	_title.add_theme_color_override("font_color", Palette.STAR)
	_title.position = Vector2(150, 12)  # right of the ribbons
	sky.add_child(_title)
	_finish_text.add_theme_font_override("font", Palette.FONT_BOLD)
	_finish_text.add_theme_font_size_override("font_size", 28)
	_finish_text.add_theme_color_override("font_color", Palette.BUTTER)
	_finish_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_finish_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finish_text.modulate.a = 0.0
	sky.add_child(_fireworks)
	sky.add_child(_finish_text)
	var box := BuildBar.box(Palette.CREAM, 22)
	box.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", box)
	card.visible = false
	add_child(scroll)
	_float.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_float.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_float.add_child(card)
	_back = Hud.modal(card, _close_card)  # the pin card only: in the tree, a click on another node switches to it
	card.visibility_changed.connect(func() -> void: _back.visible = card.visible and pin_mode)
	add_child(_float)
	map.process_mode = Node.PROCESS_MODE_DISABLED

func is_open() -> bool:
	return scroll.visible

func toggle() -> void:
	if is_open():
		close()
	else:
		open()

## Open on chapter `ch` (default: where a queued claim waits, else the newest chapter).
func open(ch := "", keep_card := false) -> void:
	map.process_mode = Node.PROCESS_MODE_INHERIT
	sim.tree.note("book", 1)  # "Open the park tree" (ch. 1)
	if not keep_card:
		_close_card()
	if ch == "":
		ch = default_chapter(sim.tree)
		if not queue.is_empty() and ParkTree.node(queue[0]["id"])["chapter"] in sim.tree.opened:
			ch = ParkTree.node(queue[0]["id"])["chapter"]
	_build(ch)
	map.center_on(Vector2.ZERO, false)
	_home = {}
	_shown = false
	scroll.open()

## Open the tree on node `id`'s card (a locked build bar item, a stalled site's link). A chapter not open yet shows
## read-only and greyed (peek): its card says what to claim first to open it.
func open_on(id: String) -> void:
	open(ParkTree.node(id)["chapter"])
	open_card(id)

## The shown chapter isn't open yet: nothing in it can be claimed or bought.
func peek() -> bool:
	return not chapter in sim.tree.opened

func close() -> void:
	_close_card()
	_shown = false
	scroll.close()

## A pin was clicked: its card, over the park, centred (or the tree's own card when the tree is up).
func open_pin(id: String) -> void:
	if card_id == id:  # already open: no second pop
		return
	if is_open():
		open_card(id)
		return
	card_id = id
	pin_mode = true
	_confirm_drop = false
	var r := card_rect(true)
	r.position.x = (scroll.size.x - r.size.x) / 2.0
	_place_card(r)
	_show_card(0.5)

## Open in tree (the pin card): the scroll opens on the node's chapter, and the card rides the inner edge of the
## roller on its side until it reaches its place in the half-half view, then stops while the roller goes on.
func open_in_tree() -> void:
	var id := card_id
	pin_mode = false
	_back.hide()
	open(ParkTree.node(id)["chapter"], true)
	var right: bool = _pos[id].x > 0.0
	_hero = {"from": card.position.x, "to": card_rect(right).position.x}
	_card_side = 1.0 if right else 0.0
	_pan_home = map.pan
	map.center_on(_pos[id] - Vector2((1.0 if right else -1.0) * sky.size.x / 4.0 / map.zoom, 0.0), false)
	_fill_card()
	_glow()

## Esc: the card first, then the scroll.
func back() -> void:
	if card_id != "":
		_close_card()
	else:
		close()

func show_chapter(ch: String) -> void:
	if ch == chapter or not _switch.is_empty() or not _moment.is_empty() or not ch in sim.tree.chapters():
		return
	_close_card()
	# both halves' lengths fixed now: after _build(to) `chapter` is the new one
	_switch = {"t": 0.0, "to": ch, "half": TreeMotion.onion_time(TreeLayout.onion(chapter_nodes(chapter), true).size()),
		"rings": TreeLayout.onion(chapter_nodes(ch), true).size()}
	_tabs()

func _process(delta: float) -> void:
	if card.visible:
		_fit_card()
	if not _hero.is_empty():
		card.position.x = hero_x(_hero["from"], _hero["to"], card.size.x, scroll.inner_edges())
	if not is_open():
		if pin_mode:
			_refresh_in -= delta
			if _refresh_in <= 0.0:  # the pin card's needs move on too
				_refresh_in = 1.0
				_fill_card()
		return
	map.position = -sky.global_position  # the map is laid out in screen px; keep its origin on the screen's
	if not _anim.is_empty():
		_step_claim(delta)
	elif not _moment.is_empty():
		_step_moment(delta)
	elif not _switch.is_empty():
		_step_switch(delta)
	elif _shown and card_id == "" and _queued() >= 0:  # claims made outside the tree play now, one by one
		var q: Dictionary = queue.pop_at(_queued())
		var next := _queued()
		_play(q["id"], q["before"], queue[next]["before"] if next >= 0 else sim.tree)
	else:
		_refresh_in -= delta
		if _refresh_in <= 0.0:  # quests move on while the tree is open
			_refresh_in = 1.0
			refresh()

## Index in `queue` of the first claim waiting in the shown chapter, or -1.
func _queued() -> int:
	for i in queue.size():
		if ParkTree.node(queue[i]["id"])["chapter"] == chapter:
			return i
	return -1

# --- building a chapter ---

func _build(ch: String) -> void:
	chapter = ch
	for n in _layer.get_children():
		n.free()
	_dots.clear()
	_lines.clear()
	_knots.clear()
	var nodes := chapter_nodes(ch)
	_pos = TreeLayout.place(nodes, RING_GAP)
	_depth = TreeLayout.rings(nodes)
	var r := Rect2()
	for id: String in nodes:
		r = r.expand(_pos[id])
		var d := ParkTree.node(id)
		var ps: Array = d["parents"].filter(func(p: String) -> bool: return nodes.has(p))
		if d["all"] and ps.size() > 1:
			var k := Knot.new()
			k.position = knot_at(_pos[id], ps.map(func(p: String) -> Vector2: return _pos[p]))
			_knots[id] = k
			for p: String in ps:
				_line(p, "knot:" + id, _pos[p], k.position)
			_line("knot:" + id, id, k.position, _pos[id])
		elif ps.is_empty():
			_line("", id, Vector2.ZERO, _pos[id])
		else:
			for p: String in ps:
				_line(p, id, _pos[p], _pos[id])
	for k: Knot in _knots.values():
		_layer.add_child(k)
	for id: String in nodes:
		var dot := Dot.new()
		dot.d = ParkTree.node(id)
		dot.position = _pos[id]
		_dots[id] = dot
		_layer.add_child(dot)
	map.bounds = r.grow(RING_GAP)
	map.keep_clear.assign(_pos.values())
	_title.text = chapter_title(ch) + (" · chapter locked (preview)" if peek() else "")
	_layer.modulate.a = 0.5 if peek() else 1.0
	refresh()
	_tabs()

func _line(from: String, to: String, a: Vector2, b: Vector2) -> void:
	var l := Line.new()
	l.a = a.move_toward(b, 0.0 if from.begins_with("knot:") else (HUB_R if from == "" else TreeNodeView.R))
	l.b = b.move_toward(a, 0.0 if to.begins_with("knot:") else TreeNodeView.R + 2.0)
	_lines[[from, to]] = l
	_layer.add_child(l)

func _tabs() -> void:
	var tree: ParkTree = sim.tree if _queued() < 0 else queue[_queued()]["before"]  # a claim still to play: not crowned yet
	var chs := tree.chapters()
	var crowned := chs.map(tree.finished)
	var cur := chs.find(_switch.get("to", chapter))
	if not _moment.is_empty():  # the crown and the next ribbon wait for their beat
		crowned[chs.find(_moment["ch"])] = _moment["crowned"]
		if _moment["crowned"] and _moment["next"] != "":
			cur = -1  # handing over: the finished ribbon rests grey
		var n := chs.find(_moment["next"])
		if not _moment["next_in"] and n >= 0:  # the newest chapter, so the last tab: indices before it hold
			chs.remove_at(n)
			crowned.remove_at(n)
	scroll.set_tabs(chs.map(chapter_title), crowned, cur)
	var r := 0.0 if card_id != "" else 1.0  # the card covers the ribbons: they roll in under it, and out again
	if r != scroll.ribbons:
		Motion.glide(scroll, "ribbons", r)

## Every dot, line and knot from the tree's current state (or as it was before a queued claim that still has to play).
func refresh() -> void:
	var t := sim.tree
	t.cash = sim.money
	if _queued() >= 0:
		t = queue[_queued()]["before"]
	_hub.points = t.points
	for id: String in _dots:  # a peek draws its nodes locked and its lines as unlit fuses
		_dots[id].show_as("locked" if peek() else t.state_of(id), t.needs_done(id), true, t.points_need(id))
	for key: Array in _lines:
		_lines[key].show_as("fuse" if peek() else line_mode(t, key[0], key[1]))
	for id: String in _knots:
		var k: Knot = _knots[id]
		var lit := knot_lit(t, id)
		if lit != k.lit:
			k.lit = lit
			k.queue_redraw()
	if card.visible:
		_fill_card()

# --- claim and chapter switch motion ---

## Claim `id`. In the tree its motion plays now; from a pin card it waits in `queue` for the tree's next open.
func claim(id: String) -> void:
	var before := ParkTree.of(sim.tree.state())
	before.cash = sim.money
	if not sim.tree.claim(id, sim):
		return
	var pan0: Vector2 = _pan_home if _pan_home != null and not pin_mode else map.pan  # where closing the card pans back to
	_close_card()
	if is_open():
		_play(id, before, sim.tree, pan0)
	else:
		queue.append({"id": id, "before": before})
	changed.emit()

## The claim motion for `id`, from the tree as it was `before` to `after`.
func _play(id: String, before: ParkTree, after: ParkTree, pan0: Variant = null) -> void:
	var states := {}
	for n: String in _dots:
		states[n] = before.state_of(n)
	_anim = {"id": id, "t": 0.0, "before": states, "after": after, "locks": {}}
	var r := Rect2(_pos[id], Vector2.ZERO)  # what the claim touches: the node and every node it opens or shows
	for n: String in _dots:
		if states[n] != after.state_of(n):
			r = r.expand(_pos[n])
	var home: Dictionary = _home if not _home.is_empty() else {"pan": map.pan if pan0 == null else pan0, "zoom": map.zoom}
	var to := follow_view(home["pan"], home["zoom"], r.grow(FOLLOW_PAD), Rect2(sky.global_position, sky.size), map._view())
	if to != home:
		_home = home
		_glide_view(to, TreeMotion.FOLLOW_TIME)
	var ch := finishes(before, after, id)
	if ch != "":
		var next: Array = after.opened.filter(func(c: String) -> bool: return not c in before.opened)
		_moment = {"ch": ch, "next": next[0] if not next.is_empty() else "", "by": id, "t": 0.0, "crowned": false,
			"next_in": false, "bursts": 0}
		_tabs()
	var dot: Dot = _dots[id]
	dot.show_as("claimed", after.needs_done(id))
	Motion.bounce(dot, TreeMotion.CLAIM_POP)
	var gets := 0
	for g: Dictionary in ParkTree.node(id)["gets"]:
		gets += g["n"] if g["type"] == "points" else 0
	_hub.points = after.points - gets  # what the claim spent goes now; what it gives lands with the star
	var flight := StarPath.build(randi() if star_seed < 0 else star_seed, dot.global_position, _hub.global_position,
		sky.get_global_rect())
	add_child(ClaimStar.new(flight["segs"], _hub, func() -> void:
		_hub.points = after.points
		Motion.bounce(_hub)))

func _step_claim(delta: float) -> void:
	var a := _anim
	a["t"] += delta
	var t: float = a["t"]
	var id: String = a["id"]
	var tree: ParkTree = a["after"]
	for key: Array in _lines:
		var to: String = key[1]
		var child := to.trim_prefix("knot:")
		var was: String = a["before"].get(child, "hidden")
		var now := tree.state_of(child)
		var mode := line_mode(tree, key[0], to)
		if key[0] == id or (key[0] == "knot:" + child and knot_lit(tree, child) and was == "locked"):
			_lines[key].show_as("burn", TreeMotion.fuse(t)) if t < TreeMotion.LOCK_AT else _lines[key].show_as(mode)
		elif was == "hidden" and now != "hidden" and child != id:
			_lines[key].show_as("reveal" if TreeMotion.reveal(t) < 1.0 else mode, TreeMotion.reveal(t))
	for n: String in _dots:
		var was: String = a["before"][n]
		var now := tree.state_of(n)
		if n == id or was == now:
			continue
		var dot: Dot = _dots[n]
		if was == "locked":
			if t < TreeMotion.LOCK_AT:
				continue
			if not a["locks"].has(n):
				var lk := Lock.new()
				lk.position = _pos[n] + Vector2(0, TreeNodeView.rim(dot.d["kind"], PI / 2))
				_layer.add_child(lk)
				a["locks"][n] = lk
				dot.show_as("locked", tree.needs_done(n), false, tree.points_need(n))
			var lk: Lock = a["locks"][n]
			lk.pose = TreeMotion.lock_pose(t)
			lk.queue_redraw()
			if TreeMotion.opened(t) and dot.state == "locked":
				dot.show_as(now, tree.needs_done(n), true, tree.points_need(n))
				Motion.bounce(dot)
		elif t >= TreeMotion.REVEAL_AT + TreeMotion.REVEAL_TIME and dot.state != now:
			dot.show_as(now, tree.needs_done(n), true, tree.points_need(n))
			Motion.bounce(dot)
	if t >= TreeMotion.CLAIM_END:
		for lk: Lock in a["locks"].values():
			lk.queue_free()
		_anim = {}
		refresh()
		_tabs()
		if not _home.is_empty():
			_glide_view(_home, TreeMotion.FOLLOW_BACK).tween_callback(func() -> void: _home = {})

## Ease the map to view {pan, zoom} (follow_view) in `time` s, pivoting on the sky's centre (the map point there and
## the zoom glide; pan follows); replaces any glide or center_on still running.
func _glide_view(v: Dictionary, time: float) -> Tween:
	if map._tween:
		map._tween.kill()
	var d := sky.get_global_rect().get_center() - map._view() / 2.0
	var z0 := map.zoom
	var z1: float = v["zoom"]
	var m0 := map.pan + d / z0
	var m1: Vector2 = v["pan"] + d / z1
	map._tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	map._tween.tween_method(func(k: float) -> void:
		var z := lerpf(z0, z1, k)
		map.zoom = z
		map.pan = m0.lerp(m1, k) - d / z, 0.0, 1.0, time)
	return map._tween

## Chapter finished, after the last claim's motion (TreeMotion's chapter-finished timing): the map glides out, the glow
## wave, fireworks and the line, the crown's flight and click-in, the ribbon drains, the next ribbon, then the map glides
## back and the tree switches to it.
func _step_moment(delta: float) -> void:
	var m := _moment
	var idx := sim.tree.chapters().find(m["ch"])
	if not m.has("home"):  # the first step
		m["home"] = [map.pan, map.zoom]
		var r := Rect2()
		for p: Vector2 in _pos.values():
			r = r.expand(p)
		r = r.grow(TreeNodeView.R + 30.0)
		var band := sky.size.y * 0.1 + 48.0  # the line's foot: the chapter fits under it, centred where it can
		var z := clampf(TreeMotion.fit_zoom(r, Vector2(sky.size.x * 0.9, sky.size.y - band - 16.0)), StarMap.ZOOM_MIN, 1.0)
		var top := minf(maxf((sky.size.y - r.size.y * z) / 2.0, band), sky.size.y - r.size.y * z - 16.0)
		m["zoom"] = z
		m["pan"] = Vector2(r.get_center().x, r.position.y - (top - sky.size.y / 2.0) / z)
		_glide_map(m["pan"], z)
		_finish_text.text = "Chapter finished: " + chapter_title(m["ch"])
		_finish_text.size = Vector2(sky.size.x, 40.0)
		_finish_text.position = Vector2(0.0, sky.size.y * 0.1)
		var tw := _finish_text.create_tween()
		tw.tween_property(_finish_text, "modulate:a", 1.0, TreeMotion.TEXT_IN).from(0.0).set_delay(TreeMotion.TEXT_AT)
		tw.tween_property(_finish_text, "modulate:a", 0.0, TreeMotion.TEXT_OUT).set_delay(TreeMotion.TEXT_HOLD)
	m["t"] += delta
	var t: float = m["t"]
	if not is_instance_valid(m.get("glow")):  # first step, or a reopen rebuilt the layer
		var g := Glow.new()
		g.spots = _pos.values()
		g.reach = maxf(1.0, _pos.values().map(func(p: Vector2) -> float: return p.length()).max())
		_layer.add_child(g)
		_layer.move_child(g, 0)  # under the lines and nodes
		m["glow"] = g
	m["glow"].t = t
	var bursts: Array = TreeMotion.BURSTS
	while m["bursts"] < bursts.size() and t >= bursts[m["bursts"]] - TreeMotion.ROCKET_TIME:
		var i: int = m["bursts"]
		m["bursts"] = i + 1
		var ids := _pos.keys()
		var at: Vector2 = _pos[m["by"]] if i == 0 else _pos[ids[(i * 5) % ids.size()]]
		var spot: Vector2 = (at - m["pan"]) * m["zoom"] + map._view() / 2.0 - sky.global_position  # where it is once glided out
		spot += Vector2(0.0, -60.0) if i == 0 else Vector2((40.0 if i % 2 else -40.0), -70.0)
		var pair: Array = ScrollReveal.RIB_COLORS[idx % ScrollReveal.RIB_COLORS.size()]
		_fireworks.add(spot, [[pair[1], Palette.CLOUD], [pair[0], pair[1]], [Palette.BUTTER, Palette.CLOUD]][i % 3])
	if t >= TreeMotion.CROWN_AT and not m.has("crown"):
		var c := Crown.new()
		c.col = ScrollReveal.RIB_COLORS[idx % ScrollReveal.RIB_COLORS.size()][1]
		add_child(c)
		m["crown"] = c
	if is_instance_valid(m.get("crown")):
		var c: Crown = m["crown"]
		c.hub = map.map_to_screen(Vector2.ZERO)
		c.dest = scroll.get_global_transform() * scroll.crown_spot(idx)
		c.step(t - TreeMotion.CROWN_AT)
		if c.landed() > TreeMotion.PUFF_TIME:
			c.queue_free()
	if t >= TreeMotion.LAND_AT and not m["crowned"]:  # it clicks in
		m["crowned"] = true
		_tabs()
		scroll.crown_at = idx
		_pop(scroll, "crown_k")
		if m["next"] != "":  # it hands over: the colour goes, roller end first
			scroll.drain_at = idx
			scroll.drain_k = 0.0
			scroll.create_tween().tween_property(scroll, "drain_k", 1.0, TreeMotion.DRAIN_TIME) \
				.set_delay(TreeMotion.DRAIN_AT - TreeMotion.LAND_AT).set_trans(Tween.TRANS_SINE)
	if t >= TreeMotion.NEXT_AT and m["next"] != "" and not m["next_in"]:
		m["next_in"] = true
		_tabs()
		scroll.new_at = sim.tree.chapters().find(m["next"])
		_pop(scroll, "new_k")
	if t >= TreeMotion.FINISH_END:
		m["glow"].queue_free()
		if is_instance_valid(m.get("crown")):
			m["crown"].queue_free()
		scroll.drain_at = -1
		_moment = {}
		_glide_map(m["home"][0], m["home"][1])
		if m["next"] != "":
			show_chapter(m["next"])
		else:
			_tabs()

func _glide_map(pan: Vector2, zoom: float) -> void:
	var tw := map.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(map, "zoom", zoom, TreeMotion.PAN_TIME)
	tw.tween_property(map, "pan", pan, TreeMotion.PAN_TIME)

## `prop` from 0 to 1 with Motion's pop overshoot.
static func _pop(o: Object, prop: String) -> void:
	o.set(prop, 0.0)
	o.create_tween().tween_property(o, prop, 1.0, Motion.POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _step_switch(delta: float) -> void:
	_switch["t"] += delta
	var half: float = _switch["half"]
	var t: float = _switch["t"]
	if t >= half and chapter != _switch["to"]:
		_build(_switch["to"])
	var coming: bool = chapter == _switch["to"]
	var rings: int = _switch["rings"] if coming else _depth.values().max()
	var k := t - half if coming else t
	for n in _layer.get_children():
		var id := _owner_of(n)
		if id == "":
			continue
		if not coming:
			n.modulate.a = TreeMotion.onion_alpha(rings - _depth[id], k, false)
			continue
		# coming in: each line draws from its parent to the child, then the child fades in
		var p := TreeMotion.line_in(_depth[id] - 1, k)
		if n is Line:
			var key: Array = _lines.find_key(n)
			if String(key[1]).begins_with("knot:"):  # parent → knot: the first half of the ring's time
				p = minf(p * 2.0, 1.0)
			elif String(key[0]).begins_with("knot:"):  # knot → child: the second half
				p = maxf(p * 2.0 - 1.0, 0.0)
			n.grow = p
		elif n is Knot:
			n.modulate.a = 1.0 if p >= 0.5 else 0.0  # the lines into it have arrived
		else:
			n.modulate.a = TreeMotion.node_in(_depth[id] - 1, k)
	if coming and k >= TreeMotion.appear_time(rings):
		_switch = {}
		_tabs()

## The node a line, knot or dot belongs to (a line goes with the node it leads into).
func _owner_of(n: Node) -> String:
	if n is Dot:
		return _dots.find_key(n)
	if n is Knot:
		return _knots.find_key(n)
	if n is Line:
		var key: Variant = _lines.find_key(n)
		return "" if key == null else String(key[1]).trim_prefix("knot:")
	return ""

# --- the card ---

func _on_sky_click(at: Vector2) -> void:
	if not _anim.is_empty() or not _switch.is_empty() or not _moment.is_empty():
		return
	var best := ""
	for id: String in _pos:
		if at.distance_to(_pos[id]) < PICK_R and (best == "" or at.distance_to(_pos[id]) < at.distance_to(_pos[best])):
			best = id
	if best == "":
		_close_card()
	else:
		open_card(best)

func open_card(id: String) -> void:
	if card_id == "" or pin_mode:  # a fresh open: remember where the map was, to pan back on close
		_pan_home = map.pan
	card_id = id
	_confirm_drop = false
	pin_mode = false
	var right := map.map_to_screen(_pos[id]).x > sky.global_position.x + sky.size.x / 2.0
	_place_card(card_rect(right))
	map.center_on(_pos[id] - Vector2((1.0 if right else -1.0) * sky.size.x / 4.0 / map.zoom, 0.0))
	_show_card(1.0 if right else 0.0)
	_tabs()
	_glow()

## The card's place in the open tree, in screen px: the half of the sky away from its node (`right`: node right),
## at most CARD_W wide and centred in it. The height is the half's; the card itself is as tall as its content.
func card_rect(right: bool) -> Rect2:
	var sheet := scroll._sheet()
	var home := (scroll.size - sheet) / 2.0 + Vector2(0.0, ScrollReveal.MARGIN)  # the sky's corner, open
	var area := Vector2(sheet.x, sheet.y - 2.0 * ScrollReveal.MARGIN)  # the sky's size (sky.size is 0 until a first open)
	var r: Rect2 = InsetPanel.place(right, Rect2(Vector2.ZERO, area).grow(-16.0))["rect"]
	var w := minf(CARD_W, r.size.x)
	return Rect2(home + r.position + Vector2((r.size.x - w) / 2.0, 0.0), Vector2(w, r.size.y))

func _place_card(r: Rect2) -> void:
	card.position = r.position
	card.custom_minimum_size = Vector2(r.size.x, 0.0)
	card.size = Vector2(r.size.x, 0.0)
	_mid_y = r.get_center().y

## Shrink the card to its content, centred on _mid_y; it grows from its side nearest the node (_card_side).
func _fit_card() -> void:
	var h := card.get_combined_minimum_size().y
	card.size.y = h
	card.position.y = _mid_y - h / 2.0
	card.pivot_offset = Vector2(card.size.x * _card_side, h / 2.0)

## Fill the card and fade it in, growing from `side` (see _card_side).
func _show_card(side: float) -> void:
	_card_side = side
	if _card_tw:
		_card_tw.kill()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.visible = true
	_card_key = []  # a card still going out holds dead buttons: build afresh
	_fill_card()
	_fit_card()
	card.modulate.a = 0.0
	card.scale = Vector2.ONE * CARD_FROM
	_card_tw = card.create_tween().set_parallel().set_trans(CARD_IN_TRANS).set_ease(Tween.EASE_OUT)
	_card_tw.tween_property(card, "scale", Vector2.ONE, CARD_IN)
	_card_tw.tween_property(card, "modulate:a", 1.0, CARD_IN).set_trans(Tween.TRANS_LINEAR)

## Closed at once (card_id is ""), while the card fades and shrinks out; the map pans back to where it was.
func _close_card() -> void:
	_hero = {}
	var was_pin := pin_mode
	pin_mode = false
	if card_id == "":
		return
	card_id = ""
	_card_key = []
	_back.hide()
	_tabs()
	if not was_pin and _pan_home != null:
		map.center_on(_pan_home)
	_pan_home = null
	card.propagate_call("set_mouse_filter", [Control.MOUSE_FILTER_IGNORE])  # no clicks on a card going out
	if _card_tw:
		_card_tw.kill()
	_card_tw = card.create_tween().set_parallel().set_trans(CARD_OUT_TRANS).set_ease(Tween.EASE_IN)
	_card_tw.tween_property(card, "scale", Vector2.ONE * CARD_FROM, CARD_OUT)
	_card_tw.tween_property(card, "modulate:a", 0.0, CARD_OUT).set_trans(Tween.TRANS_LINEAR)
	_card_tw.chain().tween_callback(card.hide)
	_glow()

## The open card's node glows red; it fades in with the card (CARD_IN) and out with it (CARD_OUT), the others out.
func _glow() -> void:
	for id: String in _dots:
		var dot: Dot = _dots[id]
		var to := 1.0 if id == card_id and not pin_mode else 0.0
		if dot.sel != to:
			if dot.tw:
				dot.tw.kill()
			dot.tw = dot.create_tween()
			dot.tw.tween_property(dot, "sel", to, CARD_IN if to > 0.0 else CARD_OUT)

func _fill_card() -> void:
	if card_id == "":  # closed before a deferred refill
		return
	var info := card_info(sim.tree, card_id, sim.money)
	var key := [card_id, info, _confirm_drop, pin_mode, sim.open, sim.tree.pins.duplicate()]
	if key == _card_key:  # unchanged: a rebuild every second swapped the button out under a held click (dead clicks)
		return
	_card_key = key
	for n in card.get_children():  # queue_free: the pressed button may still be emitting
		card.remove_child(n)
		n.queue_free()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	card.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(104, 104)
	var d := ParkTree.node(card_id)
	var st: String = info["state"]
	var n := sim.tree.needs_done(card_id)
	icon.draw.connect(func() -> void:  # the big icon: the node itself on a patch of night sky
		icon.draw_colored_polygon(Squircle.points(Vector2(52, 52), Vector2(52, 52), 4.0, 48), Palette.DEEP_NIGHT)
		icon.draw_set_transform(Vector2(52, 52), 0.0, Vector2(1.3, 1.3))
		TreeNodeView.draw_node(icon, Vector2.ZERO, d["kind"], ("locked" if peek() else "open") if st == "hidden" else st, d["icon"], d["badge"], n.x, n.y, 0.0, true,
			sim.tree.points_need(card_id)))
	head.add_child(icon)
	var names := VBoxContainer.new()
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(_text(info["name"], 26, true))
	names.add_child(_text(info["kind"], 15, false, 0.65))
	head.add_child(names)
	col.add_child(head)
	col.add_child(_text("Gets", 16, true))
	for g: String in info["gets"]:
		col.add_child(_text("·  " + g, 16))
	if not info["needs"].is_empty():
		col.add_child(_text("To do", 16, true))
		for need: Array in info["needs"]:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)
			row.add_child(_tick(need[1], need[3] == "point"))
			if need[2] == "":
				row.add_child(_text(need[0], 16))
			else:  # the progress so far, faint under the need
				var lines := VBoxContainer.new()
				lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				lines.add_theme_constant_override("separation", 0)
				lines.add_child(_text(need[0], 16))
				lines.add_child(_text(need[2], 14, false, 0.6))
				row.add_child(lines)
			col.add_child(row)
	var spacer := Control.new()  # a breath before what you can do; the card is as tall as its content
	spacer.custom_minimum_size.y = 6.0
	col.add_child(spacer)
	if not info["picks"].is_empty():
		col.add_child(_text("Pick a theme: it opens as a new chapter", 15, true))
		var themes := HFlowContainer.new()
		themes.add_theme_constant_override("h_separation", 8)
		themes.add_theme_constant_override("v_separation", 8)
		for t: String in info["picks"]:
			themes.add_child(_button(chapter_title(t), func() -> void:
				if sim.tree.pick_theme(t):
					changed.emit()
					show_chapter(t), Palette.BUTTER))
		col.add_child(themes)
	if not info["waits"].is_empty():  # last before the buttons: what it waits for: those nodes as on the map; a click goes to one
		col.add_child(_text("Claim one of these first" if info["one_of"] else "Claim first", 16, true))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		for p: String in info["waits"]:
			row.add_child(_node_button(p))
		col.add_child(row)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	if info["drop"] and _confirm_drop:
		col.add_child(_text("Drop %s? Its buildings stay but freeze, and its points come back." % chapter_title(d["chapter"]), 15))
		col.add_child(buttons)
		buttons.add_child(_button("Keep", func() -> void:
			_confirm_drop = false
			_fill_card()))
		buttons.add_child(_button("Drop", func() -> void:
			sim.tree.drop_theme(d["chapter"])
			changed.emit()
			_close_card()
			show_chapter(default_chapter(sim.tree)), Palette.CORAL))
		return
	if card_id == "start_open" and not sim.open:  # the goal card's old Open button
		var go := _button("Open the gate", func() -> void:
			sim.open_park()
			_fill_card.call_deferred(), Palette.MOSS)
		go.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		col.add_child(go)
	col.add_child(buttons)
	if st != "claimed" and st != "hidden":
		var b := _button("Claim", claim.bind(card_id), Palette.BUTTER)
		b.disabled = st != "claimable"
		if st == "locked":
			b.text = "Locked"
		buttons.add_child(b)
		var pinned := card_id in sim.tree.pins
		if pinned or sim.tree.pins.size() < ParkTree.MAX_PINS:
			var pin := _button("Unpin" if pinned else "Pin", func() -> void:
				if pinned:
					sim.tree.unpin(card_id)
				else:
					sim.tree.pin(card_id)
				_bump_pin = true
				changed.emit()
				_fill_card.call_deferred())
			if _bump_pin:  # it just flipped: bounce once laid out
				_bump_pin = false
				pin.resized.connect(func() -> void:
					pin.pivot_offset = pin.size / 2.0
					Motion.bounce(pin), CONNECT_ONE_SHOT)
			buttons.add_child(pin)
	if info["drop"]:
		buttons.add_child(_button("Drop theme", func() -> void:
			_confirm_drop = true
			_fill_card()))
	buttons.add_child(_button("Close", _close_card))
	if pin_mode:  # last, at the right edge: it goes away on click and nothing before it moves
		var gap := Control.new()
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(gap)
		buttons.add_child(_button("Open in tree", open_in_tree))

## A node drawn as on the map (kind, state, rim dots), small, on a patch of night; a click focuses it.
func _node_button(id: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(52, 52)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	c.tooltip_text = ParkTree.node(id)["name"]
	var d := ParkTree.node(id)
	var n := sim.tree.needs_done(id)
	var st := sim.tree.state_of(id).replace("hidden", "locked")  # a step further back still reads as a node
	var pts := sim.tree.points_need(id)
	c.draw.connect(func() -> void:
		c.draw_colored_polygon(Squircle.points(Vector2(26, 26), Vector2(26, 26), 4.0, 40), Palette.DEEP_NIGHT)
		c.draw_set_transform(Vector2(26, 26), 0.0, Vector2(0.66, 0.66))
		TreeNodeView.draw_node(c, Vector2.ZERO, d["kind"], st, d["icon"], d["badge"], n.x, n.y, 0.0, true, pts))
	c.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			focus.call_deferred(id))
	return c

## Go to node `id` on the map and open its card (from a card's icon row; over the park, the tree opens first).
func focus(id: String) -> void:
	if not is_open() or chapter != ParkTree.node(id)["chapter"]:
		open(ParkTree.node(id)["chapter"])
	open_card(id)

func _text(s: String, size: int, bold := false, alpha := 1.0) -> Label:
	var l := Label.new()
	l.text = s
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_font_override("font", Palette.FONT_BOLD if bold else Palette.FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(Palette.INK, alpha))
	return l

func _tick(done: bool, star := false) -> Control:  # star: the ✦ need, a park point instead of a ring
	var c := Control.new()
	c.custom_minimum_size = Vector2(18, 22)
	c.draw.connect(func() -> void:
		if star:
			TreeNodeView.draw_point_dot(c, Vector2(9, 11), 1.0 if done else 0.0, 9.0, Palette.INK)
		elif done:
			c.draw_circle(Vector2(9, 11), 8.0, Palette.MOSS, true, -1.0, true)
			c.draw_polyline(PackedVector2Array([Vector2(5, 11), Vector2(8, 14), Vector2(13, 8)]), Palette.CLOUD, 2.0, true)
		else:
			c.draw_circle(Vector2(9, 11), 7.0, Color(Palette.INK, 0.35), false, 1.5, true))
	return c

func _button(text: String, on_press: Callable, c := Palette.CREAM) -> Button:
	var b := Hud._button(text, on_press)
	b.add_theme_stylebox_override("normal", BuildBar.box(Palette.shade(c, 0.04) if c == Palette.CREAM else c))
	b.add_theme_font_size_override("font_size", 16)
	return b

# --- pure ---

## The view (map pan + zoom) that shows map rect `r` inside `sky` (screen px) when the map's centre is the middle of
## `view` (StarMap): unchanged if `r` already shows; else zoomed out around the sky's centre just far enough to show
## it; only if that would go below StarMap.ZOOM_MIN, held at the floor and panned the least that brings `r` in
## (centred on `r` if even then it can't all fit).
static func follow_view(pan: Vector2, zoom: float, r: Rect2, sky: Rect2, view: Vector2) -> Dictionary:
	var d := sky.get_center() - view / 2.0  # the sky centre's offset from the view centre, screen px
	var m := pan + d / zoom  # the map point at the sky centre; p shows at (p - m) * z + sky centre
	var half := sky.size / 2.0
	var z := zoom
	for i in 2:
		if r.end[i] > m[i]:
			z = minf(z, half[i] / (r.end[i] - m[i]))
		if r.position[i] < m[i]:
			z = minf(z, half[i] / (m[i] - r.position[i]))
	z = maxf(z, StarMap.ZOOM_MIN)
	var lo := r.end - half / z
	var hi := r.position + half / z
	var c := Vector2(clampf(m.x, lo.x, hi.x) if lo.x <= hi.x else (lo.x + hi.x) / 2.0,
		clampf(m.y, lo.y, hi.y) if lo.y <= hi.y else (lo.y + hi.y) / 2.0)
	return {"pan": c - d / z, "zoom": z}

## The hero card's x while the rollers part (`edges`: ScrollReveal.inner_edges()): it waits at `from` until the roller
## on its side reaches it, rides that roller's inner edge, and stops at `to` (going left: its left side on the left
## roller; going right: its right side on the right roller).
static func hero_x(from: float, to: float, w: float, edges: Vector2) -> float:
	if to <= from:
		return clampf(edges.x, to, from)
	return clampf(edges.y - w, from, to)

## The chapter claim `id` just finished, or "": finished after it, not before. A load replays no claim, so a chapter
## finished before a save never fires again.
static func finishes(before: ParkTree, after: ParkTree, id: String) -> String:
	var ch: String = ParkTree.node(id)["chapter"]
	return ch if after.finished(ch) and not before.finished(ch) else ""

## The chapter shown when the tree opens: the most recently opened one.
static func default_chapter(t: ParkTree) -> String:
	return t.chapters()[-1]

static func chapter_title(ch: String) -> String:
	return ParkTree.TITLES.get(ch, Goals.DIRECTIONS.get(ch, [ch.capitalize()])[0])

## id -> {parents} for one chapter's nodes (TreeLayout's input).
static func chapter_nodes(ch: String) -> Dictionary:
	var out := {}
	for id: String in ParkTree.nodes():
		if ParkTree.node(id)["chapter"] == ch:
			out[id] = ParkTree.node(id)
	return out

## Nodes the player can claim right now, over every open chapter (the ✦ chip's count).
static func claimable(t: ParkTree) -> int:
	return ParkTree.nodes().keys().filter(func(id: String) -> bool: return t.state_of(id) == "claimable").size()

## A theme chapter's root node: the one with Drop on its card.
static func theme_root(ch: String) -> String:
	return ParkTree.DATA[ch].keys()[0] if ParkTree.theme(ch) else ""

## Where an "all of" node's lines meet: just before it, on the side of its parents.
static func knot_at(at: Vector2, parents: Array) -> Vector2:
	var dir := Vector2.ZERO
	for p: Vector2 in parents:
		dir += (p - at).normalized()
	return at + dir.normalized() * (TreeNodeView.R + KNOT_AT)

## How the line from `from` ("" = the hub, "knot:<id>") into `to` (an id or "knot:<id>") shows: "" when its node is
## hidden, lit once what it comes from is done, else an unlit fuse.
static func line_mode(t: ParkTree, from: String, to: String) -> String:
	if t.state_of(to.trim_prefix("knot:")) == "hidden":
		return ""
	if from == "":
		return "lit"
	if from.begins_with("knot:"):
		return "lit" if knot_lit(t, from.trim_prefix("knot:")) else "fuse"
	return "lit" if from in t.claimed else "fuse"

static func knot_lit(t: ParkTree, id: String) -> bool:
	var d := ParkTree.node(id)
	return d["parents"].all(func(p: String) -> bool: return p in t.claimed or ParkTree.node(p)["chapter"] != d["chapter"])

## Card lines for a capability, a building, an animal, ... one per get.
static func get_text(g: Dictionary) -> String:
	match g["type"]:
		"points": return "%d park point%s" % [g["n"], "" if g["n"] == 1 else "s"]
		"money": return "$%d" % g["n"]
		"xp": return "%d XP" % g["n"]
		"build": return "Build: " + ", ".join(g["ids"].map(func(b: String) -> String: return Buildings.get_def(b)["name"]))
		"animal": return "Animals: " + ", ".join(g["ids"].map(func(a: String) -> String: return Animals.ALL[a]["name"]))
		"chapter": return "A new chapter: " + chapter_title(g["id"])
		"theme_pick": return "Pick a theme (a new chapter)"
		"cap":
			var n: int = g["n"]
			match g["key"]:
				"building_level": return "Buildings up to Lv %d" % n
				"sheds": return "%d builder sheds" % n
				"specialties": return "Builder specialties" if n == 1 else "A second specialty per builder"
				"plots": return "Buy up to %d land plot%s" % [n, "" if n == 1 else "s"]
				"variants": return "Bigger stands: the %s size" % ["2×1", "2×2"][n - 1]
				"visit": return "The Visit button: visit other parks"
	return ""

## The nodes a locked node waits for (the card's icon row): an "all of" node's parents not yet claimed; a "one of"
## node's every parent (claiming any one opens it). In a chapter not open yet: the nodes that open it. Else empty.
static func waits_for(t: ParkTree, id: String) -> Array:
	var d := ParkTree.node(id)
	if not d["chapter"] in t.opened:
		return openers(d["chapter"])
	if t.state_of(id) != "locked":
		return []
	return d["parents"].filter(func(p: String) -> bool: return not d["all"] and d["parents"].size() > 1 or not p in t.claimed)

## The nodes whose claim opens chapter `ch` (a theme: every node that lets you pick one).
static func openers(ch: String) -> Array:
	return ParkTree.nodes().keys().filter(func(id: String) -> bool:
		return ParkTree.node(id)["gets"].any(func(g: Dictionary) -> bool:
			return g["type"] == "theme_pick" if ParkTree.theme(ch) else g["type"] == "chapter" and g["id"] == ch))

## The ✦ need with its progress, (have, cost) from ParkTree.points_need: "1 of 2 park points".
static func points_text(p: Vector2i) -> String:
	return "%d of %d park point%s" % [p.x, p.y, "" if p.y == 1 else "s"]

## The best day so far under a day mission (mood, strolls, guests in a day): "Best day: 58", "" before the first day.
static func best_day(t: ParkTree, kind: String) -> String:
	if not kind in ["mood_day", "strolls", "guests_day"] or not t.facts.has(kind):
		return ""
	return "Best day: %d" % roundi(t.facts[kind])

## What the card shows for node `id`: {name, kind, state, gets: [String], waits: [id] (waits_for), one_of: bool,
## needs: [[text, done, note, icon]], picks: [theme], drop: bool}. A hidden node shows what it gives, not how to get there.
static func card_info(t: ParkTree, id: String, money: int) -> Dictionary:
	var d := ParkTree.node(id)
	var st := t.state_of(id)
	var needs: Array = []
	if st != "hidden":
		for i in d["quests"].size():
			var met: bool = t._quest(id, i) or st == "claimed"
			needs.append([d["quests"][i]["text"], met, "" if met else best_day(t, d["quests"][i]["kind"]), ""])
		if d["points"] > 0:
			var p := t.points_need(id) if st != "claimed" else Vector2i(d["points"], d["points"])
			needs.append([points_text(p), p.x >= p.y, "", "point"])
		if d["money"] > 0:
			needs.append(["$%d" % d["money"], money >= d["money"] or st == "claimed", "", ""])
		for a: String in d["after"]:
			needs.append(["%s in %s" % [ParkTree.node(a)["name"], chapter_title(ParkTree.node(a)["chapter"])], a in t.claimed, "", ""])
	var picks: Array = []
	if st == "claimed" and d["gets"].any(func(g: Dictionary) -> bool: return g["type"] == "theme_pick") and t.picks() > 0:
		picks = Goals.DIRECTIONS.keys().filter(func(th: String) -> bool: return not th in t.opened)
	return {"name": d["name"], "kind": "A mission: play to light it" if d["kind"] == "do" else "Buy it with park points",
		"state": st, "gets": d["gets"].map(get_text), "waits": waits_for(t, id), "one_of": openers(d["chapter"]).size() > 1 if not d["chapter"] in t.opened else not d["all"] and d["parents"].size() > 1,
		"needs": needs, "picks": picks,
		"drop": id == theme_root(d["chapter"]) and d["chapter"] in t.opened}
