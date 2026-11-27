shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_seed = 1.0;
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	const vec2 GRID = vec2(24.0, 30.0);
	vec2 uv = quantize_uv(UV, GRID);
	vec2 cell = floor(uv * GRID);
	float bayer = px_bayer4(cell);

	// Resurrect 64 fire ramp
	vec3 c_deep = vec3(0.620, 0.157, 0.208); // #9e2835
	vec3 c_mid  = vec3(0.918, 0.310, 0.212); // #ea4f36
	vec3 c_hot  = vec3(0.969, 0.588, 0.090); // #f79617
	vec3 c_core = vec3(0.976, 0.761, 0.169); // #f9c22b

	// h = 0 at chimney mouth (bottom), 1 at top of plume
	float h = clamp(1.0 - uv.y, 0.0, 1.0);
	float t = u_time;

	vec4 outc = vec4(0.0);
	if (u_reduce > 0.5) {
		float mouth = (1.0 - smoothstep(0.0, 0.35, h)) * (1.0 - smoothstep(0.18, 0.42, abs(uv.x - 0.5)));
		if (mouth > 0.25) {
			vec3 col = mix(c_deep, c_hot, mouth);
			col = lut_sample(col, u_lut_tex);
			outc = vec4(col, mouth * 0.85);
		}
	} else {
		float sway = (px_fbm(vec2(h * 3.2 - t * 3.8, u_seed)) - 0.5) * (0.08 + 0.22 * h);
		float half_w = mix(0.32, 0.05, pow(h, 0.85));
		float x_dist = abs(uv.x - 0.5 + sway) / max(half_w, 0.02);

		float lick_noise = px_fbm(vec2((uv.x - 0.5) * 4.5, h * 3.6 - t * 6.5 + u_seed * 2.1));
		float base_glow = (1.0 - smoothstep(0.0, 0.28, h)) * (1.0 - smoothstep(0.55, 1.05, x_dist));
		float plume = (1.0 - smoothstep(0.32, 1.02, x_dist)) * (1.0 - smoothstep(0.28, 0.92, h));
		float flame = max(base_glow, plume * (0.68 + 0.62 * lick_noise));

		// Rising pixel embers above the tongues
		float ember_mask = 0.0;
		vec2 e_uv = vec2(cell.x * 0.45 + sway * 4.0, cell.y * 0.45 + floor(t * 14.0 + u_seed * 7.0));
		float e_rnd = px_hash21(floor(e_uv));
		if (e_rnd > 0.92 && h > 0.22 && h < 0.96 && abs(uv.x - 0.5) < 0.36) {
			ember_mask = (1.0 - h * 0.65) * 0.9;
		}

		float mask = max(flame, ember_mask);
		if (mask > bayer * 0.38 + 0.08) {
			float heat = clamp((1.0 - h * 0.72) * (1.0 - x_dist * 0.48) + lick_noise * 0.28, 0.0, 1.0);
			if (ember_mask > flame) {
				heat = 0.72 + 0.25 * sin(t * 12.0 + cell.x);
			}
			vec3 col = mix(c_deep, c_mid, smoothstep(0.12, 0.40, heat));
			col = mix(col, c_hot, smoothstep(0.40, 0.70, heat));
			col = mix(col, c_core, smoothstep(0.70, 0.95, heat));
			col = lut_sample(col, u_lut_tex);
			float alpha = clamp(mask * 1.15, 0.0, 0.95);
			outc = vec4(col, alpha);
		}
	}
	COLOR = outc;
}
