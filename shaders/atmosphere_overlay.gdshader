shader_type canvas_item;
// 全域畫意大氣與宣紙礦彩疊層：左上暖陽斜光、細膩宣紙纖維肌理、柔和空間暗角與破關晨曦泛光

uniform vec4 sun_tint : source_color = vec4(1.0, 0.92, 0.78, 1.0);
uniform float time_sec = 0.0;
uniform float celebration_glow = 0.0;
uniform sampler2D paper_lut : repeat_enable, filter_linear;
uniform float use_paper_lut = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(173.7, 291.3));
	p += dot(p, p + 19.19);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	vec2 uv = UV;

	// 1. 柔和斜向日芒光帶（由左上斜落至庭院中央）
	float diag = uv.x * 0.95 - uv.y * 0.65;
	float b1 = noise(vec2(diag * 7.5 - time_sec * 0.032, 0.8));
	float b2 = noise(vec2(diag * 14.0 + time_sec * 0.018, 2.4));
	float shafts = smoothstep(0.40, 0.84, b1 * 0.65 + b2 * 0.35);
	float falloff = (1.0 - smoothstep(0.04, 0.96, uv.y)) * (1.0 - smoothstep(0.16, 1.02, uv.x));
	float sun_alpha = shafts * falloff * (0.18 + celebration_glow * 0.14);

	// 2. 左上暖色晨光透染＋破關瞬間金色綻放
	vec2 sun_d = (uv - vec2(0.12, 0.08)) * vec2(1.15, 1.0);
	float corner_glow = exp(-dot(sun_d, sun_d) * 3.4);
	vec2 ctr_d = (uv - vec2(0.5, 0.44)) * vec2(1.1, 1.3);
	float burst_glow = exp(-dot(ctr_d, ctr_d) * 2.4) * celebration_glow * 0.22;
	sun_alpha += corner_glow * (0.125 + celebration_glow * 0.11) + burst_glow;

	// 3. 細膩宣紙纖維與礦彩微粒肌理（優先取樣啟動時預烘焙之 256x256 無縫宣紙 LUT，零每幀雜訊運算）
	float paper_tex;
	if (use_paper_lut > 0.5) {
		paper_tex = (texture(paper_lut, FRAGCOORD.xy / 256.0).r - 0.5) * 0.14;
	} else {
		vec2 px = uv * vec2(1280.0, 720.0);
		float fiber_h = noise(vec2(px.x * 0.035, px.y * 0.24));
		float fiber_v = noise(vec2(px.x * 0.22, px.y * 0.038));
		float fine_grain = hash21(floor(px * 0.5)) - 0.5;
		paper_tex = (fiber_h * 0.5 + fiber_v * 0.5 - 0.5) * 0.075 + fine_grain * 0.035;
	}

	// 4. 柔和墨韻暗角收斂（拉出前景焦點，令中央庭院與行者更聚焦）
	vec2 edge = (uv - vec2(0.5, 0.48)) * vec2(1.06, 1.12);
	float vig = smoothstep(0.40, 0.90, dot(edge, edge)) * 0.22 * (1.0 - celebration_glow * 0.65);

	vec3 warm_col = mix(sun_tint.rgb, vec3(1.0, 0.94, 0.78), celebration_glow * 0.5);
	vec3 paper_tint = mix(vec3(0.96, 0.93, 0.87), vec3(0.20, 0.25, 0.30), step(paper_tex, 0.0));
	float paper_a = abs(paper_tex) * 0.72;

	// 疊合日芒、宣紙肌理與柔和暗角：先以未裁切總權重正規化色相，再裁切透明度，杜絕破關金光過曝發白
	vec3 col = warm_col * sun_alpha + paper_tint * paper_a + vec3(0.08, 0.12, 0.17) * vig;
	float raw_a = sun_alpha + paper_a + vig;
	vec3 final_rgb = raw_a > 0.001 ? clamp(col / raw_a, 0.0, 1.0) : warm_col;
	COLOR = vec4(final_rgb, clamp(raw_a, 0.0, 0.42));
}
