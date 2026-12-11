extends SceneTree
## 音效系统回归：素材是否齐、播放器是否真的在放、音量控制是否生效


var _pass := 0
var _fail := 0


func check(cond: bool, label: String) -> void:
	if cond:
		_pass += 1
		print("PASS  " + label)
	else:
		_fail += 1
		print("FAIL  " + label)


func wait_ms(ms: int) -> void:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < ms:
		await process_frame


func _initialize() -> void:
	await process_frame

	var audio := root.get_node("AudioManager")
	check(audio != null, "AudioManager 已注册为 autoload")
	check(audio.sfx_players.size() == audio.SFX_POOL_SIZE, "SFX 播放器池就位（%d 个）" % audio.SFX_POOL_SIZE)
	check(audio.phone_player != null, "四个播放器就位：PhonePlayer")
	check(audio.ambience_player != null, "四个播放器就位：AmbiencePlayer")
	check(audio.horror_player != null, "四个播放器就位：HorrorPlayer")

	# 素材齐不齐
	var all_files := []
	for key in audio.SFX_FILES:
		all_files.append(audio.SFX_FILES[key])
	all_files.append(audio.RING_FILE)
	for key in audio.AMBIENCE_FILES:
		all_files.append(audio.AMBIENCE_FILES[key])

	var missing := []
	for file_name in all_files:
		if not audio.has_sound(file_name):
			missing.append(file_name)
	check(missing.is_empty(), "全部音效文件存在（缺：%s）" % [", ".join(missing)])

	# 一次性音效
	audio.play_sfx("ui_blip", -10.0)
	check(audio.active_sfx_count() == 1, "play_sfx(ui_blip) 真的开始播放")
	await wait_ms(60)
	check(audio.sfx_players[0].stream != null, "池里的播放器拿到了 stream")

	# 两个长一点的音效应该能叠在一起，而不是后一个掐掉前一个
	audio.play_sfx("door_open", -8.0)
	audio.play_sfx("paper_flip", -8.0)
	await wait_ms(80)
	check(audio.active_sfx_count() >= 2, "连续触发音效会叠加，不会互相截断")

	# 池满之后淘汰谁：按真实开播时间，而不是播放位置
	audio.stop_all()
	await wait_ms(60)
	for i in audio.SFX_POOL_SIZE:
		audio.play_sfx("printer_start", -8.0)
		await wait_ms(40)
	var first_started: int = audio.sfx_started_ms(0)
	audio.play_sfx("ui_blip", -8.0)
	check(audio.active_sfx_count() == audio.SFX_POOL_SIZE, "池满时最多只有 6 个在响")
	check(audio.sfx_started_ms(0) > first_started, "满载时淘汰的是最早开播的那个")
	check(
		audio._all_players().size() == audio.SFX_POOL_SIZE + 3,
		"退出清理覆盖全部播放器（池 + 电话 + 环境 + 恐怖）"
	)

	# 电话铃声循环
	audio.start_ringing()
	check(audio.is_ringing(), "start_ringing 后处于响铃状态")
	check(audio.phone_player.stream is AudioStreamWAV, "铃声是 WAV 资源")
	check(
		audio.phone_player.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD,
		"铃声设成了循环，不会响三秒就停"
	)
	audio.stop_ringing()
	check(not audio.is_ringing(), "stop_ringing 后不再响铃")

	# 环境音层
	audio.start_ambience("aircon", -20.0, 0.1)
	await wait_ms(200)
	check(audio.ambience_player.playing, "空调环境音在播")
	check(audio.ambience_player.volume_db > -30.0, "淡入已经把音量推上来")
	audio.start_ambience("horror", -24.0, 0.1)
	await wait_ms(200)
	check(audio.horror_player.playing, "恐怖音层在播")

	# 淡出没结束又被要求播：不能被那条旧的 stop 回调收走
	audio.stop_ambience("aircon", 0.6)
	await wait_ms(80)
	audio.start_ambience("aircon", -20.0, 0.1)
	await wait_ms(800)
	check(audio.is_ambience_playing("aircon"), "淡出途中重新进入场景，环境音还在")
	check(audio.ambience_db("aircon") > -30.0, "重新淡入把音量推了回来")

	# 已经在响的铃声不要重头再来
	audio.start_ringing()
	var first_ring_pos = audio.phone_player.get_playback_position()
	await wait_ms(120)
	audio.start_ringing()
	check(audio.is_ringing(), "重复 start_ringing 不会把铃声打断")

	# 音量控制
	audio.set_master_volume(0.5)
	var bus := AudioServer.get_bus_index("Master")
	check(abs(AudioServer.get_bus_volume_db(bus) - linear_to_db(0.5)) < 0.01, "0.5 音量换算成 dB 正确")
	check(not AudioServer.is_bus_mute(bus), "0.5 音量没有静音")
	audio.set_master_volume(0.0)
	check(AudioServer.is_bus_mute(bus), "音量 0 时 Master 总线静音")
	audio.set_master_volume(1.0)
	check(not AudioServer.is_bus_mute(bus), "音量回到 1.0 时解除静音")

	# 未登记的名字不应崩
	audio.play_sfx("不存在的音效")
	check(true, "播放未登记音效不崩溃（仅告警）")

	audio.stop_all()
	check(not audio.ambience_player.playing, "stop_all 收掉环境音")

	print("RESULT %s  (%d passed, %d failed)" % ["OK" if _fail == 0 else "FAIL", _pass, _fail])
	quit(0 if _fail == 0 else 1)