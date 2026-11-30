shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
uniform float u_style : hint_range(0.0, 3.0) = 0.0;
uniform float u_is_boss : hint_range(0.0, 1.0) = 0.0;
uniform float u_seed = 1.0;
uniform float u_time = 0.0;
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

void palette_for_style(float style, out vec3 c_dark, out vec3 c_mid, out vec3 c_hot) {
	if (style >= 2.5) {
		c_dark = vec3(0.420, 0.243, 0.459); // #6b3e75
		c_mid  = vec3(0.659, 0.518, 0.953); // #a884f3
		c_hot  = vec3(0.918, 0.678, 0.929); // #eaaded
	} else if (style >= 1.5) {
		c_dark = vec3(0.137, 0.565, 0.388); // #239063
		c_mid  = vec3(0.569, 0.859, 0.412); // #91db69
		c_hot  = vec3(0.804, 0.875, 0.424); // #cddf6c
	} else if (style >= 0.5) {
		c_dark = vec3(0.302, 0.396, 0.706); // #4d65b4
		c_mid  = vec3(0.561, 0.827, 1.000); // #8fd3ff
		c_hot  = vec3(0.561, 0.973, 0.886); // #8ff8e2
	} else {
		c_dark = vec3(0.702, 0.220, 0.192); // #b33831
		c_mid  = vec3(0.969, 0.588, 0.090); // #f79617
		c_hot  = vec3(0.976, 0.761, 0.169); // #f9c22b
	}
}

void fragment() {
	float p = clamp(u_progress, 0.0, 1.0);
	vec2 px_uv = quantize_uv_tex(UV, TEXTURE_PIXEL_SIZE);
	vec2 tex_res = max(vec2(1.0) / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)), vec2(1.0));

	vec3 c_dark;
	vec3 c_mid;
	vec3 c_hot;
	palette_for_style(u_style, c_dark, c_mid, c_hot);

	if (u_reduce > 0.5) {
		vec4 base_r = texture(TEXTURE, px_uv) * COLOR;
		vec3 tint = mix(base_r.rgb, c_mid, p * 0.45);
		COLOR = vec4(lut_sample(tint, u_lut_tex), base_r.a * (1.0 - p));
	} else {
		float flash_end = mix(0.16, 0.28, u_is_boss);
		float dissolve_start = mix(0.14, 0.24, u_is_boss);

		vec2 sample_uv = px_uv;
		if (p < flash_end) {
			float shake_amp = mix(1.0, 2.2, u_is_boss) * (1.0 - p / max(flash_end, 0.001));
			float jitter = sin(u_time * 90.0 + u_seed * 13.7) * shake_amp * TEXTURE_PIXEL_SIZE.x;
			sample_uv.x = clamp(px_uv.x + jitter, 0.0, 1.0);
		}

		vec4 base = texture(TEXTURE, sample_uv) * COLOR;
		if (base.a < 0.04) {
			COLOR = vec4(0.0);
		} else {
			vec2 cell = floor(sample_uv * tex_res);
			float bayer = px_bayer4(cell);
			float n_body = px_fbm(cell * 0.22 + vec2(u_seed * 3.7, -u_seed * 2.1));
			float n_fine = px_vnoise(cell * 0.55 + vec2(u_seed * 7.3, 4.1));
			float crack_n = abs(n_body - 0.5) * 2.0;

			// Phase 1: bright hit-flash and boss internal glowing fractures
			float flash_k = (1.0 - smoothstep(0.0, flash_end, p)) * 0.82;
			float crack_glow = 0.0;
			if (u_is_boss > 0.5) {
				float crack_thresh = mix(0.14, 0.34, clamp(p / 0.45, 0.0, 1.0));
				crack_glow = (1.0 - smoothstep(0.0, crack_thresh, crack_n)) * smoothstep(0.02, 0.16, p);
			}

			// Phase 2: upward Bayer-dithered disintegration
			float dp = clamp((p - dissolve_start) / max(1.0 - dissolve_start, 0.001), 0.0, 1.0);
			float dissolve_field = (1.0 - sample_uv.y) * 0.46 + n_body * 0.40 + n_fine * 0.14;
			float cut = dp * 1.18 - 0.08 + (bayer - 0.5) * 0.22;
			float diff = dissolve_field - cut;

			// Rising ember/shard flecks above the dissolving front
			float fleck_band = step(0.0, -diff) * step(-0.18, diff);
			float fleck_n = px_hash21(cell + vec2(floor(u_time * 14.0), u_seed * 5.0));
			float fleck = fleck_band * step(0.76, fleck_n) * (1.0 - smoothstep(0.72, 1.0, p));

			if (diff < 0.0 && fleck < 0.5) {
				COLOR = vec4(0.0);
			} else if (fleck > 0.5 && diff < 0.0) {
				vec3 fcol = mix(c_mid, c_hot, fleck_n);
				COLOR = vec4(lut_sample(fcol, u_lut_tex), 0.92 * (1.0 - smoothstep(0.75, 1.0, p)));
			} else {
				float edge = (1.0 - smoothstep(0.0, 0.20, diff)) * smoothstep(0.0, 0.08, dp);
				vec3 col = mix(base.rgb, c_hot, flash_k);
				col = mix(col, c_dark, clamp(edge * 0.6, 0.0, 0.6));
				col = mix(col, c_mid, clamp(edge * 1.15 + crack_glow * 0.85, 0.0, 1.0));
				col = mix(col, c_hot, clamp(smoothstep(0.45, 1.0, edge) + smoothstep(0.55, 1.0, crack_glow), 0.0, 1.0));
				col = lut_sample(col, u_lut_tex);
				COLOR = vec4(col, base.a);
			}
		}
	}
}
