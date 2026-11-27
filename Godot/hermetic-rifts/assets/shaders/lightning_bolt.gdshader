shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_progress : hint_range(0.0, 1.0) = 0.0;
uniform float u_seed = 1.0;
uniform vec2 u_quad_px = vec2(128.0, 24.0);
uniform vec3 u_color : source_color = vec3(0.369, 0.784, 0.831);
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 q_uv = quantize_uv(UV, u_quad_px);
	float step_seed = u_seed + floor(clamp(u_progress, 0.0, 0.99) * 3.0) * 17.3;
	float envelope = sin(clamp(q_uv.x, 0.0, 1.0) * 3.14159265);
	float jag = (px_vnoise(vec2(q_uv.x * 10.0 + step_seed, step_seed * 0.7)) - 0.5) * 0.55;
	float jag_fine = (px_hash21(vec2(floor(q_uv.x * u_quad_px.x * 0.25), step_seed)) - 0.5) * 0.16;
	float cy = 0.5 + (jag + jag_fine) * envelope;
	float dy_px = abs(q_uv.y - cy) * u_quad_px.y;

	float fade = 1.0 - smoothstep(0.55, 1.0, u_progress);
	if (dy_px <= 1.15) {
		COLOR = vec4(lut_sample(vec3(1.0), u_lut_tex), fade);
	} else if (dy_px <= 2.35 && u_reduce < 0.5) {
		COLOR = vec4(lut_sample(u_color, u_lut_tex), fade * 0.92);
	} else {
		COLOR = vec4(0.0);
	}
}
