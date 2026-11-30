shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "fx_pixel.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
uniform float u_kind : hint_range(0.0, 6.0) = 0.0;
uniform float u_style : hint_range(0.0, 6.0) = 0.0;
uniform float u_is_crit : hint_range(0.0, 1.0) = 0.0;
uniform float u_seed = 1.0;

vec3 sample_impact_ramp(float base_style, float heat) {
	if (u_is_crit > 0.5) {
		return lut_sample(fx_ramp_crit(heat), u_lut_tex);
	}
	return fx_ramp(base_style, heat);
}

float grid_cap_for_kind(float kind) {
	if (kind < 0.5) return 40.0;
	if (kind < 1.5) return 44.0;
	if (kind < 2.5) return 40.0;
	if (kind < 3.5) return 32.0;
	if (kind < 4.5) return 48.0;
	if (kind < 5.5) return 48.0;
	return 36.0;
}

void fragment() {
	vec2 grid = fx_grid_dim_capped(grid_cap_for_kind(u_kind));
	vec2 uv = quantize_uv(UV, grid);
	vec2 cell = floor(uv * grid);
	float bayer = px_bayer4(cell);

	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float ang = atan(p.y, p.x + 0.00001);
	vec4 outc = vec4(0.0);

	if (r <= 1.04) {
		float t = clamp(u_progress, 0.0, 1.0);
		float erode = smoothstep(0.66, 1.0, t);

		if (u_kind < 0.5) {
			// Kind 0: Explosive Censer / Strike burst — chunky pixel fireball, stepped shock ring, 6 pixel shards
			float wave_r = clamp(t / 0.85, 0.10, 1.0) * 0.84;
			float hw = mix(0.14, 0.06, t);
			float ring = step(abs(r - wave_r), hw);
			float puff_n = px_fbm(p * 3.0 + u_seed * 2.7);
			float fireball = step(r, wave_r * (0.58 + 0.22 * puff_n)) * (1.0 - t * 0.82);
			float shards = fx_debris_burst(p, t, u_seed, 6);
			float smoke_n = px_vnoise(p * 3.6 + u_seed * 3.3);
			float smoke = step(0.50, smoke_n) * step(r, wave_r + 0.08) * (1.0 - t * 0.72) * 0.72;

			float mask = max(max(ring, fireball), max(shards, smoke));
			if (mask > bayer * 0.38 + 0.05 + erode * 0.50) {
				if (smoke > max(ring, max(fireball, shards))) {
					vec3 ash = mix(vec3(0.180, 0.133, 0.184), vec3(0.322, 0.271, 0.345), step(0.68, smoke_n));
					outc = vec4(lut_sample(ash, u_lut_tex), 0.86);
				} else {
					float heat = clamp(0.24 + ring * 0.45 + fireball * 0.52 + shards * 0.65, 0.0, 1.0);
					outc = vec4(sample_impact_ramp(u_style, heat), 0.94);
				}
			}
		} else if (u_kind < 1.5) {
			// Kind 1: Crucible Cull Detonation — chunky pixelated vertical pillar, stepped ring, pixel diamond seal & 6 embers
			float beam_t = clamp(t / 0.32, 0.0, 1.0);
			float beam_hw = mix(0.22, 0.06, beam_t);
			float beam = step(abs(p.x), beam_hw) * step(t, 0.34) * step(p.y, 0.22) * (1.0 - beam_t * 0.4);
			float wave_r = clamp(t / 0.86, 0.12, 1.0) * 0.90;
			float ring = step(abs(r - wave_r), mix(0.13, 0.065, t));
			float manhattan = abs(p.x) + abs(p.y);
			float diamond = step(abs(manhattan - wave_r * 0.86), 0.09) * (1.0 - t * 0.55);
			float core = step(r, wave_r * 0.36) * (1.0 - t * 0.85);
			float sparks = fx_debris_burst(p, t, u_seed + 5.3, 6);

			float mask = max(max(ring, diamond), max(max(core, beam), sparks));
			if (mask > bayer * 0.36 + 0.05 + erode * 0.52) {
				float heat = clamp(0.22 + ring * 0.44 + diamond * 0.42 + core * 0.58 + beam * 0.68 + sparks * 0.55, 0.0, 1.0);
				outc = vec4(sample_impact_ramp(u_style, heat), 0.95);
			}
		} else if (u_kind < 2.5) {
			// Kind 2: Tether Latch / Alchemy Shock / Frost Ring — toothed pixel ring + core + 6 sparks (respects u_style)
			float wave_r = clamp(t / 0.82, 0.10, 1.0) * 0.84;
			float ring = step(abs(r - wave_r), 0.08);
			float teeth = step(0.48, fract(ang * 6.0 / 6.2831853 + t * 0.40)) * step(abs(r - wave_r * 0.88), 0.075);
			float core = step(r, 0.34 * (1.0 - t * 0.75)) * (1.0 - t * 0.80);
			float sparks = fx_debris_burst(p, t, u_seed + 3.1, 6);

			float mask = max(max(ring, teeth), max(core, sparks));
			if (mask > bayer * 0.38 + 0.05 + erode * 0.50) {
				float use_style = u_style > 0.1 ? u_style : 5.0;
				float heat = clamp(0.26 + ring * 0.44 + teeth * 0.40 + core * 0.52 + sparks * 0.55, 0.0, 1.0);
				outc = vec4(sample_impact_ramp(use_style, heat), 0.94);
			}
		} else if (u_kind < 3.5) {
			// Kind 3: Simplified Phosphor Gland — crisp 32x32 pixel core flash + 1 stepped ring + 6 chunky pixel sparks (4 tones)
			float wave_r = mix(0.18, 0.90, pow(t, 0.55));
			float ring = step(abs(r - wave_r), mix(0.14, 0.06, t)) * (1.0 - smoothstep(0.55, 1.0, t));
			float flash = step(r, mix(0.50, 0.14, t)) * (1.0 - smoothstep(0.05, 0.42, t));
			float sparks = fx_debris_burst(p, t, u_seed + 7.9, 6);

			float mask = max(max(ring, flash), sparks);
			if (mask > bayer * 0.34 + 0.06 + erode * 0.48) {
				vec3 c_deep = vec3(0.682, 0.137, 0.204); // #ae2334
				vec3 c_hot  = vec3(0.969, 0.588, 0.090); // #f79617
				vec3 c_gold = vec3(0.984, 1.000, 0.525); // #fbff86
				vec3 c_wht  = vec3(1.000, 1.000, 1.000); // #ffffff
				vec3 col = c_deep;
				if (ring > 0.5) {
					col = t < 0.38 ? c_hot : c_deep;
				}
				if (sparks > 0.5) {
					col = t < 0.50 ? c_gold : c_hot;
				}
				if (flash > 0.5) {
					col = r < 0.22 ? c_wht : c_gold;
				}
				outc = vec4(lut_sample(col, u_lut_tex), 0.95);
			}
		} else if (u_kind < 4.5) {
			// Kind 4: Mercurial Tempest — pixelated quicksilver/aether nova ring + 4-point pixel star + droplets
			float wave_r = clamp(t / 0.85, 0.14, 1.0) * 0.92;
			float outer_ring = step(abs(r - wave_r), mix(0.11, 0.055, t));
			float inner_ring = step(abs(r - wave_r * 0.55), 0.055) * (1.0 - t * 0.65);
			// Rotating 4-point diamond/star cross
			float rot = t * 1.4;
			vec2 rp = vec2(p.x * cos(rot) - p.y * sin(rot), p.x * sin(rot) + p.y * cos(rot));
			float star = step(min(abs(rp.x), abs(rp.y)), 0.065) * step(r, wave_r * 0.92) * (1.0 - t * 0.72);
			float droplets = fx_debris_burst(p, t, u_seed + 9.1, 8);

			float mask = max(max(outer_ring, inner_ring), max(star, droplets));
			if (mask > bayer * 0.36 + 0.05 + erode * 0.50) {
				float heat = clamp(0.28 + outer_ring * 0.46 + inner_ring * 0.34 + star * 0.54 + droplets * 0.58, 0.0, 1.0);
				float q_style = u_style > 0.1 ? u_style : 6.0;
				outc = vec4(sample_impact_ramp(q_style, heat), 0.94);
			}
		} else if (u_kind < 5.5) {
			// Kind 5: Boss Spawn Knockback & Overheat Radial Shockwave — chunky pixel ring + radial pressure ticks + debris
			float wave_r = clamp(t / 0.88, 0.12, 1.0) * 0.94;
			float wave = step(abs(r - wave_r), mix(0.13, 0.06, t));
			float ticks = step(0.62, fract(ang * 8.0 / 6.2831853 + u_seed)) * step(abs(r - wave_r * 0.74), 0.09) * (1.0 - t * 0.60);
			float core = step(r, 0.28 * (1.0 - t)) * (1.0 - t * 0.78);
			float debris = fx_debris_burst(p, t, u_seed + 4.3, 8);

			float mask = max(max(wave, ticks), max(core, debris));
			if (mask > bayer * 0.38 + 0.05 + erode * 0.50) {
				float heat = clamp(0.24 + wave * 0.52 + ticks * 0.38 + core * 0.56 + debris * 0.58, 0.0, 1.0);
				outc = vec4(sample_impact_ramp(u_style, heat), 0.94);
			}
		} else {
			// Kind 6: Pixelated Telegraph (Crucible Cull / Phosphor Reticle)
			float outer_ring = step(abs(r - 0.92), 0.065);
			float dash = step(0.35, fract(ang * 8.0 / 6.2831853 + u_time * 0.5));
			float fill_box = step(max(abs(p.x), abs(p.y)), mix(0.12, 0.56, t));
			float center_dot = step(r, 0.14);
			float mask = max(outer_ring * dash * 0.92, max(fill_box * 0.55, center_dot * 0.95));
			if (mask > bayer * 0.40 + 0.04) {
				float heat = clamp(0.25 + outer_ring * 0.45 + fill_box * 0.35 + center_dot * 0.55 + t * 0.28, 0.0, 1.0);
				outc = vec4(sample_impact_ramp(u_style, heat), 0.88);
			}
		}
	}
	COLOR = outc;
}
