extends SceneTree
## 生成 theme/main.theme —— 唯一的视觉样式来源。
## 用脚本生成而不是手写 .tres，保证格式与类型变体注册一定合法。
## godot --headless --path . --script res://tools/make_theme.gd

const NOTO := "res://assets/fonts/NotoSansSC-Variable.ttf"
const MONO := "res://assets/fonts/JetBrainsMono-Regular.ttf"
const OUT_PATH := "res://theme/main.tres"


func _initialize() -> void:
	var sans: FontFile = load(NOTO)
	var mono: FontFile = load(MONO)
	if sans == null or mono == null:
		push_error("字体没有导入：先跑一次 --headless --import")
		quit(1)
		return

	# 中文字形缺失时回退到等宽，避免出现豆腐块
	sans.fallbacks = [mono]

	var theme := Theme.new()
	theme.default_font = sans
	theme.default_font_size = 18

	# ---- 正文：Label / RichTextLabel ----
	theme.set_font("Label", "font", sans)
	theme.set_font_size("Label", "font_size", 18)
	theme.set_color("font_color", "Label", Color(0.86, 0.89, 0.93))
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.55))
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)

	theme.set_font("RichTextLabel", "normal_font", sans)
	theme.set_font("RichTextLabel", "bold_font", sans)
	theme.set_font("RichTextLabel", "italics_font", sans)
	theme.set_font("RichTextLabel", "mono_font", mono)
	theme.set_font_size("RichTextLabel", "normal_font_size", 18)
	theme.set_font_size("RichTextLabel", "bold_font_size", 18)
	theme.set_font_size("RichTextLabel", "italics_font_size", 18)
	theme.set_font_size("RichTextLabel", "mono_font_size", 16)
	theme.set_color("default_color", "RichTextLabel", Color(0.86, 0.89, 0.93))

	# ---- 按钮 ----
	theme.set_font("Button", "font", sans)
	theme.set_font_size("Button", "font_size", 20)
	theme.set_color("font_color", "Button", Color(0.9, 0.92, 0.95))
	theme.set_color("font_hover_color", "Button", Color(1, 0.86, 0.5))
	theme.set_color("font_pressed_color", "Button", Color(0.98, 0.78, 0.36))
	theme.set_color("font_disabled_color", "Button", Color(0.5, 0.52, 0.56))

	# ---- 类型变体：技术界面用等宽，交互提示用琥珀色 ----
	# 监控时间码 / 人数 / 状态 / 编号等
	theme.set_type_variation("MonoLabel", "Label")
	theme.set_font("MonoLabel", "font", mono)
	theme.set_font_size("MonoLabel", "font_size", 15)
	theme.set_color("font_color", "MonoLabel", Color(0.66, 0.86, 0.78))

	# 终端 / 报告 / 名单这类整块等宽正文
	theme.set_type_variation("MonoRich", "RichTextLabel")
	theme.set_font("MonoRich", "normal_font", mono)
	theme.set_font("MonoRich", "bold_font", mono)
	theme.set_font("MonoRich", "italics_font", mono)
	theme.set_font_size("MonoRich", "normal_font_size", 16)
	theme.set_font_size("MonoRich", "bold_font_size", 16)
	theme.set_font_size("MonoRich", "italics_font_size", 16)
	theme.set_color("default_color", "MonoRich", Color(0.72, 0.86, 0.8))

	# 交互提示（PRESS E / E-RETURN）
	theme.set_type_variation("HintLabel", "Label")
	theme.set_font("HintLabel", "font", mono)
	theme.set_font_size("HintLabel", "font_size", 14)
	theme.set_color("font_color", "HintLabel", Color(0.98, 0.78, 0.36))
	theme.set_color("font_outline_color", "HintLabel", Color(0.05, 0.04, 0.02, 0.9))
	theme.set_constant("outline_size", "HintLabel", 3)

	# 需要一眼看到的提示（电话在响 / 门外有人）
	theme.set_type_variation("NoticeLabel", "Label")
	theme.set_font("NoticeLabel", "font", sans)
	theme.set_font_size("NoticeLabel", "font_size", 20)
	theme.set_color("font_color", "NoticeLabel", Color(1, 0.84, 0.45))
	theme.set_color("font_outline_color", "NoticeLabel", Color(0.06, 0.05, 0.03, 0.95))
	theme.set_constant("outline_size", "NoticeLabel", 4)

	DirAccess.make_dir_recursive_absolute("res://theme")

	var err := ResourceSaver.save(theme, OUT_PATH)
	if err != OK:
		push_error("保存 Theme 失败：%d" % err)
		quit(1)
		return

	print("theme saved -> ", OUT_PATH)
	quit(0)
