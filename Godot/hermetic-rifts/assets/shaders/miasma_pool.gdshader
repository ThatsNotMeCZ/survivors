shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "fx_pixel.gdshaderinc"

uniform float u_kind : hint_range(0.0, 4.0) = 0.0;
uniform float u_time = 0.0;
uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
uniform float u_seed = 1.0;
uniform float u_has_tex : hint_range(0.0, 1.0) = 0.0;
uniform float u_grid_px : hint_range(16.0, 256.0) = 64.0;

float pool_bubble_ring(vec2 p, float speed, float scale) {
	vec2 sp = p * scale;
	vec2 cell = floor(sp);
	vec2 local = fract(sp) - vec2(0.5);
	float rx = px_hash21(cell + vec2(u_seed * 3.1, 7.7));
	float ry = px_hash21(cell + vec2(19.3, u_seed * 5.3));
	float life_t = fract(u_time * speed + rx * 6.2831853);
	float rad = sin(clamp(life_t / 0.88, 0.0, 1.0) * 3.14159265) * (0.20 + ry * 0.14);
	vec2 offset = (vec2(rx, ry) - vec2(0.5)) * 0.28;
	float d = length(local - offset);
	float disk = step(d, rad) * step(life_t, 0.70);
	float pop_ring = step(abs(d - rad), 0.08) * step(0.60, life_t) * step(life_t, 0.94);
	return max(disk * 0.78, pop_ring) * step(0.06, rad);
}

vec3 ramp_smoke(float h) {
	return lut_sample(fx_ramp5(
		vec3(0.141, 0.133, 0.204), // #242234
		vec3(0.220, 0.278, 0.282), // #384748
		vec3(0.325, 0.459, 0.427), // #53756d
		vec3(0.533, 0.690, 0.616), // #88b09d
		vec3(0.776, 0.878, 0.812), // #c6e0cf
		h
	), u_lut_tex);
}

// Structured faceted crystal ice plate value + fracture seams
vec2 ice_crystal_plates(vec2 p, float seed) {
	vec2 gp = p * 2.4 + vec2(seed * 0.7, -seed * 0.4);
	vec2 id = floor(gp);
	vec2 f = fract(gp);
	float d1 = 8.0;
	float d2 = 8.0;
	float plate_h = 0.5;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			vec2 nb = vec2(float(dx), float(dy));
			vec2 pt = vec2(
				px_hash21(id + nb + vec2(1.7, 3.1)),
				px_hash21(id + nb + vec2(7.3, 9.7))
			) * 0.72 + vec2(0.14);
			vec2 diff = nb + pt - f;
			float dist = length(diff);
			if (dist < d1) {
				d2 = d1;
				d1 = dist;
				plate_h = px_hash21(id + nb + vec2(13.1, 5.9));
			} else if (dist < d2) {
				d2 = dist;
			}
		}
	}
	float seam = 1.0 - smoothstep(0.04, 0.15, d2 - d1);
	return vec2(plate_h, seam);
}

void fragment() {
	vec2 grid = fx_grid_dim_capped(48.0);
	vec2 uv = quantize_uv(UV, grid);
	vec2 cell = floor(uv * grid);
	float bayer = px_bayer4(cell + vec2(u_seed * 5.0, u_seed * 3.0));

	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	vec4 outc = vec4(0.0);

	float splash = smoothstep(0.0, 0.09, u_progress);
	float evaporate = smoothstep(0.72, 1.0, u_progress);
	float anim_t = u_reduce > 0.5 ? 0.0 : u_time;

	if (u_kind >= 3.5) {
		// Kind 4: Outer crystalline frost rime aura around a frozen env hazard (blends gently into floor)
		float n_rim = px_fbm(p * 2.6 + vec2(u_seed * 1.9, -u_seed * 1.3));
		float outer_r = (0.94 + (n_rim - 0.5) * 0.18) * (1.0 - evaporate * 0.22);
		float inner_r = 0.62;
		float ring_band = smoothstep(inner_r - 0.08, inner_r + 0.10, r) * (1.0 - smoothstep(outer_r - 0.20, outer_r, r));
		float flecks = step(0.72, px_hash21(cell + vec2(floor(u_seed * 7.0), 3.0))) * (1.0 - smoothstep(outer_r - 0.16, outer_r, r)) * step(0.55, r);
		float mask = max(ring_band * 0.72, flecks * 0.65) * (1.0 - evaporate * 0.75);
		if (r <= 1.0 && mask > bayer * 0.56 + 0.08) {
			float heat = clamp(0.32 + ring_band * 0.35 + flecks * 0.32, 0.0, 0.92);
			outc = vec4(fx_ramp(1.0, heat), 0.42 * (1.0 - evaporate * 0.7));
		}
	} else if (u_kind >= 2.5) {
		// Kind 3: Smoke cloud — billowing stepped vapor puffs with dithered edges
		float drift_n = px_fbm(p * 2.4 + vec2(anim_t * 0.35 + u_seed, -anim_t * 0.28));
		float billow = px_fbm(p * 3.6 - vec2(anim_t * 0.45, anim_t * 0.32) + drift_n * 0.65);
		float cloud_r = (0.90 + (drift_n - 0.5) * 0.24) * mix(0.65, 1.0, splash);
		float density = clamp((cloud_r - r) / 0.32, 0.0, 1.0) * (0.55 + 0.55 * billow);
		if (r <= 1.02 && density > bayer * 0.55 + evaporate * 0.68 + 0.06) {
			float band = step(0.38, billow) * 0.32 + step(0.62, billow) * 0.34 + density * 0.28;
			outc = vec4(ramp_smoke(band), 0.78);
		}
	} else if (u_kind >= 1.5) {
		// Kind 2: Shatter Frost — structured faceted crystalline ice inside physical crater (or standalone ice patch)
		vec2 plates = ice_crystal_plates(p, u_seed);
		float plate_h = plates.x;
		float seam = plates.y;
		float sheen = 0.5 + 0.5 * sin(anim_t * 2.2 + plate_h * 6.0 + u_seed);

		if (u_has_tex > 0.5) {
			vec4 spr = texture(TEXTURE, uv);
			if (spr.a >= 0.04) {
				float bright = max(spr.r, max(spr.g, spr.b));
				float min_c = min(spr.r, min(spr.g, spr.b));
				float chroma = bright - min_c;
				float center_bias = 1.0 - smoothstep(0.50, 0.84, r);
				float liquid_mask = smoothstep(0.12, 0.34, chroma) * smoothstep(0.22, 0.44, bright) * center_bias;
				// Smoothly melt frost back during final 25% of reaction duration
				float frost_amt = 1.0 - smoothstep(0.75, 1.0, u_progress);
				// Frost-tint dark stone rim into cold permafrost slate
				vec3 rim_frost = mix(spr.rgb, vec3(0.23, 0.25, 0.40), 0.58 * frost_amt);
				float rim_rime = step(0.58, px_vnoise(p * 4.5 + u_seed)) * (1.0 - liquid_mask) * smoothstep(0.45, 0.78, r) * frost_amt;
				rim_frost = mix(rim_frost, vec3(0.561, 0.827, 1.000), rim_rime * 0.45);
				// Crystalline ice interior over liquid well
				float ice_heat = clamp(0.30 + plate_h * 0.46 + sheen * 0.14 - seam * 0.42, 0.08, 0.96);
				vec3 ice_col = fx_ramp(1.0, ice_heat);
				// Soft crater floor edge blend
				float edge_fade = 1.0 - smoothstep(0.72, 0.98, r);
				float alpha = spr.a * mix(0.65, 1.0, edge_fade);
				if (edge_fade < 0.95 && alpha < bayer * 0.52 + 0.08) {
					alpha = 0.0;
				}
				vec3 final_col = mix(rim_frost, ice_col, clamp(liquid_mask * 1.25 * frost_amt, 0.0, 1.0));
				outc = vec4(lut_sample(final_col, u_lut_tex), alpha);
			}
		} else {
			float edge_noise = px_fbm(p * 2.5 + vec2(u_seed * 2.1, -u_seed));
			float pool_r = (0.86 + (edge_noise - 0.5) * 0.20) * mix(0.58, 1.0, splash) * (1.0 - evaporate * 0.18);
			float rim_band = clamp((pool_r - r) / 0.24, 0.0, 1.0);
			if (r <= 1.02 && rim_band > bayer * 0.54 + evaporate * 0.72 + 0.05) {
				float frost_edge = 1.0 - smoothstep(0.18, 0.46, rim_band);
				float heat = clamp(0.26 + plate_h * 0.45 + sheen * 0.12 - seam * 0.44 - frost_edge * 0.28, 0.06, 0.96);
				outc = vec4(fx_ramp(1.0, heat), mix(0.90, 0.55, frost_edge));
			}
		}
	} else {
		float edge_noise = px_fbm(p * 2.4 + vec2(u_seed * 2.1 + anim_t * 0.10, -u_seed - anim_t * 0.08));
		float pool_r = (0.84 + (edge_noise - 0.5) * 0.20) * mix(0.55, 1.0, splash) * (1.0 - evaporate * 0.14);
		float halo_r = pool_r + 0.16;

		if (u_kind < 0.5) {
			// Kind 0: Caustic Acid Pool (noxious elite death puddle)
			float rim_band = clamp((pool_r - r) / 0.22, 0.0, 1.0);
			if (r <= 1.02 && rim_band > bayer * 0.56 + evaporate * 0.76 + 0.04) {
				vec2 flow = vec2(
					px_fbm(p * 1.8 + vec2(anim_t * 0.18, -anim_t * 0.14) + u_seed),
					px_fbm(p * 1.8 + vec2(-anim_t * 0.14, anim_t * 0.18) - u_seed)
				);
				float surface = px_fbm(p * 2.6 + flow * 0.75);
				float bubbles = u_reduce > 0.5 ? 0.0 : pool_bubble_ring(p + flow * 0.08, 0.26, 3.2);
				float meniscus = 1.0 - smoothstep(0.08, 0.26, rim_band);
				float band1 = step(0.42, surface);
				float band2 = step(0.64, surface);
				float heat = clamp(0.18 + band1 * 0.28 + band2 * 0.24 + bubbles * 0.40 - meniscus * 0.52, 0.03, 0.96);
				outc = vec4(fx_ramp(2.0, heat), mix(0.90, 0.50, meniscus));
			}
		} else {
			// Kind 1: Burn Trail (3-layer lava puddle: scorched ground blend -> cooling basalt crust -> molten core)
			float scorch_band = clamp((halo_r - r) / 0.24, 0.0, 1.0);
			float core_band = clamp((pool_r - r) / 0.20, 0.0, 1.0);
			if (r <= 1.02 && core_band > bayer * 0.52 + evaporate * 0.74 + 0.05) {
				vec2 flow = vec2(
					px_fbm(p * 1.7 + vec2(anim_t * 0.18, -anim_t * 0.14) + u_seed),
					px_fbm(p * 1.7 + vec2(-anim_t * 0.14, anim_t * 0.18) - u_seed)
				);
				float surface = px_fbm(p * 2.5 + flow * 0.75);
				float bubbles = u_reduce > 0.5 ? 0.0 : pool_bubble_ring(p + flow * 0.08, 0.26, 2.8);
				float crust_rim = 1.0 - smoothstep(0.10, 0.34, core_band);
				float cool = smoothstep(0.45, 0.96, u_progress) * 0.42;
				float band1 = step(0.40, surface);
				float band2 = step(0.64, surface);
				float heat = clamp(0.20 + band1 * 0.30 + band2 * 0.26 + bubbles * 0.42 - crust_rim * 0.62 - cool, 0.02, 0.96);
				outc = vec4(fx_ramp(0.0, heat), mix(0.92, 0.65, crust_rim));
			} else if (r <= 1.02 && scorch_band > bayer * 0.62 + evaporate * 0.78 + 0.14) {
				// Soft scorched ash blend into floor tiles
				vec3 scorch = lut_sample(vec3(0.180, 0.133, 0.184), u_lut_tex);
				outc = vec4(scorch, 0.44 * (1.0 - evaporate));
			}
		}
	}
	COLOR = outc;
}
