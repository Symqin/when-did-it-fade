shader_type canvas_item;
render_mode unshaded;
// Lays the empty room, copied before the people were drawn, over them again. So they
// turn pale as a whole, and arms and legs do not show through each other.

uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D empty_room : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	COLOR = vec4(textureLod(empty_room, SCREEN_UV, 0.0).rgb, strength);
}
