shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 color_a : source_color = vec4(0.12, 1.0, 0.58, 0.55);
uniform vec4 color_b : source_color = vec4(0.45, 0.25, 1.0, 0.45);
uniform float speed = 0.28;

void fragment() {
	float t = TIME * speed;
	float wave = sin(UV.x * 18.0 + t * 2.2) * 0.5 + 0.5;
	float wave2 = sin(UV.x * 31.0 - t * 1.4 + UV.y * 4.0) * 0.5 + 0.5;
	float curtains = pow(wave * 0.65 + wave2 * 0.35, 1.6);
	float vfade = smoothstep(0.0, 0.25, UV.y) * smoothstep(1.0, 0.2, UV.y);
	float hfade = smoothstep(0.0, 0.15, UV.x) * smoothstep(1.0, 0.85, UV.x);
	vec3 col = mix(color_a.rgb, color_b.rgb, clamp(UV.y * 1.2 + wave2 * 0.25, 0.0, 1.0));
	ALBEDO = col * 1.5;
	ALPHA = curtains * vfade * hfade * 0.62;
}
