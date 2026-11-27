shader_type canvas_item;
render_mode unshaded;

#include "palette_utils.gdshaderinc"

uniform float u_hover : hint_range(0.0, 1.0) = 0.0;
uniform float u_pressed : hint_range(0.0, 1.0) = 0.0;
uniform float u_reduce_vfx : hint_range(0.0, 1.0) = 0.0;
uniform vec2 u_size = vec2(236.0, 64.0);

float bubble_field(vec2 p, float t, float scale, float speed, float seed) {
	vec2 gp = p * scale;
	gp.y += t * speed;
	vec2 id = floor(gp);
	vec2 f = fract(gp) - 0.5;
	float best = 0.0;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			vec2 cell = id + vec2(float(dx), float(dy));
			float h1 = px_hash21(cell + vec2(seed, seed * 1.7));
			float h2 = px_hash21(cell * 2.3 + vec2(seed * 3.1, 9.7));
			float h3 = px_hash21(cell * 4.1 + vec2(17.3, seed * 5.3));
			if (h1 < 0.42) {
				continue;
			}
			float wobble_x = sin(t * (1.2 + h2) + h3 * TAU) * 0.14;
			vec2 off = vec2(h2 - 0.5 + wobble_x, h3 - 0.5) * 0.65;
			vec2 d = (f - vec2(float(dx), float(dy))) - off;
			float phase = fract(t * (0.32 + h1 * 0.25) + h3);
			// Bubble swells then pops cleanly
			float life = smoothstep(0.0, 0.35, phase) * (1.0 - smoothstep(0.82, 1.0, phase));
			float rad = mix(0.14, 0.44, h1) * life;
			float dist = length(d);
			if (dist < rad) {
				float norm = clamp(1.0 - dist / max(rad, 0.001), 0.0, 1.0);
				// Crisp rim-to-core ramp + tiny upper-left specular highlight
				float spec = step(length(d - vec2(-rad * 0.28, -rad * 0.28)), rad * 0.24);
				float val = max(smoothstep(0.0, 0.7, norm) * 0.85, spec);
				best = max(best, val * (0.75 + 0.25 * life));
			}
		}
	}
	return best;
}

void fragment() {
	vec2 safe_size = max(u_size, vec2(32.0, 16.0));
	// Quantize to ~2px pixel-art grid in control space
	vec2 grid = max(floor(safe_size * 0.5), vec2(16.0, 8.0));
	vec2 uv = quantize_uv(UV, grid);
	vec2 p = (uv * safe_size) / 32.0;

	float t = (u_reduce_vfx > 0.5) ? 1.25 : TIME;
	float speed_mul = mix(1.0, 1.65, u_hover) + u_pressed * 0.5;
	float flow_t = t * speed_mul;

	// Underlying slow churning magma convection
	float n1 = px_vnoise(p * 1.4 + vec2(0.0, flow_t * 0.45));
	float n2 = px_vnoise(p * 2.9 - vec2(flow_t * 0.2, -flow_t * 0.7));
	float magma = clamp(n1 * 0.6 + n2 * 0.4, 0.0, 1.0);

	// Edge dark crust vignette so text in center pops against rich molten interior
	vec2 edge = abs(uv - 0.5) * 2.0;
	float vignette = clamp(1.0 - pow(max(edge.x, edge.y), 3.0) * 0.55, 0.25, 1.0);

	// Two layers of pixel-art rising lava bubbles
	float b_large = bubble_field(p, flow_t, 1.25, 0.55, 3.1);
	float b_small = bubble_field(p + vec2(3.7, 1.9), flow_t, 2.15, 0.85, 11.7);
	float bubbles = clamp(max(b_large, b_small * 0.88), 0.0, 1.0);

	float heat = clamp(
		magma * 0.42 * vignette
		+ bubbles * mix(0.68, 0.88, u_hover)
		+ u_hover * 0.14
		+ u_pressed * 0.26,
		0.0,
		1.0
	);

	// Resurrect 64 magma/lava palette ramp
	vec3 c_crust = vec3(0.180, 0.133, 0.184); // #2e222f deep obsidian
	vec3 c_deep  = vec3(0.431, 0.153, 0.153); // #6e2727
	vec3 c_red   = vec3(0.702, 0.220, 0.192); // #b33831
	vec3 c_mid   = vec3(0.918, 0.310, 0.212); // #ea4f36
	vec3 c_hot   = vec3(0.969, 0.588, 0.090); // #f79617
	vec3 c_core  = vec3(0.976, 0.761, 0.169); // #f9c22b

	vec3 col = mix(c_crust, c_deep, smoothstep(0.05, 0.26, heat));
	col = mix(col, c_red, smoothstep(0.26, 0.46, heat));
	col = mix(col, c_mid, smoothstep(0.46, 0.66, heat));
	col = mix(col, c_hot, smoothstep(0.66, 0.84, heat));
	col = mix(col, c_core, smoothstep(0.84, 1.0, heat));
	col = lut_sample(col, u_lut_tex);

	COLOR = vec4(col, 1.0);
}
