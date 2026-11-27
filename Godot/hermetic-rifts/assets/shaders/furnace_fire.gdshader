shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_seed = 1.0;
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;
// 0 = chimney_fire rising embers (furnace / brazier), 1 = crisp pixel-art coil_arc
uniform float u_vfx_kind : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	const vec2 GRID = vec2(26.0, 38.0);
	vec2 uv = quantize_uv(UV, GRID);
	vec2 cell = floor(uv * GRID);
	float t = (u_reduce > 0.5) ? (1.0 + u_seed * 0.2) : u_time;

	vec3 c_deep = vec3(0.682, 0.137, 0.204); // #ae2334
	vec3 c_mid  = vec3(0.918, 0.310, 0.212); // #ea4f36
	vec3 c_hot  = vec3(0.969, 0.588, 0.090); // #f79617
	vec3 c_core = vec3(0.976, 0.761, 0.169); // #f9c22b

	if (u_vfx_kind >= 0.5) {
		c_deep = vec3(0.804, 0.408, 0.239);
		c_mid  = vec3(0.969, 0.588, 0.090);
		c_hot  = vec3(0.976, 0.761, 0.169);
		c_core = vec3(0.984, 1.000, 0.525);
	}

	float best_alpha = 0.0;
	float best_heat = 0.0;

	if (u_vfx_kind < 0.5) {
		// Rising pixel-art embers emerging cleanly from inside the chimney fire bowl
		int spark_count = u_reduce > 0.5 ? 3 : 10;
		for (int i = 0; i < 10; i++) {
			if (i >= spark_count) {
				break;
			}
			float fi = float(i);
			float s0 = u_seed * 13.7 + fi * 7.31;
			float speed = mix(0.14, 0.28, px_hash21(vec2(s0, 1.7)));
			float phase_raw = t * speed + px_hash21(vec2(s0, 3.1));
			float phase = fract(phase_raw);
			float cycle = floor(phase_raw);

			float spawn_x = 0.5 + (px_hash21(vec2(cycle + s0, fi + 5.3)) - 0.5) * 0.56;
			float sway = sin(t * (1.2 + px_hash21(vec2(s0, 9.2)) * 0.9) + s0) * 0.07 * phase;
			float sx = clamp(spawn_x + sway, 0.14, 0.86);

			float max_h = mix(0.55, 0.95, px_hash21(vec2(cycle + 2.1, s0)));
			float sy = 1.0 - mix(0.08, max_h, phase);

			vec2 scell = floor(vec2(sx, sy) * GRID);
			if (abs(cell.x - scell.x) < 0.5 && abs(cell.y - scell.y) < 0.5) {
				float fade = smoothstep(0.0, 0.12, phase) * (1.0 - smoothstep(0.50, 0.98, phase));
				float flicker = 0.78 + 0.22 * sin(t * 5.0 + s0);
				float a = fade * flicker * (u_reduce > 0.5 ? 0.55 : 0.95);
				float heat = clamp((1.0 - phase * 0.85) * flicker, 0.0, 1.0);
				if (a > best_alpha) {
					best_alpha = a;
					best_heat = heat;
				}
			}
		}
	} else {
		// 1: Crisp 8-fps pixel-art galvanic spark arcs around Copper Coil orb
		float tick = floor(t * 8.0 + u_seed * 7.0);
		vec2 p = (uv - vec2(0.5, 0.55)) * 2.0;
		float r = length(p);
		float ang = atan(p.y, p.x + 0.00001);
		for (int a = 0; a < 3; a++) {
			float fa = float(a);
			float target_ang = px_hash21(vec2(tick, fa * 5.3 + u_seed)) * TAU - PI;
			float da = abs(atan(sin(ang - target_ang), cos(ang - target_ang)));
			float zig = (px_hash21(vec2(floor(r * 6.0), tick + fa * 13.0)) - 0.5) * 0.45;
			if (abs(da + zig) < 0.14 && r > 0.30 && r < 0.92) {
				best_alpha = 0.95;
				best_heat = (r < 0.58) ? 0.95 : 0.62;
			}
		}
	}

	vec4 outc = vec4(0.0);
	if (best_alpha > 0.04) {
		vec3 col = mix(c_deep, c_mid, smoothstep(0.10, 0.38, best_heat));
		col = mix(col, c_hot, smoothstep(0.38, 0.68, best_heat));
		col = mix(col, c_core, smoothstep(0.68, 0.92, best_heat));
		col = lut_sample(col, u_lut_tex);
		outc = vec4(col, best_alpha);
	}
	COLOR = outc;
}
