shader_type canvas_item;
render_mode blend_premul_alpha, unshaded;

uniform vec4 u_rune_dim : source_color = vec4(0.50, 0.08, 0.02, 1.0);
uniform vec4 u_rune_hot : source_color = vec4(0.96, 0.56, 0.14, 1.0);
uniform float u_use_chroma : hint_range(0.0, 1.0) = 0.0;
uniform float u_rotate_speed = 0.087;

void fragment() {
	vec2 rot_uv = UV;
	if (abs(u_rotate_speed) > 0.0001) {
		vec2 center = vec2(0.5);
		vec2 d = UV - center;
		float angle = TIME * u_rotate_speed;
		float ca = cos(angle);
		float sa = sin(angle);
		rot_uv = vec2(d.x * ca - d.y * sa, d.x * sa + d.y * ca) + center;
	}
	vec4 out_col = vec4(0.0);
	if (rot_uv.x >= 0.0 && rot_uv.x <= 1.0 && rot_uv.y >= 0.0 && rot_uv.y <= 1.0) {
		vec4 base = texture(TEXTURE, rot_uv);
		if (base.a >= 0.03) {
			float self_emissive = 0.0;
			if (base.a >= 0.05) {
				if (u_use_chroma > 0.5) {
					float max_c = max(base.r, max(base.g, base.b));
					float min_c = min(base.r, min(base.g, base.b));
					float chroma = max_c - min_c;
					float lum_boost = smoothstep(0.68, 0.96, max_c) * 0.45;
					self_emissive = clamp(smoothstep(0.16, 0.46, chroma + lum_boost), 0.0, 1.0) * base.a;
				} else {
					float warmth = max(base.r - base.b * 0.85, 0.0);
					self_emissive = smoothstep(0.28, 0.68, warmth) * base.a;
				}
			}
			float wave = sin(TIME * 1.2);
			float blink = smoothstep(-0.4, 0.85, wave);
			float pulse = 0.12 + 0.88 * blink;
			vec3 rune_color = mix(u_rune_dim.rgb, u_rune_hot.rgb, pulse);
			vec3 dark_stone = (u_use_chroma > 0.5) ? (base.rgb * 0.72) : vec3(base.r * 0.72, base.g * 0.62, base.b * 0.68);
			vec3 final_rgb = mix(dark_stone, rune_color, self_emissive);
			final_rgb = clamp(final_rgb * base.a, vec3(0.0), vec3(base.a));
			out_col = vec4(final_rgb, base.a);
		}
	}
	COLOR = out_col;
}
