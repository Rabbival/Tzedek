shader_type spatial;

uniform float energy_factor : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    float energy_amount = smoothstep(energy_factor - 0.005, energy_factor + 0.005, UV.y);
    ALBEDO *= mix(1.0, 0.4, energy_amount);
}
