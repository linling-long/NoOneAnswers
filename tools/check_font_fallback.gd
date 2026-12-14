extends SceneTree
## 验证 HintLabel（JetBrainsMono）中文 fallback 渲染是否出豆腐块

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var canvas := CanvasLayer.new()
	root.add_child(canvas)

	var hint := Label.new()
	hint.theme_type_variation = &"HintLabel"
	hint.position = Vector2(60, 60)
	hint.text = "E - 继续  [SHIFT] 查看日志  ESC 关闭"
	canvas.add_child(hint)

	var notice := Label.new()
	notice.theme_type_variation = &"NoticeLabel"
	notice.position = Vector2(60, 120)
	notice.text = "电话正在响铃……靠近电话并按 E 接听"
	canvas.add_child(notice)

	var mono := Label.new()
	mono.theme_type_variation = &"MonoLabel"
	mono.position = Vector2(60, 180)
	mono.text = "CAM 04 // SIGNAL LOST 03:17"
	canvas.add_child(mono)

	await process_frame
	await wait_ms(300)

	var img := root.get_viewport().get_texture().get_image()
	img.save_png("E:/Godot/p133_tmp/font-fallback-test.png")
	print("saved font-fallback-test.png")
	quit(0)


func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await process_frame
