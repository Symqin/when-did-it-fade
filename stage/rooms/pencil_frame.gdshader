shader_type canvas_item;
// Turns a plain box into a loop drawn around something with a coloured pencil. The box gives
// the colour; the line lies "margin" inside it, so the box needs that much room to spare.

uniform float width : hint_range(0.5, 8.0) = 2.2;
uniform float margin : hint_range(0.0, 20.0) = 6.0;
uniform float corner : hint_range(0.0, 20.0) = 7.0;
// How far the hand strays from a straight line, in units of the room.
uniform float wobble : hint_range(0.0, 4.0) = 1.1;
// Paper left white around the line, so that it can be seen on every background.
uniform float paper : hint_range(0.0, 1.0) = 0.4;

varying vec2 place;

float random(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 part = fract(point);
	part *= part * (3.0 - 2.0 * part);
	return mix(
			mix(random(cell), random(cell + vec2(1.0, 0.0)), part.x),
			mix(random(cell + vec2(0.0, 1.0)), random(cell + vec2(1.0)), part.x), part.y);
}

// Distance to the outline of a box with round corners around the middle.
float outline(vec2 point, vec2 half_size, float radius) {
	vec2 beyond = abs(point) - half_size + radius;
	return abs(length(max(beyond, 0.0)) + min(max(beyond.x, beyond.y), 0.0) - radius);
}

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec2 size = vec2(dFdx(place.x) / dFdx(UV.x), dFdy(place.y) / dFdy(UV.y));
	vec2 point = (UV - 0.5) * size;
	vec2 half_size = size * 0.5 - margin;
	float radius = min(corner, min(half_size.x, half_size.y));
	vec2 stray = vec2(noise(point * 0.055 + 3.0), noise(point * 0.055 + 41.0)) - 0.5;
	vec2 second_stray = vec2(noise(point * 0.045 + 77.0), noise(point * 0.045 + 19.0)) - 0.5;
	float first = outline(point + stray * wobble * 2.0, half_size, radius);
	float second = outline(point + second_stray * wobble * 3.6, half_size, radius);
	float pressure = 0.85 + 0.3 * noise(point * 0.12);
	float reach = width * 0.5 * pressure;
	float soft = max(fwidth(place.x), 0.05) * 0.8 + 0.12;
	float line = 1.0 - smoothstep(reach - soft, reach + soft, first);
	line = max(line, 0.75 * (1.0 - smoothstep(reach * 0.55 - soft, reach * 0.55 + soft, second)));
	float grain = noise(vec2(point.x * 1.1 + point.y * 0.5, point.y * 1.5 - point.x * 0.5) * 1.6);
	float halo = paper * (1.0 - smoothstep(reach, reach + 2.2, min(first, second)));
	vec3 pencil = mix(COLOR.rgb, vec3(1.0, 0.96, 0.9), 0.3 * smoothstep(0.45, 1.0, grain));
	COLOR = vec4(mix(vec3(1.0, 0.98, 0.94), pencil, line), max(line, halo) * COLOR.a);
}
