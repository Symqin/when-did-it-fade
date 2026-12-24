// How colourful the picture is: normal, washed out, or grey while time is frozen.
uniform float saturation : hint_range(0.0, 1.0) = 1.0;
uniform float contrast : hint_range(0.0, 2.0) = 1.0;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;

vec3 graded(vec3 color) {
	float grey = dot(color, vec3(0.213, 0.715, 0.072));
	vec3 result = mix(vec3(grey), color, saturation);
	return ((result - 0.5) * contrast + 0.5) * brightness;
}
