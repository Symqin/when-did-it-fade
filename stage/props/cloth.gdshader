shader_type canvas_item;
// Lets a hanging cloth move in the air. The picture needs an empty margin to move into.

// In seconds; the script lets it stand still together with time.
uniform float clock = 0.0;
// How far the hem goes to the side, as a part of the width.
uniform float sway : hint_range(0.0, 0.2) = 0.05;
// How much longer the cloth gets where the air lifts it. Never shorter than it is drawn.
uniform float billow : hint_range(0.0, 0.3) = 0.0;
// How many waves of air fit into the width.
uniform float waves = 1.5;

void fragment() {
	float down = UV.y * UV.y;
	float gust = 0.65 + 0.35 * sin(clock * 0.37);
	float side = sin(clock * 1.3 - UV.y * 2.6) + 0.4 * sin(clock * 2.3 - UV.y * 4.5);
	float lift = 0.5 + 0.5 * sin(clock * 1.7 - UV.x * waves * TAU);
	vec2 from = vec2(UV.x - side * sway * down * gust, UV.y / (1.0 + lift * billow * gust));
	COLOR = texture(TEXTURE, from);
}
