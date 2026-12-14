// 全屏后处理：暗角 + 极慢呼吸 + 逐帧颗粒
// 用法：CanvasLayer > ColorRect(全屏, mouse_filter=ignore) + 本 shader
// 不依赖任何贴图，纯数学，便于统一四个场景的恐怖质感。
shader_type canvas_item;
render_mode unshaded;

// 暗角：中心保留可读区域，四周压黑
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.78;
uniform float vignette_inner : hint_range(0.0, 1.2) = 0.34;
// 呼吸：极慢的整体明暗起伏，制造"房间在喘气"的错觉
uniform float pulse_speed : hint_range(0.0, 2.0) = 0.12;
uniform float pulse_amount : hint_range(0.0, 0.3) = 0.06;
// 颗粒：逐帧变化的细噪点，压掉纯色大色块的塑料感
uniform float grain_amount : hint_range(0.0, 0.2) = 0.05;
uniform float grain_scale : hint_range(0.25, 4.0) = 1.0;
uniform float grain_fps : hint_range(6.0, 60.0) = 24.0;

float hash(vec2 p) {
	p = fract(p * vec2(443.8975, 441.4237));
	p += dot(p, p + 19.19);
	return fract((p.x + p.y) * p.x);
}

void fragment() {
	vec2 uv = UV;

	vec2 centered = uv - vec2(0.5);
	float d = length(centered * vec2(1.0, 1.15)) * 1.45;
	float v = smoothstep(vignette_inner, 1.05, d) * vignette_strength;

	float breathe = sin(TIME * pulse_speed * 6.2831853) * 0.5 + 0.5;
	v += breathe * pulse_amount * smoothstep(0.1, 1.0, d);

	float frame = floor(TIME * grain_fps);
	float n = hash(floor(uv * vec2(640.0, 360.0) / grain_scale) + vec2(frame, frame * 1.7));
	v += (n - 0.5) * grain_amount;

	COLOR = vec4(0.0, 0.0, 0.0, clamp(v, 0.0, 1.0));
}
