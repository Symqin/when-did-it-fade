shader_type canvas_item;
// A figure that is only a shadow, or on its way from a shadow to the drawing with all its colours.
// Shadows that lie over each other stay one shape, because none lets another shine through.

uniform vec4 shadow_color : source_color = vec4(0.443, 0.361, 0.408, 1.0);
uniform float developed : hint_range(0.0, 1.0) = 0.0;
// The alpha that the drawing has in its darkest parts.
uniform float solid_from : hint_range(0.1, 1.0) = 1.0;

void fragment() {
	COLOR.rgb = mix(shadow_color.rgb, COLOR.rgb, developed);
	COLOR.a = min(COLOR.a / solid_from, 1.0);
}
