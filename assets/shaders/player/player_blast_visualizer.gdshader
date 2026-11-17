shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.0, 0.75, 0.72, 1.0);
uniform float pulse_frequency : hint_range(0.0, 20.0) = 0.0;
uniform float outer_radius :hint_range(0., 1.) = 1.0;
uniform float inner_radius :hint_range(0., 1.) = 0.8;

float circle(vec2 uv){   
	float d = length(uv);
	if (d < outer_radius && d > inner_radius){
		float radius_delta = outer_radius - inner_radius;
		float distance_from_inner = d - inner_radius;
		float progress_in_radiuses = distance_from_inner / radius_delta;
		return progress_in_radiuses;
	}else{
		return 0.0;
	}
}

void fragment() {
	vec2 uv = (UV * 2.0) - 1.0;
	float pulse_progress = 0.48;
	if (pulse_frequency > 0.0){
		pulse_progress = cos(TIME * pulse_frequency) / pulse_frequency;
	}
	float alpha_by_pulse_progress = abs(pulse_progress - 0.5);
	float circle = circle(uv);
	vec4 final_color = circle * base_color;
	
	ALPHA = final_color.w * alpha_by_pulse_progress;
	ALBEDO = final_color.xyz;
}
