shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.35;
uniform float radius : hint_range(0.0, 1.5) = 0.55;
uniform float smoothness : hint_range(0.01, 1.0) = 0.45;

void fragment() {
	vec2 d = UV - 0.5;
	float v = smoothstep(radius, radius + smoothness, length(d) * 1.4);
	COLOR = vec4(0.0, 0.0, 0.0, v * intensity);
}
