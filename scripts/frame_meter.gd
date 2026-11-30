extends CanvasLayer
# Autoload. Idle (frees itself) unless the command line asks for it after `--`:
#   --fps     corner readout: fps and the worst frame over the last 2 s (./gd demo turns it on; shots don't)
#   --budget  headless: run 120 frames after a short warm-up, print "FRAME mean X worst Y" and quit
#             (./gd check runs every show script this way)
# A frame's ms = wall time from one frame to the next. Headless that is all CPU (process, draw-command building,
# the dummy renderer) since nothing waits for vsync. Not Performance.TIME_PROCESS: it only updates once a second.

const WARM := 20
const FRAMES := 120
const WINDOW := 2.0  # seconds the readout's worst frame looks back

var budget := false
var _label: Label
var _n := 0
var _sum := 0.0
var _worst := 0.0
var _recent: Array = []  # [time, ms] over the last WINDOW seconds
var _last := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	budget = "--budget" in args
	if not budget and not "--fps" in args:
		set_process(false)  # queue_free is deferred: without this, _process can still run once with no _label
		queue_free()
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	if budget:
		OS.low_processor_usage_mode_sleep_usec = 0  # headless otherwise sleeps each frame up to 6.9 ms
	if not budget:
		layer = 128
		_label = Label.new()
		_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)  # top centre: the HUD leaves it free
		_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_label.position.y = 4
		_label.add_theme_font_override("font", Palette.FONT_BOLD)
		_label.add_theme_font_size_override("font_size", 15)
		_label.add_theme_color_override("font_color", Palette.shade(Palette.CREAM, 0.55))
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_label)

func _process(_delta: float) -> void:
	var t := Time.get_ticks_usec()
	var ms := (t - _last) / 1000.0
	_last = t
	if budget:
		_n += 1
		if _n <= WARM:
			return
		_sum += ms
		_worst = maxf(_worst, ms)
		if _n == WARM + FRAMES:
			print("FRAME mean %.2f worst %.2f" % [_sum / FRAMES, _worst])
			get_tree().quit()
		return
	var now := t / 1000000.0
	_recent.append([now, ms])
	while _recent[0][0] < now - WINDOW:
		_recent.pop_front()
	var worst := 0.0
	for r: Array in _recent:
		worst = maxf(worst, r[1])
	_label.text = "%d fps · worst %.1f ms" % [Engine.get_frames_per_second(), worst]
