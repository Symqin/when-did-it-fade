shader_type canvas_item;
// Changes the colours of a single drawing, for example in a photo.

#include "color_grade.gdshaderinc"

void fragment() {
	COLOR.rgb = graded(COLOR.rgb);
}
