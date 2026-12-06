shader_type canvas_item;
// 畫意青綠山水粉彩天幕：多倍頻嶺脊 fBM 疊嶂遠山、山腰雲嵐帶、三段大氣漸層、暖陽體積光與宣紙肌理

uniform vec4 sky_top : source_color = vec4(0.494, 0.627, 0.667, 1.0);
uniform vec4 sky_mid : source_color = vec4(0.749, 0.827, 0.827, 1.0);
uniform vec4 sky_bottom : source_color = vec4(0.937, 0.925, 0.890, 1.0);
uniform vec4 sun_tint : source_color = vec4(1.0, 0.902, 0.741, 1.0);
uniform float time_sec = 0.0;
uniform float cam_y = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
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

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.54;
	for (int i = 0; i < 3; i++) {
		v += a * noise(p);
		p = p * 2.05 + vec2(2.3, 6.7);
		a *= 0.5;
	}
	return v;
}

// 東方青綠山水峰巒高度函數（多倍頻嶺脊折線，杜絕單調正弦波）
float shanshui_ridge(float x, float seed) {
	float n1 = 1.0 - abs(noise(vec2(x * 2.4 + seed, seed)) * 2.0 - 1.0);
	float n2 = 1.0 - abs(noise(vec2(x * 5.6 - seed * 1.7, seed + 3.1)) * 2.0 - 1.0);
	float n3 = 1.0 - abs(noise(vec2(x * 11.8 + seed * 2.3, seed + 7.4)) * 2.0 - 1.0);
	return pow(max(n1, 0.0001), 1.35) * 0.58 + pow(max(n2, 0.0001), 1.5) * 0.28 + n3 * 0.14;
}

void fragment() {
	vec2 uv = UV;
	float py = cam_y * 0.00022;

	// 1. 三段細膩水彩大氣漸層
	vec3 col = mix(sky_top.rgb, sky_mid.rgb, smoothstep(0.0, 0.54, uv.y));
	col = mix(col, sky_bottom.rgb, smoothstep(0.42, 0.98, uv.y));

	// 2. 左上高空溫潤日暈與柔和散射天光
	vec2 sun_pos = vec2(0.22, 0.16);
	vec2 sd = (uv - sun_pos) * vec2(1.42, 1.0);
	float sun_core = exp(-dot(sd, sd) * 28.0);
	float sun_halo = exp(-dot(sd, sd) * 2.7);
	col = mix(col, sun_tint.rgb, sun_halo * 0.36);
	col += sun_tint.rgb * sun_core * 0.24;

	// 3. 高空淡薄流雲
	float c1 = fbm(vec2(uv.x * 2.4 - time_sec * 0.010, uv.y * 3.0 + py * 0.35));
	float c2 = fbm(vec2(uv.x * 5.0 + time_sec * 0.006, uv.y * 4.5 + py * 0.7 + c1 * 0.4));
	float sky_clouds = smoothstep(0.38, 0.80, c1 * 0.62 + c2 * 0.38);
	col = mix(col, mix(sky_bottom.rgb, sun_tint.rgb, 0.28), sky_clouds * (1.0 - smoothstep(0.55, 0.95, uv.y)) * 0.28);

	// 4. 第一層遠山峰巒（遙嶺淡黛＋山腳嵐氣融散）
	float h1 = shanshui_ridge(uv.x + py * 0.15, 1.7);
	float y_peak1 = 0.61 - h1 * 0.19;
	float m1 = smoothstep(y_peak1 - 0.004, y_peak1 + 0.006, uv.y);
	float mist1 = 1.0 - smoothstep(y_peak1 + 0.08, 0.82, uv.y);
	vec3 m1_col = mix(sky_top.rgb * 0.80, sky_mid.rgb * 0.95, clamp((uv.y - y_peak1) * 4.5, 0.0, 1.0));
	// 山巔微受暖陽金邊
	float rim1 = smoothstep(0.012, 0.0, abs(uv.y - y_peak1)) * smoothstep(0.75, 0.05, uv.x);
	m1_col = mix(m1_col, sun_tint.rgb, rim1 * 0.24);
	col = mix(col, m1_col, m1 * mist1 * 0.40);

	// 5. 第二層中景青綠疊嶂（主峰雄渾起伏＋山腰橫嵐雲帶）
	float h2 = shanshui_ridge(uv.x * 1.15 - py * 0.22, 5.3);
	float y_peak2 = 0.72 - h2 * 0.18;
	float m2 = smoothstep(y_peak2 - 0.003, y_peak2 + 0.005, uv.y);
	float mist2 = 1.0 - smoothstep(y_peak2 + 0.09, 0.92, uv.y);
	vec3 m2_col = mix(sky_top.rgb * 0.66, sky_mid.rgb * 0.88, clamp((uv.y - y_peak2) * 5.2, 0.0, 1.0));
	float rim2 = smoothstep(0.010, 0.0, abs(uv.y - y_peak2)) * smoothstep(0.85, 0.05, uv.x);
	m2_col = mix(m2_col, sun_tint.rgb, rim2 * 0.26);
	col = mix(col, m2_col, m2 * mist2 * 0.44);

	// 6. 山腰柔綿水彩雲海帶（托起浮空庭院）
	float valley_mist = smoothstep(0.66, 0.94, uv.y) * (0.55 + 0.45 * c2);
	col = mix(col, mix(sky_bottom.rgb, sun_tint.rgb, 0.14), valley_mist * 0.52);

	// 7. 斜向體積暖陽日芒
	float ray_coord = uv.x * 1.12 - uv.y * 0.70;
	float ray_n = fbm(vec2(ray_coord * 5.8 - time_sec * 0.022, 2.1));
	float rays = smoothstep(0.45, 0.78, ray_n) * (1.0 - smoothstep(0.18, 0.94, uv.y)) * smoothstep(0.0, 0.22, uv.x);
	col += sun_tint.rgb * rays * 0.09;

	// 8. 柔美空間暗角（宣紙纖維肌理已收斂至 atmosphere_overlay 單層渲染，避免雙重雜訊疊加）
	float vig = smoothstep(0.54, 1.10, length((uv - 0.5) * vec2(1.18, 1.0)));
	col = mix(col, sky_top.rgb * 0.74, vig * 0.18);

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
