shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "fx_pixel.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_seed = 1.0;
uniform vec3 u_color : source_color = vec3(0.467, 1.000, 1.000);

void fragment() {
	vec2 grid = max(floor(u_quad_px / 2.0 + vec2(0.5)), vec2(16.0, 8.0));
	vec2 uv = quantize_uv(UV, grid);
	vec2 cell = floor(uv * grid);
	float bayer = px_bayer4(cell);

	float t = clamp(uv.x, 0.0, 1.0);
	float envelope = sin(t * 3.14159265);
	float end_fade = smoothstep(0.0, 0.06, t) * smoothstep(1.0, 0.94, t);

	// Subtle organic electric weave along the full span
	float sway = 0.0;
	if (u_reduce < 0.5) {
		float n_jag = px_vnoise(vec2(t * 14.0 - u_time * 1.4, u_seed * 3.7)) - 0.5;
		float wave = sin(t * 18.0 - u_time * 3.8 + u_seed) * 0.14;
		sway = (n_jag * 0.34 + wave) * envelope;
	}
	float cy = 0.5 + sway;
	float dy_px = abs(uv.y - cy) * u_quad_px.y;

	// Traveling energy pulses flowing from seal anchor (x=0) toward pillar crystal (x=1)
	float packet_count = max(2.0, floor(u_quad_px.x / 180.0));
	float flow1 = fract(t * packet_count - u_time * 0.55 + u_seed * 0.17);
	float pulse1 = smoothstep(0.0, 0.16, flow1) * smoothstep(0.55, 0.18, flow1);
	float flow2 = fract(t * (packet_count * 1.6) - u_time * 0.85 + 0.45);
	float pulse2 = smoothstep(0.0, 0.12, flow2) * smoothstep(0.45, 0.14, flow2);
	float energy = u_reduce > 0.5 ? 0.45 : clamp(0.32 + pulse1 * 0.65 + pulse2 * 0.40, 0.0, 1.0);

	float halo_w = mix(2.4, 4.2, energy);
	float core_w = mix(0.85, 1.45, energy);

	vec4 outc = vec4(0.0);
	if (dy_px <= halo_w && end_fade > 0.02) {
		float halo_mask = (1.0 - smoothstep(core_w, halo_w, dy_px)) * end_fade * (0.55 + 0.45 * energy);
		if (dy_px <= core_w) {
			vec3 c_core = mix(u_color, vec3(0.95, 1.0, 0.98), 0.78);
			outc = vec4(lut_sample(c_core, u_lut_tex), (0.82 + 0.18 * energy) * end_fade);
		} else if (fx_cut(halo_mask, bayer, 0.44)) {
			vec3 c_halo = mix(vec3(0.302, 0.608, 0.902), u_color, energy);
			outc = vec4(lut_sample(c_halo, u_lut_tex), clamp(halo_mask * 0.85, 0.0, 0.80));
		}
	}
	COLOR = outc;
}
