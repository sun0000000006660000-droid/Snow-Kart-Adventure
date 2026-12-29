shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 beam_color : source_color = vec4(0.18, 0.78, 1.0, 0.72);
uniform float pulse_speed = 1.6;

void fragment() {
	float edge = sin(UV.x * 3.14159265);
	float core = pow(max(edge, 0.0), 2.4);
	float rise = fract(UV.y * 3.0 - TIME * 0.35);
	float pulse = 0.82 + 0.18 * sin(TIME * pulse_speed + UV.y * 12.0);
	float fade = smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.15, UV.y);
	ALBEDO = beam_color.rgb * (1.4 + 0.6 * smoothstep(0.4, 0.5, rise));
	ALPHA = core * fade * pulse * beam_color.a;
}
