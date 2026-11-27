shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
uniform float u_time = 0.0;
uniform vec2 u_quad_px = vec2(72.0, 72.0);
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 q_uv = quantize_uv(UV, u_quad_px);
	vec2 p = (q_uv - vec2(0.5)) * u_quad_px;
	float r = length(p);
	float outer_r = max(4.0, min(u_quad_px.x, u_quad_px.y) * 0.5 - 2.0);
	float inner_r = outer_r * (1.0 - clamp(u_progress, 0.0, 1.0));

	bool on_outer = abs(r - outer_r) <= 1.1;
	bool on_inner = abs(r - inner_r) <= 1.1;
	bool in_disc = r < outer_r;

	if (!in_disc && !on_outer) {
		COLOR = vec4(0.0);
	} else {
		bool final_flash = u_progress >= 0.823 && mod(floor(u_time * 24.0), 2.0) < 0.5;
		vec3 c_cyan = vec3(0.369, 0.784, 0.831);
		vec3 c_bright = vec3(0.467, 1.0, 1.0);
		vec3 c_gold = vec3(0.961, 0.843, 0.431);
		vec3 c_white = vec3(1.0, 1.0, 1.0);

		vec4 outc = vec4(0.0);
		if (on_outer) {
			vec3 col = final_flash ? c_white : c_cyan;
			outc = vec4(lut_sample(col, u_lut_tex), 0.92);
		} else if (on_inner) {
			vec3 col = final_flash ? c_gold : c_bright;
			outc = vec4(lut_sample(col, u_lut_tex), 0.96);
		} else {
			float dither = px_bayer4(floor(q_uv * u_quad_px));
			float fill_alpha = mix(0.10, 0.24, u_progress);
			if (u_reduce < 0.5 && dither < fill_alpha) {
				vec3 fill_col = final_flash ? c_gold : c_cyan;
				outc = vec4(lut_sample(fill_col, u_lut_tex), 0.28);
			}
		}
		COLOR = outc;
	}
}
