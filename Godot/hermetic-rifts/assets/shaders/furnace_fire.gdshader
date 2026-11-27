shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_seed = 1.0;
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	const vec2 GRID = vec2(26.0, 38.0);
	vec2 uv = quantize_uv(UV, GRID);
	vec2 cell = floor(uv * GRID);

	// Resurrect 64 fire ramp
	vec3 c_deep = vec3(0.620, 0.157, 0.208); // #9e2835
	vec3 c_mid  = vec3(0.918, 0.310, 0.212); // #ea4f36
	vec3 c_hot  = vec3(0.969, 0.588, 0.090); // #f79617
	vec3 c_core = vec3(0.976, 0.761, 0.169); // #f9c22b

	float t = u_time;
	vec4 outc = vec4(0.0);

	int spark_count = u_reduce > 0.5 ? 3 : 11;
	float best_alpha = 0.0;
	float best_heat = 0.0;

	for (int i = 0; i < 11; i++) {
		if (i >= spark_count) {
			break;
		}
		float fi = float(i);
		float s0 = u_seed * 13.7 + fi * 7.31;
		float speed = mix(0.11, 0.23, px_hash21(vec2(s0, 1.7)));
		float phase_raw = t * speed + px_hash21(vec2(s0, 3.1));
		float phase = fract(phase_raw);
		float cycle = floor(phase_raw);

		// Spawn inside the chimney fire bowl, well above the front stone rim.
		float spawn_x = 0.5 + (px_hash21(vec2(cycle + s0, fi + 5.3)) - 0.5) * 0.68;
		float sway = sin(t * (1.1 + px_hash21(vec2(s0, 9.2)) * 0.9) + s0) * 0.06 * phase;
		float sx = clamp(spawn_x + sway, 0.08, 0.92);

		// h = 0 at bottom of VFX rect (fire bowl), 1 at top above chimney.
		float max_h = mix(0.58, 0.94, px_hash21(vec2(cycle + 2.1, s0)));
		float sh = mix(0.06, max_h, phase);
		float sy = 1.0 - sh;

		vec2 scell = floor(vec2(sx, sy) * GRID);
		if (abs(cell.x - scell.x) < 0.5 && abs(cell.y - scell.y) < 0.5) {
			float fade = smoothstep(0.0, 0.10, phase) * (1.0 - smoothstep(0.45, 0.98, phase));
			float flicker = 0.78 + 0.22 * sin(t * 4.5 + s0);
			float a = fade * flicker * (u_reduce > 0.5 ? 0.55 : 0.92);
			float heat = clamp((1.0 - phase * 0.85) * flicker, 0.0, 1.0);
			if (a > best_alpha) {
				best_alpha = a;
				best_heat = heat;
			}
		}
	}

	if (best_alpha > 0.04) {
		vec3 col = mix(c_deep, c_mid, smoothstep(0.10, 0.38, best_heat));
		col = mix(col, c_hot, smoothstep(0.38, 0.68, best_heat));
		col = mix(col, c_core, smoothstep(0.68, 0.92, best_heat));
		col = lut_sample(col, u_lut_tex);
		outc = vec4(col, best_alpha);
	}

	COLOR = outc;
}
