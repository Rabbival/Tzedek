shader_type spatial;
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled;

group_uniforms noise_textures;
uniform sampler2D displacement_noise_texture;
uniform sampler2D panning_noise_texture;

group_uniforms colours;
uniform vec4 base_colour : source_color = vec4(0.0, 0.75, 0.72, 1.0);
uniform vec4 secondary_colour : source_color = vec4(0.15, 1.0, 0.9, 1.0);

group_uniforms adjustments;
uniform float displacement_amount : hint_range(0.0, 1.0, 0.05) = 0.15;
uniform float displacement_speed : hint_range(0.0, 1.0, 0.1) = 0.1;
uniform float alpha : hint_range(0.0, 1.0) = 0.3;
uniform float outline_strength : hint_range(0.1, 10.0) = 3.0;

void vertex() {
	float noise_value = texture(
		displacement_noise_texture,
		UV + TIME * displacement_speed
	).r;

	VERTEX += NORMAL * noise_value * displacement_amount;
}

void fragment() {
	float edge = pow(
		1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))),
		3.0
	);

	ALBEDO = vec3(0.0, 0.85, 0.8);
	EMISSION = vec3(0.0);
	ALPHA = edge * 0.3;
}