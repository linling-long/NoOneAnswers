shader_type canvas_item;
// 监控画面 CRT 效果：只作用于 SubViewportContainer（监控格）本身，
// 不作用于 CanvasLayer 或游戏视口，因此 HUD、时间码、录像灯、交互提示完全不受影响。
//
// 线索优先级：所有强度都压在"能看出是模拟信号"这一档，不牺牲人影/多余物体/时间码的可辨认度。

uniform bool crt_enabled = true;

// 扫描线
uniform float scanline_strength : hint_range(0.0, 0.5) = 0.14;
uniform float scanline_count : hint_range(40.0, 400.0) = 190.0;

// 噪点：低强度、每帧变化，不做全屏随机闪白
uniform float noise_strength : hint_range(0.0, 0.2) = 0.045;
uniform float noise_scale : hint_range(0.5, 4.0) = 1.0;

// 色偏：RGB 水平分离，位移只有 1~2 像素量级
uniform float chroma_offset : hint_range(0.0, 0.006) = 0.0011;
uniform vec4 tint : source_color = vec4(0.93, 1.0, 0.96, 1.0);

// 暗角：只压边缘，中心保持原亮度
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.30;
uniform float vignette_inner : hint_range(0.1, 0.95) = 0.62;

// 极轻微的整体呼吸，避免画面"死板"，同时不会让人误判异常
uniform float flicker_amount : hint_range(0.0, 0.08) = 0.012;
uniform float brightness : hint_range(0.8, 1.4) = 1.05;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = UV;

	if (!crt_enabled) {
		COLOR = texture(TEXTURE, uv);
	} else {
		// 色偏：红蓝各偏一点点，绿色保持原位
		vec3 c;
		c.r = texture(TEXTURE, uv + vec2(chroma_offset, 0.0)).r;
		c.g = texture(TEXTURE, uv).g;
		c.b = texture(TEXTURE, uv - vec2(chroma_offset, 0.0)).b;

		// 扫描线：横向暗带，频率可调
		float line = 0.5 + 0.5 * sin(uv.y * scanline_count * 6.2831853);
		c *= 1.0 - scanline_strength * line;

		// 噪点：以 UV 加时间为种子的简单哈希，不做纹理采样
		float n = hash12(floor(uv * vec2(640.0, 360.0) * noise_scale) + vec2(TIME * 53.0, TIME * 31.0));
		c += (n - 0.5) * noise_strength;

		// 极轻微亮度呼吸
		c *= brightness * (1.0 - flicker_amount * (0.5 + 0.5 * sin(TIME * 7.0)));

		// 冷绿色偏
		c *= tint.rgb;

		// 暗角：中心不动，只在边缘压暗
		vec2 d = uv - 0.5;
		float edge = smoothstep(vignette_inner, 0.92, length(d) * 1.38);
		c *= 1.0 - vignette_strength * edge;

		COLOR = vec4(c, 1.0);
	}
}
