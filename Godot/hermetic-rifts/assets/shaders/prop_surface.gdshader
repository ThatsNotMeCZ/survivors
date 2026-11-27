shader_type canvas_item;
render_mode unshaded, blend_mix;

#include "palette_utils.gdshaderinc"

uniform float u_time = 0.0;
uniform float u_seed = 1.0;
// 0 = rune_glow (gentle emissive pulse on runes/crystals/flask), 1 = lava_flow (flowing molten glow along warm veins)
uniform float u_mode : hint_range(0.0, 1.0) = 0.0;
uniform vec4 u_glow_color : source_color = vec4(0.976, 0.761, 0.169, 1.0);
uniform float u_reduce : hint_range(0.0, 1.0) = 0.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	if (base.a < 0.05) {
		COLOR = vec4(0.0);
	} else {
		float max_c = max(base.r, max(base.g, base.b));
		float min_c = min(base.r, min(base.g, base.b));
		float chroma = max_c - min_c;
		float mask = 0.0;

		if (u_mode > 0.5) {
			// Detect warm molten lava / gold / hearth pixels only (leave dark stone untouched)
			float warmth = max(base.r - base.b * 1.05, 0.0);
			mask = smoothstep(0.20, 0.44, warmth) * smoothstep(0.32, 0.58, base.r);
		} else {
			// Detect saturated glowing runes / crystals / flasks / plasma pixels
			mask = smoothstep(0.22, 0.46, chroma) * smoothstep(0.34, 0.60, max_c);
		}

		vec3 col = base.rgb;
		if (mask > 0.02 && u_reduce < 0.5) {
			if (u_mode > 0.5) {
				// Flowing molten lava wave moving slowly downward along veins
				float flow = sin(UV.y * 16.0 - u_time * 2.4 + UV.x * 5.0 + u_seed * 3.1);
				float flow2 = sin(UV.y * 28.0 - u_time * 3.7 - UV.x * 7.0 + u_seed * 1.7);
				float wave = 0.5 + 0.5 * (flow * 0.65 + flow2 * 0.35);
				float boost = step(0.42, wave) * 0.32 + step(0.76, wave) * 0.28;
				col = mix(base.rgb * 0.88, mix(base.rgb, u_glow_color.rgb, 0.55) * 1.25, clamp(wave * 0.55 + boost, 0.0, 1.0) * mask);
			} else {
				// Gentle rhythmic rune/crystal glow pulse
				float pulse = 0.5 + 0.5 * sin(u_time * 2.4 + u_seed * 4.3 + UV.y * 4.0);
				float step_p = floor(pulse * 3.0 + 0.5) / 3.0;
				col = mix(base.rgb * 0.92, mix(base.rgb, u_glow_color.rgb, 0.42) * 1.22, step_p * mask);
			}
			col = lut_sample(col, u_lut_tex);
		}
		COLOR = vec4(col, base.a) * v_modulate;
	}
}
