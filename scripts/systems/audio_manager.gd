extends Node
## 全局音频管家：所有音效都从这里出，不要在剧本里各自 new AudioStreamPlayer。
##
## 节点结构固定四个播放器，职责分开，互不打断：
##   SFXPlayer      —— 一次性短音效（交互提示、纸张、盖章……），可叠加
##   PhonePlayer    —— 电话铃声，需要 loop 和单独停止
##   AmbiencePlayer —— 环境底噪（空调），常驻循环
##   HorrorPlayer   —— 恐怖音层（低频嗡鸣），按剧情淡入淡出
##
## 素材缺失时静默跳过，不会让剧本崩，也不会刷一屏报错——
## 这样 AudioManager 可以先接进剧情，正式音效之后同名覆盖 assets/audio/ 里的占位文件即可。

const AUDIO_DIR := "res://assets/audio/"
const SETTINGS_PATH := "user://settings.cfg"

## 一次性音效白名单：名字 → 文件名
const SFX_FILES := {
	"ui_blip": "ui_blip.wav",
	"paper_flip": "paper_flip.wav",
	"stamp": "stamp.wav",
	"chair_move": "chair_move.wav",
	"door_open": "door_open.wav",
	"lights_out": "lights_out.wav",
	"speaker": "speaker.wav",
	"printer_start": "printer_start.wav",
	"printer_feed": "printer_feed.wav",
	"phone_pickup": "phone_pickup.wav",
	"phone_hangup": "phone_hangup.wav",
}

const RING_FILE := "phone_ring.wav"

## 环境音层：名字 → 文件名
const AMBIENCE_FILES := {
	"aircon": "amb_aircon.wav",
	"horror": "amb_horror.wav",
	"wind": "amb_wind.wav",
}

## SFX 用一组播放器轮流发车，而不是共用一个：
## 打印机还没走完纸、纸页声又来了的时候，两个声音应该叠在一起，不是后一个掐掉前一个。

const SFX_POOL_SIZE := 6

var sfx_players: Array[AudioStreamPlayer] = []
var phone_player: AudioStreamPlayer = null
var ambience_player: AudioStreamPlayer = null
var horror_player: AudioStreamPlayer = null

## 0.0 ~ 1.0，由设置界面调，一次性作用到 Master 总线
var master_volume: float = 1.0

var _missing: Dictionary = {}
## 每个 SFX 播放器上次开播的时间戳（毫秒），满载时按它淘汰最早的那条
var _sfx_started_at: Dictionary = {}

var _ambience_tween: Tween = null
var _horror_tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	for i in SFX_POOL_SIZE:
		sfx_players.append(_make_player("SFXPlayer%d" % i))

	phone_player = _make_player("PhonePlayer")
	ambience_player = _make_player("AmbiencePlayer")
	horror_player = _make_player("HorrorPlayer")

	load_settings()


## 退出时把播放器彻底停掉并放开 stream，否则环境音还在放，引擎会报 
## "resources still in use at exit"
func _exit_tree() -> void:
	for p in _all_players():
		if p != null:
			p.stop()
			p.stream = null
	_sfx_started_at.clear()


## 所有播放器（池 + 三个专用），退出和 stop_all 都用这一份清单，免得漏掉谁
func _all_players() -> Array[AudioStreamPlayer]:
	var players: Array[AudioStreamPlayer] = []
	players.append_array(sfx_players)
	players.append(phone_player)
	players.append(ambience_player)
	players.append(horror_player)
	return players


func _make_player(node_name: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	# 对白期间会暂停整棵树，音效不能跟着停
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	return p


# ---------------------------------------------------------------------------
# 音量
# ---------------------------------------------------------------------------

## 线性音量 0.0 ~ 1.0；0 直接静音，避免 log(0)
func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	var bus := AudioServer.get_bus_index("Master")
	if master_volume <= 0.001:
		AudioServer.set_bus_mute(bus, true)
	else:
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, linear_to_db(master_volume))


func get_master_volume() -> float:
	return master_volume


## 音量写进 user://settings.cfg，下次启动还是上次的设定
func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", master_volume)
	config.save(SETTINGS_PATH)


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return

	set_master_volume(config.get_value("audio", "master_volume", 1.0))


# ---------------------------------------------------------------------------
# 一次性音效
# ---------------------------------------------------------------------------

## 播一个短音效；素材不存在就什么都不做（不报错）
## 从池子里挑一个空闲的播放器，找不到空闲的就用轮转最久没动过的那个
func play_sfx(sfx_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not SFX_FILES.has(sfx_name):
		push_warning("AudioManager：没有登记的音效 %s" % sfx_name)
		return

	var stream := _load_stream(SFX_FILES[sfx_name])
	if stream == null:
		return

	var player := _pick_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch, 0.1, 4.0)
	player.play()
	_sfx_started_at[player] = Time.get_ticks_msec()


## 优先给正在响的那个留位置：先找完全空闲的，再退而求其次抢最早开始的那个
func _pick_sfx_player() -> AudioStreamPlayer:
	for p in sfx_players:
		if not p.playing:
			return p

	# 全都忙着：淘汰真正最早"开始播"的那个，而不是播放位置最远的那个
	# （5 秒的音效播到 3 秒，和 1 秒的音效播到 0.8 秒，播放位置说明不了谁先来）
	var oldest := sfx_players[0]
	var oldest_at := int(_sfx_started_at.get(oldest, 0))
	for p in sfx_players:
		var started_at := int(_sfx_started_at.get(p, 0))
		if started_at < oldest_at:
			oldest = p
			oldest_at = started_at

	return oldest


## 测试用：这一帧有几个 SFX 播放器在响
func active_sfx_count() -> int:
	var count := 0
	for p in sfx_players:
		if p.playing:
			count += 1
	return count


# ---------------------------------------------------------------------------
# 电话铃声
# ---------------------------------------------------------------------------

func start_ringing(volume_db: float = -4.0) -> void:
	# 已经在响就别重头来，否则每一句提示都会把铃声从头切一遍
	if is_ringing():
		return

	var stream := _load_stream(RING_FILE)
	if stream == null:
		return
	if stream is AudioStreamWAV:
		# 铃声要一直响到玩家接起来
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)

	phone_player.stream = stream
	phone_player.volume_db = volume_db
	phone_player.play()


func stop_ringing() -> void:
	if phone_player.playing:
		phone_player.stop()


func is_ringing() -> bool:
	return phone_player != null and phone_player.playing


# ---------------------------------------------------------------------------
# 环境音层（循环 + 淡入淡出）
# ---------------------------------------------------------------------------

## 播一层常驻环境音；同一层重复调用不会重启
## 上一次的 stop_ambience 可能还在淡出：先把那条 Tween 掐掉再决定是接着放还是重新起，
## 否则"淡出未结束 → 又要播 → 但播放器还在 playing 就提前 return → 最后被旧 Tween 停掉"
func start_ambience(layer: String, target_db: float = -12.0, fade_seconds: float = 1.5) -> void:
	if not AMBIENCE_FILES.has(layer):
		push_warning("AudioManager：没有登记的环境音 %s" % layer)
		return

	var player := horror_player if layer == "horror" else ambience_player

	_kill_layer_tween(layer)

	if player.playing:
		# 已经在放：只把音量淡回目标值，不重头开始
		var resume := create_tween()
		resume.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		resume.tween_property(player, "volume_db", target_db, fade_seconds)
		_store_layer_tween(layer, resume)
		return

	var stream := _load_stream(AMBIENCE_FILES[layer])
	if stream == null:
		return

	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)

	player.stream = stream
	player.volume_db = -60.0
	player.play()

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(player, "volume_db", target_db, fade_seconds)

	_store_layer_tween(layer, tween)


func stop_ambience(layer: String, fade_seconds: float = 1.5) -> void:
	var player := horror_player if layer == "horror" else ambience_player
	if not player.playing:
		return

	_kill_layer_tween(layer)

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(player, "volume_db", -60.0, fade_seconds)
	tween.tween_callback(player.stop)

	_store_layer_tween(layer, tween)


## 一层环境音只留一条 Tween，新的要开就把旧的收掉
func _kill_layer_tween(layer: String) -> void:
	var tween := _horror_tween if layer == "horror" else _ambience_tween
	if tween != null and tween.is_valid():
		tween.kill()

	if layer == "horror":
		_horror_tween = null
	else:
		_ambience_tween = null


func _store_layer_tween(layer: String, tween: Tween) -> void:
	if layer == "horror":
		_horror_tween = tween
	else:
		_ambience_tween = tween


## 测试用：这一层现在音量多少（-60 表示基本听不见）
func ambience_db(layer: String) -> float:
	var player := horror_player if layer == "horror" else ambience_player
	return player.volume_db


func is_ambience_playing(layer: String) -> bool:
	var player := horror_player if layer == "horror" else ambience_player
	return player.playing


func stop_all() -> void:
	for p in _all_players():
		if p != null and p.playing:
			p.stop()

	_sfx_started_at.clear()


## 测试用：池里第 i 个播放器的开播时间戳（没播过是 0）
func sfx_started_ms(i: int) -> int:
	if i < 0 or i >= sfx_players.size():
		return 0
	return int(_sfx_started_at.get(sfx_players[i], 0))


# ---------------------------------------------------------------------------
# 资源加载
# ---------------------------------------------------------------------------

## 资源交给引擎自己的 ResourceLoader 缓存，这里只记"哪些文件不存在"，免得反复探测
func _load_stream(file_name: String) -> AudioStream:
	if _missing.has(file_name):
		return null

	var path := AUDIO_DIR + file_name
	if not ResourceLoader.exists(path):
		_missing[file_name] = true
		return null

	var stream := load(path) as AudioStream
	if stream == null:
		_missing[file_name] = true
		return null

	return stream


## 测试用：这条音效的素材到底在不在
func has_sound(file_name: String) -> bool:
	return ResourceLoader.exists(AUDIO_DIR + file_name)