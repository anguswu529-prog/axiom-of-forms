shader_type canvas_item;
// 第參章《鏡花水月》與第柒章《水落石出》實時水域著色器：漸層湖心、流動焦散、月華銀波與可切換自然融霧溪緣

uniform vec4 water_top : source_color = vec4(0.557, 0.667, 0.725, 1.0);
uniform vec4 water_deep : source_color = vec4(0.365, 0.482, 0.569, 1.0);
uniform vec4 caustic_tint : source_color = vec4(0.95, 0.98, 0.97, 1.0);
uniform vec4 gold_tint : source_color = vec4(0.95, 0.85, 0.64, 1.0);
uniform float time_sec = 0.0;
uniform float axis_vertical = 0.0;
uniform float show_axis_glow = 1.0;
uniform float soft_edges = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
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
		p = p * 2.03 + vec2(4.1, 1.9);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	// 深淺湖心徑向＋縱向過渡
	vec3 col = mix(water_top.rgb, water_deep.rgb, smoothstep(0.0, 1.0, uv.y * 0.78 + length(uv - 0.5) * 0.35));

	// 雙層流體水波焦散（Caustics）
	float w1 = fbm(vec2(uv.x * 11.0 + time_sec * 0.16, uv.y * 7.5 - time_sec * 0.09));
	float w2 = fbm(vec2(uv.x * 8.5 - time_sec * 0.12 + w1 * 0.8, uv.y * 12.0 + time_sec * 0.14));
	float caustic = pow(clamp(1.0 - abs(w1 - w2) * 3.8, 0.0001, 1.0), 3.0);
	col = mix(col, caustic_tint.rgb, caustic * 0.24);

	// 細緻橫向月華絲光波紋
	float ripple = sin(uv.y * 92.0 + w1 * 8.0 - time_sec * 1.1) * 0.5 + 0.5;
	float glint = smoothstep(0.84, 0.99, ripple) * smoothstep(0.45, 0.85, w2);
	col += caustic_tint.rgb * glint * 0.18;

	// 沿目前鏡軸散發柔和鎏金月影輝光（第柒章河潮停用此軸光）
	float dist_axis = mix(abs(uv.y - 0.5), abs(uv.x - 0.5), axis_vertical);
	float axis_glow = exp(-dist_axis * 18.0) * show_axis_glow;
	col = mix(col, gold_tint.rgb, axis_glow * 0.20);

	float edge_x = min(uv.x, 1.0 - uv.x);
	float edge_y = min(uv.y, 1.0 - uv.y);
	// 有機波紋羽化邊緣，自然融散入雲霧山谷，消除 90 度硬框感
	float wobble = (w1 - 0.5) * 0.038 + (w2 - 0.5) * 0.022;
	float fx = smoothstep(0.0, 0.11, edge_x + wobble);
	float fy = smoothstep(0.0, 0.10, edge_y + wobble);
	float alpha = clamp(fx * fy, 0.0, 1.0);

	COLOR = vec4(clamp(col, 0.0, 1.0), alpha);
}
