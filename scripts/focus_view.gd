class_name FocusView
extends ColorRect
# Colour focus: everything under it fades towards a pale grey cream by `amount`, except inside up to MAX soft round
# spots (screen px centre + radius) that stay in full colour. Add it to a CanvasLayer over what it should fade.

const MAX := 4  # also in SHADER
const GREY := 0.7   # how far the faded park loses its colour
const PALE := 0.3   # and how far it washes towards CREAM

const SHADER := "shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float amount = 0.0;
uniform vec3 spots[4];
uniform vec4 cream : source_color;
uniform float grey;
uniform float pale;
varying vec2 local;
void vertex() { local = VERTEX; }
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float keep = 0.0;
	for (int i = 0; i < 4; i++) {
		if (spots[i].z > 0.0) {
			keep = max(keep, 1.0 - smoothstep(0.75, 1.25, length(local - spots[i].xy) / spots[i].z));
		}
	}
	vec3 g = vec3(dot(c, vec3(0.299, 0.587, 0.114)));
	vec3 faded = mix(mix(c, g, grey), cream.rgb, pale);
	COLOR = vec4(mix(c, faded, amount * (1.0 - keep)), 1.0);
}"

var amount := 0.0
var spots: Array = []  # Vector3: x, y, radius in this node's px

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	material = ShaderMaterial.new()
	material.shader = sh
	material.set_shader_parameter("cream", Palette.CREAM)
	material.set_shader_parameter("grey", GREY)
	material.set_shader_parameter("pale", PALE)

func _process(_d: float) -> void:
	visible = amount > 0.0
	if not visible:
		return
	size = get_viewport().get_visible_rect().size
	var s := spots.duplicate()
	s.resize(MAX)  # unused spots are radius 0
	material.set_shader_parameter("amount", amount)
	material.set_shader_parameter("spots", PackedVector3Array(s))
