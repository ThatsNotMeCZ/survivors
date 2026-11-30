shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform float u_time = 0.0;
// 0=cinder, 1=rime, 2=glacial, 3=foundry, 4=putrid, 5=aether, 6=prima
uniform float u_style : hint_range(0.0, 6.0) = 0.0;
uniform float u_player_in : hint_range(0.0, 1.0) = 0.0;
uniform float u_seed = 0.2;
uniform float u_fade : hint_range(0.0, 1.0) = 1.0;
uniform float u_has_tex : hint_range(0.0, 1.0) = 1.0;
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7) + u_seed * 17.31);
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
	float n = hash21(p);
	return vec2(n, hash21(p + n + 19.19));
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	v += 0.52 * vnoise(p);
	v += 0.31 * vnoise(p * 2.08 + vec2(13.1, 7.7));
	v += 0.17 * vnoise(p * 4.15 + vec2(3.7, 29.3));
	return v;
}

float micro_bubble(vec2 p, float speed, float scale) {
	vec2 sp = p * scale;
	vec2 cell = floor(sp);
	vec2 local = fract(sp) - vec2(0.5);
	vec2 rnd = hash22(cell);
	float life_time = fract(u_time * speed + rnd.x * 6.28);
	float grow = sin(clamp(life_time / 0.85, 0.0, 1.0) * 3.14159);
	float radius = grow * (0.18 + rnd.y * 0.16);
	vec2 offset = (rnd - vec2(0.5)) * 0.38;
	float d = length(local - offset);
	return step(d, radius) * step(0.04, radius) * step(life_time, 0.92);
}

float bayer4(vec2 p) {
	vec2 f = floor(mod(p, 4.0));
	float x = f.x;
	float y = f.y;
	float v = 0.0;
	if (y < 0.5) {
		v = x < 0.5 ? 0.0 : (x < 1.5 ? 8.0 : (x < 2.5 ? 2.0 : 10.0));
	} else if (y < 1.5) {
		v = x < 0.5 ? 12.0 : (x < 1.5 ? 4.0 : (x < 2.5 ? 14.0 : 6.0));
	} else if (y < 2.5) {
		v = x < 0.5 ? 3.0 : (x < 1.5 ? 11.0 : (x < 2.5 ? 1.0 : 9.0));
	} else {
		v = x < 0.5 ? 15.0 : (x < 1.5 ? 7.0 : (x < 2.5 ? 13.0 : 5.0));
	}
	return v / 16.0;
}

vec3 pal_pick(vec3 c, vec3 a, vec3 b, vec3 d, vec3 e, vec3 f) {
	float da = dot(c - a, c - a);
	float db = dot(c - b, c - b);
	float dd = dot(c - d, c - d);
	float de = dot(c - e, c - e);
	float df = dot(c - f, c - f);
	float best = da;
	vec3 outc = a;
	if (db < best) { best = db; outc = b; }
	if (dd < best) { best = dd; outc = d; }
	if (de < best) { best = de; outc = e; }
	if (df < best) { outc = f; }
	return outc;
}

void fluid_overlay(vec2 p, float liquid_mask, inout vec3 col) {
	if (liquid_mask <= 0.02 || u_reduce > 0.5) {
		return;
	}
	float flow_speed = mix(0.24, 0.42, u_player_in);
	vec2 flow = vec2(
		fbm(p * 2.4 + vec2(u_time * flow_speed, -u_time * flow_speed * 0.8)),
		fbm(p * 2.4 + vec2(-u_time * flow_speed * 0.8, u_time * flow_speed))
	);
	float surface = fbm(p * 3.4 + flow * 1.1);
	float micro1 = micro_bubble(p + flow * 0.14, mix(0.28, 0.48, u_player_in), 6.2);
	float micro2 = micro_bubble(p - flow * 0.14 + vec2(13.7, 29.1), mix(0.36, 0.56, u_player_in), 8.5);
	float micro_total = clamp(micro1 + micro2, 0.0, 1.0);
	float pulse = 0.5 + 0.5 * sin(u_time * 3.4 + u_seed * 6.0);
	float react = u_player_in * (0.5 + 0.5 * sin(u_time * 5.2)) * 0.28;

	vec3 fluid = vec3(0.0);
	float overlay_a = 0.0;

	if (u_style > 5.5) {
		// 6: Prima Materia molten gold swirl
		float ang = atan(p.y, p.x + 0.0001) + u_time * 0.9 - length(p) * 3.2;
		float swirl = 0.5 + 0.5 * sin(ang * 3.0 + surface * 3.0);
		vec3 c0 = vec3(0.431, 0.153, 0.153);
		vec3 c1 = vec3(0.804, 0.408, 0.239);
		vec3 c2 = vec3(0.969, 0.588, 0.090);
		vec3 c3 = vec3(0.976, 0.761, 0.169);
		vec3 c4 = vec3(0.984, 1.000, 0.525);
		fluid = mix(c1, c2, swirl);
		fluid = mix(fluid, c3, step(0.55, surface) * 0.7);
		fluid = mix(fluid, c4, micro_total * 0.9 + react);
		fluid = pal_pick(fluid, c0, c1, c2, c3, c4);
		overlay_a = clamp((0.42 + swirl * 0.28 + micro_total * 0.35 + react) * liquid_mask, 0.0, 0.76);
	} else if (u_style > 4.5) {
		// 5: Aether astral rift swirl + twinkling stars
		float ang = atan(p.y, p.x + 0.0001) - u_time * 1.15 + length(p) * 3.6;
		float swirl = 0.5 + 0.5 * sin(ang * 3.0 + surface * 2.5);
		vec3 c0 = vec3(0.196, 0.200, 0.325);
		vec3 c1 = vec3(0.420, 0.243, 0.459);
		vec3 c2 = vec3(0.565, 0.369, 0.663);
		vec3 c3 = vec3(0.659, 0.518, 0.953);
		vec3 c4 = vec3(0.918, 0.678, 0.929);
		fluid = mix(c1, c2, swirl);
		fluid = mix(fluid, c3, step(0.52, surface) * 0.75);
		fluid = mix(fluid, c4, micro_total * 0.95 + react);
		fluid = pal_pick(fluid, c0, c1, c2, c3, c4);
		overlay_a = clamp((0.40 + swirl * 0.28 + micro_total * 0.38 + react) * liquid_mask, 0.0, 0.78);
	} else if (u_style > 3.5) {
		// 4: Putrid bubbling vitriol bog
		vec3 c0 = vec3(0.086, 0.353, 0.298);
		vec3 c1 = vec3(0.137, 0.565, 0.388);
		vec3 c2 = vec3(0.118, 0.737, 0.451);
		vec3 c3 = vec3(0.569, 0.859, 0.412);
		vec3 c4 = vec3(0.804, 0.875, 0.424);
		fluid = mix(c1, c2, surface);
		fluid = mix(fluid, c3, step(0.54, surface) * 0.65 + micro_total * 0.85);
		fluid = mix(fluid, c4, micro2 * 0.9 + react);
		fluid = pal_pick(fluid, c0, c1, c2, c3, c4);
		overlay_a = clamp((0.42 + surface * 0.28 + micro_total * 0.36 + react) * liquid_mask, 0.0, 0.76);
	} else if (u_style > 2.5) {
		// 3: Foundry crackling voltaic trench arcs
		float tick = floor(u_time * 9.0 + u_seed * 11.0);
		float bolt = 1.0 - smoothstep(0.04, 0.14, abs(sin((p.x + p.y) * 5.0 + vnoise(p * 4.0 + tick) * 5.0)));
		vec3 c0 = vec3(0.243, 0.208, 0.275);
		vec3 c1 = vec3(0.804, 0.408, 0.239);
		vec3 c2 = vec3(0.969, 0.588, 0.090);
		vec3 c3 = vec3(0.976, 0.761, 0.169);
		vec3 c4 = vec3(0.984, 1.000, 0.525);
		fluid = mix(c1, c2, surface);
		fluid = mix(fluid, c3, bolt * 0.8 + micro_total * 0.7);
		fluid = mix(fluid, c4, bolt * step(0.5, pulse) * 0.9 + react);
		fluid = pal_pick(fluid, c0, c1, c2, c3, c4);
		overlay_a = clamp((0.36 + bolt * 0.48 + micro_total * 0.32 + react) * liquid_mask, 0.0, 0.82);
	} else if (u_style > 1.5) {
		// 2: Glacial pulsing cryo crevasse + frost glint (Resurrect 64 frost ramp)
		vec3 deep_cyan = vec3(0.196, 0.200, 0.325); // #323353
		vec3 dusk = vec3(0.282, 0.290, 0.467);      // #484a77
		vec3 mid_blue = vec3(0.302, 0.608, 0.902);  // #4d9be6
		vec3 bright_cyan = vec3(0.561, 0.827, 1.000); // #8fd3ff
		vec3 hot_glint = vec3(0.561, 0.973, 0.886);   // #8ff8e2
		float shard = step(0.66, 1.0 - abs(surface - 0.5) * 3.6);
		fluid = mix(deep_cyan, mid_blue, clamp(surface * 0.80 + pulse * 0.20, 0.0, 1.0));
		fluid = mix(fluid, bright_cyan, clamp(shard * 0.65 + micro_total * 0.70 + react, 0.0, 1.0));
		fluid = mix(fluid, hot_glint, clamp(micro2 * 0.85 + shard * micro1 * 0.65 + react * 0.5, 0.0, 1.0));
		fluid = pal_pick(fluid, deep_cyan, dusk, mid_blue, bright_cyan, hot_glint);
		overlay_a = clamp((0.38 + surface * 0.26 + shard * 0.16 + micro_total * 0.32 + react) * liquid_mask, 0.0, 0.72);
	} else if (u_style > 0.5) {
		// 1: Rime caustic brine pool
		vec3 moss = vec3(0.086, 0.353, 0.298);
		vec3 deep_green = vec3(0.137, 0.565, 0.388);
		vec3 caustic_green = vec3(0.118, 0.737, 0.451);
		vec3 neon_acid = vec3(0.569, 0.859, 0.412);
		vec3 acid_spec = vec3(0.804, 0.875, 0.424);
		fluid = mix(deep_green, caustic_green, surface);
		fluid = mix(fluid, neon_acid, micro_total * 0.92 + react);
		fluid = pal_pick(fluid, moss, deep_green, caustic_green, neon_acid, acid_spec);
		overlay_a = clamp((0.42 + surface * 0.30 + micro_total * 0.35 + react) * liquid_mask, 0.0, 0.76);
	} else {
		// 0: Cinder churning lava fissure
		vec3 crust = vec3(0.180, 0.094, 0.082);
		vec3 deep_magma = vec3(0.620, 0.157, 0.208);
		vec3 magma_deep = vec3(0.918, 0.310, 0.212);
		vec3 lava_ember = vec3(0.969, 0.588, 0.090);
		vec3 lava_glint = vec3(0.976, 0.761, 0.169);
		fluid = mix(crust, magma_deep, surface);
		fluid = mix(fluid, deep_magma, (1.0 - surface) * 0.35);
		fluid = mix(fluid, lava_ember, step(0.45, surface) * 0.70);
		fluid = mix(fluid, lava_glint, micro_total * 0.90 + react);
		fluid = pal_pick(fluid, crust, deep_magma, magma_deep, lava_ember, lava_glint);
		overlay_a = clamp((0.42 + surface * 0.32 + micro_total * 0.36 + react) * liquid_mask, 0.0, 0.78);
	}
	col = mix(col, fluid, overlay_a);
}

void fragment() {
	const float GRID = 64.0;
	vec2 uv = (floor(UV * GRID) + 0.5) / GRID;
	vec2 p = (uv - 0.5) * 2.0;
	float r = length(p);
	float dither = bayer4(uv * GRID + vec2(u_seed * 5.0, u_seed * 3.0));
	vec3 col = vec3(0.0);
	float alpha = 0.0;

	if (u_has_tex > 0.5) {
		// Subtle interior ripple displacement for lively pools
		vec2 sample_uv = uv;
		if (u_reduce < 0.5 && r < 0.72) {
			float rip = sin(u_time * 2.8 + uv.y * 18.0 + u_seed * 5.0) * (1.0 - r / 0.72) * 0.012;
			sample_uv = (floor((uv + vec2(rip, -rip * 0.6)) * GRID) + 0.5) / GRID;
		}
		vec4 spr = texture(TEXTURE, sample_uv);
		if (spr.a >= 0.02) {
			float brightness = max(spr.r, max(spr.g, spr.b));
			float min_c = min(spr.r, min(spr.g, spr.b));
			float chroma = brightness - min_c;
			float is_dark_rock = step(brightness, 76.0 / 255.0);
			float inner = mix(0.68, 0.56, is_dark_rock);
			float outer = 0.98;
			float edge_fade = 1.0;
			if (r > inner) {
				float t = clamp((r - inner) / max(0.01, outer - inner), 0.0, 1.0);
				edge_fade = 1.0 - t * t * (3.0 - 2.0 * t);
			}
			alpha = spr.a * edge_fade * clamp(u_fade, 0.0, 1.0);
			float rim = smoothstep(0.04, 0.40, alpha);
			alpha *= step(dither * 0.58, rim);
			col = spr.rgb;

			// Detect glowing/liquid interior via chroma + brightness inside crater (works across all 7 biome palettes)
			float center_bias = 1.0 - smoothstep(0.48, 0.84, r);
			float liquid_mask = smoothstep(0.14, 0.36, chroma) * smoothstep(0.24, 0.45, brightness) * center_bias;
			liquid_mask *= step(0.2, spr.a);
			fluid_overlay(p, liquid_mask, col);
		}
	} else {
		float edge_noise = fbm(p * 2.4 + vec2(u_seed * 2.1, -u_seed));
		float pool_r = 0.82 + (edge_noise - 0.5) * 0.28;
		float mask = smoothstep(pool_r, pool_r - 0.26, r);
		float rim = smoothstep(0.04, 0.42, mask);
		float keep = step(dither * 0.62, rim);
		if (mask >= 0.03 && keep >= 0.5) {
			col = vec3(0.180, 0.094, 0.082);
			fluid_overlay(p, mask, col);
			alpha = clamp(u_fade, 0.0, 1.0) * mix(0.28, 1.0, smoothstep(0.12, 0.62, mask));
		}
	}
	COLOR = vec4(col, alpha);
}
