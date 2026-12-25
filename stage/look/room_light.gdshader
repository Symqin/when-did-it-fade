shader_type canvas_item;
// Puts the people into the light of the room: bright parts take the colour of its light, dark
// parts the colour of its shade. It lies on the people as a whole; every part of them uses it.

uniform vec3 light : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(1.0);
uniform float exposure : hint_range(0.5, 1.5) = 1.06;

void fragment() {
	float brightness = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	COLOR.rgb *= mix(shade, light, smoothstep(0.05, 0.8, brightness)) * exposure;
}
