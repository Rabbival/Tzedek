shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.0, 0.75, 0.72, 1.0);
uniform float pulse_frequency : hint_range(1.0, 9.0) = 5.0;

void fragment() {
	float pulse_progress = cos(TIME * pulse_frequency) / pulse_frequency;
	float alpha_by_pulse_progress = abs(pulse_progress - 0.5);
	
	ALPHA = base_color.w * alpha_by_pulse_progress;
	ALBEDO = base_color.xyz;
}
