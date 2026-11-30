extends SceneTree
# The park tree's night sky: placeholder nodes in StarMap.content, the view drifting and breathing in zoom on its own,
# and a background constellation every few seconds (shortened from 20–40 s for the demo).
# ./gd shot shots/TREE9.png 3 res://tests/show_star_map.gd   (mid-drift, a constellation lit)
# ./gd demo res://tests/show_star_map.gd                     (drag, wheel, pinch, Home / double click yourself)

var map := StarMap.new()
var _t := 0.0
var _auto := true

func _initialize() -> void:
	map.bounds = Rect2(-700, -500, 1400, 1000)
	map.next_constellation = 1.0
	var dots := Node2D.new()
	var spots: Array[Vector2] = [Vector2.ZERO]
	for ring in [1, 2]:
		for i in 5:
			spots.append(Vector2.from_angle(TAU * i / 5.0 + ring * 0.4) * ring * 210.0)
	map.keep_clear = spots
	dots.draw.connect(func() -> void:
		for p in spots:
			var c := Palette.BUTTER if p == Vector2.ZERO else Palette.SKY
			dots.draw_circle(p, 30.0 if p == Vector2.ZERO else 20.0, c))
	map.content.add_child(dots)
	root.add_child.call_deferred(map)

func _process(delta: float) -> bool:
	_t += delta
	_auto = _auto and not Input.is_anything_pressed()  # hands on: the drift stops
	if _auto:
		map.pan = Vector2(sin(_t * 0.25) * 160.0, sin(_t * 0.18) * 90.0)
		map.zoom = 0.85 + 0.3 * sin(_t * 0.5)
	if map.next_constellation > 8.0:
		map.next_constellation = 5.0  # demo pace
	return false
