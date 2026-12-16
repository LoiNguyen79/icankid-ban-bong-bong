shader_type canvas_item;
// Vệt sáng quét ngang banner. sweep chạy từ 0 đến 1.
uniform float sweep = -1.0;

void fragment() {
	float at = mix(-0.3, 1.3, sweep);
	float band = 1.0 - smoothstep(0.0, 0.11, abs(UV.x + UV.y * 0.25 - at - 0.1));
	COLOR.rgb += vec3(1.0, 0.95, 0.75) * band * 0.6;
}
