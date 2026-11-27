shader_type spatial;

const vec4 INVISIBLE = vec4(0.0);
const float TRANSITION_BAND_WIDTH = 0.2;
const float COLOR_INTENSIFIER = 2.0;

uniform vec4 lit_color : source_color = vec4(1.0);
uniform float energy_factor : hint_range(0.0, 1.0) = 0.0;
uniform float max_alpha : hint_range(0.0, 1.0) = 0.0;


void fragment() {
    float energy_amount = smoothstep(
		energy_factor - TRANSITION_BAND_WIDTH, 
		energy_factor + TRANSITION_BAND_WIDTH,
		1.0 - UV.y
	);
    vec4 final_color = mix(
		lit_color * COLOR_INTENSIFIER, 
		INVISIBLE, 
		energy_amount
	);
	ALBEDO = final_color.rgb;
    ALPHA = final_color.a * max_alpha;
}
