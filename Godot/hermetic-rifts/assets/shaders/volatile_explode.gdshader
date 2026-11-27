shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
// 0=fire (cinder/prima), 1=frost (rime/glacial), 2=voltaic (foundry), 3=vitriol (putrid), 4=astral (aether)
uniform float u_style : hint_range(0.0, 4.0) = 0.0;
uniform float u_seed = 1.0;

void fragment() {
	const float GRID = 64.0;
	vec2 uv = quantize_uv(UV, vec2(GRID));
	vec2 cell = floor(uv * GRID);
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float ang = atan(p.y, p.x + 0.00001);
	float bayer = px_bayer4(cell);
	float t = clamp(u_progress, 0.0, 1.0);

	// Biome elemental explosion ramps (Resurrect 64)
	vec3 c_smoke = vec3(0.180, 0.133, 0.184); // #2e222f
	vec3 c_deep  = vec3(0.682, 0.137, 0.204); // #ae2334
	vec3 c_mid   = vec3(0.918, 0.310, 0.212); // #ea4f36
	vec3 c_hot   = vec3(0.969, 0.588, 0.090); // #f79617
	vec3 c_core  = vec3(0.984, 1.000, 0.525); // #fbff86

	if (u_style >= 3.5) {
		// 4: Astral nova
		c_smoke = vec3(0.196, 0.200, 0.325);
		c_deep  = vec3(0.420, 0.243, 0.459);
		c_mid   = vec3(0.565, 0.369, 0.663);
		c_hot   = vec3(0.659, 0.518, 0.953);
		c_core  = vec3(0.918, 0.678, 0.929);
	} else if (u_style >= 2.5) {
		// 3: Vitriol splash
		c_smoke = vec3(0.192, 0.212, 0.220);
		c_deep  = vec3(0.086, 0.353, 0.298);
		c_mid   = vec3(0.118, 0.737, 0.451);
		c_hot   = vec3(0.569, 0.859, 0.412);
		c_core  = vec3(0.804, 0.875, 0.424);
	} else if (u_style >= 1.5) {
		// 2: Foundry galvanic burst
		c_smoke = vec3(0.243, 0.208, 0.275);
		c_deep  = vec3(0.804, 0.408, 0.239);
		c_mid   = vec3(0.969, 0.588, 0.090);
		c_hot   = vec3(0.976, 0.761, 0.169);
		c_core  = vec3(1.000, 1.000, 1.000);
	} else if (u_style >= 0.5) {
		// 1: Cryo ice shatter
		c_smoke = vec3(0.196, 0.200, 0.325);
		c_deep  = vec3(0.302, 0.396, 0.706);
		c_mid   = vec3(0.302, 0.608, 0.902);
		c_hot   = vec3(0.561, 0.827, 1.000);
		c_core  = vec3(1.000, 1.000, 1.000);
	}

	// 1. Expanding jagged shockwave ring (peaks fast, reaches outer radius)
	float wave_r = mix(0.18, 0.98, pow(t, 0.55));
	float jagged = (px_vnoise(vec2(ang * 5.0 + u_seed, t * 4.0)) - 0.5) * 0.14;
	float ring_w = mix(0.16, 0.05, t);
	float ring = (1.0 - smoothstep(ring_w * 0.35, ring_w, abs(r - (wave_r + jagged)))) * (1.0 - smoothstep(0.45, 0.95, t));

	// 2. Billowing turbulent fireball / shatter cloud
	float cloud_r = mix(0.22, 0.86, pow(t, 0.48));
	float n = px_fbm(p * 3.2 - normalize(p + vec2(0.0001)) * t * 2.2 + vec2(u_seed * 7.1, u_seed * 3.3));
	float cloud_edge = cloud_r + (n - 0.5) * 0.32;
	float cloud_mask = (1.0 - smoothstep(cloud_edge - 0.24, cloud_edge, r));
	// Hollow out center during late dissipation for a billowing smoke ring
	float hollow = smoothstep(0.35, 0.88, t) * (1.0 - smoothstep(0.0, mix(0.05, 0.62, t), r));
	float cloud = clamp(cloud_mask - hollow * 0.85, 0.0, 1.0) * (1.0 - smoothstep(0.62, 1.0, t));

	// 3. Initial blinding flash
	float flash = (1.0 - smoothstep(0.0, 0.55, r)) * (1.0 - smoothstep(0.0, 0.28, t));

	// 4. Radial flying sparks / shards
	float sparks = 0.0;
	for (int k = 0; k < 10; k++) {
		float fk = float(k);
		float s_ang = (fk / 10.0) * TAU + (px_hash21(vec2(fk, u_seed)) - 0.5) * 0.45;
		float s_spd = mix(0.55, 0.98, px_hash21(vec2(u_seed, fk * 3.7)));
		float sr = mix(0.08, s_spd, pow(t, 0.62));
		vec2 sp = vec2(cos(s_ang), sin(s_ang)) * sr;
		float sd = length(p - sp);
		float s_rad = mix(0.075, 0.025, t);
		float s_hit = step(sd, s_rad) * (1.0 - smoothstep(0.55, 0.96, t));
		sparks = max(sparks, s_hit);
	}

	float density = clamp(max(max(cloud, ring * 0.92), max(flash, sparks)), 0.0, 1.0);
	vec4 outc = vec4(0.0);
	if (r <= 1.0 && density > bayer * 0.42 + 0.06) {
		float heat = clamp(
			flash * 1.15
			+ ring * (0.85 - t * 0.45)
			+ sparks * 0.95
			+ cloud * ((1.0 - t * 0.85) * (0.55 + n * 0.55)),
			0.0,
			1.0
		);
		vec3 col = mix(c_smoke, c_deep, smoothstep(0.08, 0.28, heat));
		col = mix(col, c_mid, smoothstep(0.28, 0.52, heat));
		col = mix(col, c_hot, smoothstep(0.52, 0.76, heat));
		col = mix(col, c_core, smoothstep(0.76, 0.96, heat));
		col = lut_sample(col, u_lut_tex);
		float alpha = clamp(density * (1.0 - smoothstep(0.74, 1.0, t)), 0.0, 0.96);
		outc = vec4(col, alpha);
	}
	COLOR = outc;
}
