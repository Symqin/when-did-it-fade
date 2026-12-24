shader_type canvas_item;
// Lets the daylight grow from a small spot over the whole room.

// In the units of the drawing.
uniform vec2 center;
uniform float radius = 1.0;
// The light is full up to this part of the radius and fades from there on.
uniform float full_until : hint_range(0.0, 1.0) = 0.62;
uniform float growth : hint_range(0.0, 1.0) = 1.0;

varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float reached = distance(place, center) / (radius * max(growth, 0.001));
	COLOR.a *= clamp((1.0 - reached) / (1.0 - full_until), 0.0, 1.0);
}
