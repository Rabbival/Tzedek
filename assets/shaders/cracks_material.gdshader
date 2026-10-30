shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform vec4 crack_color : source_color = vec4(0.015, 0.02, 0.025, 1.0);
uniform vec4 flash_color : source_color = vec4(0.0, 0.9, 0.85, 1.0);

uniform float crack_intensity : hint_range(0.0, 1.0) = 1.0;
uniform float scale : hint_range(1.0, 30.0) = 8.0;
uniform float distortion : hint_range(0.0, 1.0) = 0.35;

uniform float flash_speed : hint_range(0.1, 10.0) = 2.0;
uniform float flash_duration : hint_range(0.01, 1.0) = 0.3;

varying vec3 local_position;

float hash(vec3 p) {
    p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
    p *= 17.0;
    return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

vec3 random_offset(vec3 cell) {
    return vec3(
        hash(cell),
        hash(cell + 31.7),
        hash(cell + 67.3)
    );
}

float voronoi_edge(vec3 position) {
    vec3 cell = floor(position);
    vec3 fraction = fract(position);

    float first_distance = 10.0;
    float second_distance = 10.0;

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            for (int z = -1; z <= 1; z++) {
                vec3 neighbour = vec3(float(x), float(y), float(z));
                vec3 offset = random_offset(cell + neighbour);
                vec3 point = neighbour + offset - fraction;

                float distance_to_point = length(point);

                if (distance_to_point < first_distance) {
                    second_distance = first_distance;
                    first_distance = distance_to_point;
                } else if (distance_to_point < second_distance) {
                    second_distance = distance_to_point;
                }
            }
        }
    }

    return second_distance - first_distance;
}

void vertex() {
    local_position = VERTEX;
}

void fragment() {
    vec3 position = local_position * scale;

    float edge = voronoi_edge(position);

	float crack_width = crack_intensity * 0.1;
    float cracks = 1.0 - smoothstep(
        crack_width,
        crack_width + 0.015,
        edge
    );

    float flash = pow(
        max(0.0, sin(TIME * flash_speed)),
        1.0 / flash_duration
    );

    vec3 final_color = mix(
        crack_color.rgb,
        flash_color.rgb,
        flash
    );

    ALBEDO = final_color;
    EMISSION = flash_color.rgb * flash * 2.0;
    ALPHA = cracks * crack_intensity;
}
