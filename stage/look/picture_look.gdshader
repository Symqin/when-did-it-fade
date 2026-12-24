shader_type canvas_item;
render_mode unshaded;
// Changes the colours of everything that was drawn before it, room and people together.

#include "color_grade.gdshaderinc"

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	COLOR = vec4(graded(textureLod(picture, SCREEN_UV, 0.0).rgb), 1.0);
}
