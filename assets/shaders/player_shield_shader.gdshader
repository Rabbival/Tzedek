shader_type spatial;
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled;

group_uniforms colours;
uniform vec4 base_colour : source_color = vec4(0.0, 0.75, 0.72, 1.0);
uniform vec4 secondary_colour : source_color = vec4(0.15, 1.0, 0.9, 1.0);

group_uniforms adjustments;
uniform float alpha : hint_range(0.0, 1.0) = 0.3;
uniform float outline_strength : hint_range(0.1, 10.0) = 3.0;

group_uniforms energy_line;
uniform float line_speed : hint_range(0.0, 2.0) = 0.25;
uniform float line_width : hint_range(0.001, 0.1) = 0.015;
uniform float noise_strength : hint_range(0.0, 0.1) = 0.025;
uniform float line_visibility : hint_range(0.0, 1.0) = 1.0;

float hash(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	fraction = fraction * fraction * (3.0 - 2.0 * fraction);

	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), fraction.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), fraction.x),
		fraction.y
	);
}

void fragment() {
	float edge = pow(
		1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))),
		outline_strength
	);

	vec3 shield_colour = mix(base_colour.rgb, secondary_colour.rgb, edge);
	float shield_alpha = alpha * mix(base_colour.a, secondary_colour.a, edge) * edge;

	float noise_value = noise(vec2(UV.x * 18.0, UV.y * 12.0 + TIME * 0.4));
	float distorted_y = UV.y + (noise_value - 0.5) * noise_strength;

	float line_position = fract(TIME * line_speed);
	float distance_to_line = abs(distorted_y - line_position);
	distance_to_line = min(distance_to_line, 1.0 - distance_to_line);

	float energy_line = 1.0 - smoothstep(
		line_width * 0.5,
		line_width,
		distance_to_line
	);
	float visible_line = energy_line * line_visibility;

	ALBEDO = mix(shield_colour, vec3(1.0), visible_line);
	EMISSION = vec3(1.0) * visible_line * shield_alpha;
	ALPHA = alpha * max(shield_alpha, visible_line * 0.95);
}