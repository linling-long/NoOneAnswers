# 27.1 音频资产与触发点审计

> 本批只审计，不改游戏逻辑。数据来源：`assets/audio/` 文件头扫描（`tools/scan_audio_assets.py`）、`scripts/systems/audio_manager.gd` 通读、全项目 73 处音频调用 grep（含行号）、`project.godot` autoload 与总线核查。

## 一、音频资产清单（15 个 WAV，全部为合成占位）

| 文件 | 时长 | 规格 | AudioManager 登记名 | 层 |
|---|---|---|---|---|
| amb_aircon.wav | 6.00s | 44.1kHz 单声道 16bit | AMBIENCE_FILES["aircon"] | 环境层 |
| amb_horror.wav | 8.00s | 同上 | AMBIENCE_FILES["horror"] | 恐怖层 |
| amb_wind.wav | 8.00s | 同上 | AMBIENCE_FILES["wind"] | 环境层 |
| phone_ring.wav | 3.00s | 同上 | RING_FILE | 电话专用 |
| phone_pickup.wav | 0.25s | 同上 | SFX_FILES["phone_pickup"] | 一次性 |
| phone_hangup.wav | 0.35s | 同上 | SFX_FILES["phone_hangup"] | 一次性 |
| door_open.wav | 1.30s | 同上 | SFX_FILES["door_open"] | 一次性 |
| chair_move.wav | 0.76s | 同上 | SFX_FILES["chair_move"] | 一次性 |
| lights_out.wav | 0.80s | 同上 | SFX_FILES["lights_out"] | 一次性 |
| paper_flip.wav | 0.58s | 同上 | SFX_FILES["paper_flip"] | 一次性 |
| printer_start.wav | 1.20s | 同上 | SFX_FILES["printer_start"] | 一次性 |
| printer_feed.wav | 1.36s | 同上 | SFX_FILES["printer_feed"] | 一次性 |
| speaker.wav | 1.47s | 同上 | SFX_FILES["speaker"] | 一次性 |
| stamp.wav | 0.30s | 同上 | SFX_FILES["stamp"] | 一次性 |
| ui_blip.wav | 0.14s | 同上 | SFX_FILES["ui_blip"] | 一次性 |

**共性问题：**
1. 全部 15 个为合成占位素材（正弦/噪声合成，无真实质感）。
2. 三个环境音仅 6–8 秒，作为常驻循环重复感明显（LOOP_FORWARD 是运行时设置的，短循环技术上能转，但 6 秒的空调声循环耳朵能听出接缝）。
3. 全部单声道。环境音建议保留单声道或转立体声做宽度，一次性音效单声道合理。

## 二、AudioManager 结构审计（scripts/systems/audio_manager.gd，autoload）

| 项 | 现状 | 评价 |
|---|---|---|
| 播放器结构 | SFX 池 ×6（轮转淘汰最早开播者）+ PhonePlayer + AmbiencePlayer + HorrorPlayer | 职责清晰，互不打断；结构可支撑后续素材替换，无需重构 |
| 总线 | **仅 Master 一条**（无 default_bus_layout.tres，全仓库无 bus 文件） | ⚠ 27.5 核心缺口：无法分轨调音量 |
| 音量设置 | master_volume 0~1 线性 → Master bus mute/db 切换；存 user://settings.cfg | 单轨；主菜单滑条已接通（main_menu.gd:12-20） |
| 淡入淡出 | ambience/horror 有 Tween（PAUSE_MODE_PROCESS，对白暂停不受影响）；层 Tween 单实例管理（新开杀旧） | 环境层完善；**电话 stop_ringing 是硬停无淡出**；SFX 无淡出（一次性可接受） |
| 循环 | 运行时对 AudioStreamWAV 设 LOOP_FORWARD，loop_end 按时长计算 | 正确；注意 load() 资源共享，同 stream 的 loop 属性全局生效（当前各文件单层使用，无冲突） |
| 缺素材行为 | `_missing` 缓存 + 静默跳过 | 替换策略友好：同名覆盖 assets/audio/ 即可，无需改代码 |
| 资源释放 | `_exit_tree` 全停 + stream 置 null；`stop_all` 停不放资源 | 可接受；ResourceLoader 缓存托管 |

## 三、触发点映射表（73 处调用，按区域/剧情归组）

### 常驻环境层（4 层在用）

| 触发位置 | 层/素材 | 参数 |
|---|---|---|
| office.gd:687 进值班室 | aircon | -22dB |
| office.gd:1328 剧情点 | horror | -28dB |
| empty_hallway.gd:51 进走廊 | wind | -20dB |
| stage22_controller.gd:87 | horror | -26dB |
| stage23_controller.gd:146 | horror | -22dB |
| stage23_hallway_controller.gd:109/121 离开走廊 | stop wind | 0.6s 淡出 |

### 电话（9 处响铃 / 7 处接听挂断）

| 剧情位置 | 响铃 | 接/挂 |
|---|---|---|
| phone_event.gd（03:17 第一通电话） | :24 | pickup :43 / hangup :52 |
| shift_change_event.gd | :360, :548 | pickup :380 / 挂断无 hangup |
| time_loop_event.gd | :220 | pickup :237 |
| stage15_controller.gd | :97 | pickup :111 |
| stage21_controller.gd | :146, :427 | pickup :457 / hangup :487 |
| stage22_controller.gd | :136, :357 | pickup :371 / hangup :385 |
| stage23_controller.gd（结局 B 电话） | :381（-10dB） | stop :384，无 pickup |

注：shift_change_event:548、stage21:146、stage22:136、stage23:381 为"响铃未接"型（剧情状态表达），靠后续 stop 或 stop_all 兜底，行为正确。

### 一次性 SFX（11 种全部有调用）

| 素材 | 调用位置 |
|---|---|
| ui_blip | office.gd:927（对话）；stage23_controller.gd:281, :454（决策/结局 UI） |
| paper_flip | stage11:211, stage17:102/184/215, stage21:310/321, stage22:313/419, stage23:204/230/255 |
| stamp | shift_change_event.gd:443, :455 |
| chair_move | stage22:336, stage23:299 |
| door_open | stage23_hallway:108（317 门）, stage23_controller:183 |
| lights_out | stage23_controller:308 |
| speaker | stage23_hallway:88（走廊广播） |
| printer_start/feed | shift_change_event:620-622, stage21:113-115, :211-213 |

### 兜底

- office.gd:818、main_menu.gd:32 场景退出时 `stop_all()`。

## 四、缺失音效清单（27.2–27.4 的素材范围）

| 缺口 | 现状 | 建议批次 |
|---|---|---|
| 玩家脚步 | 无素材、无调用、无移动发声逻辑 | 27.2（需新增移动→脚步触发逻辑） |
| 关门/锁门 | 只有 door_open，无 close/lock | 27.2 |
| 地下室环境音 | **basement.gd 及场景无任何音频调用**——CAM 异常段、317 门、结局 B 出口全程静音 | 27.2（新增 amb 层登记 + 场景接入） |
| 心跳/呼吸/耳鸣 | 无素材无调用；horror 层只有 8s 低频嗡鸣一种表达 | 27.3 |
| 异常音（CAM 04 红屏等） | 无 | 27.3 |
| 菜单交互音 | ui_blip 已登记但 main_menu.gd 未使用——菜单按钮/滑条全程无声 | 27.4（纯接入，无需新素材） |
| 结局 A/B 专属音 | 无 | 27.4 |
| 场景切换音 | 无 | 27.4（可选，低优先） |

## 五、AudioManager 完整性缺口（27.5 范围）

1. **无分轨总线**：只有 Master。需要 default_bus_layout.tres（SFX / Ambience / Phone 三轨起步），settings.cfg 从单值扩展为分轨音量，主菜单滑条同步改。
2. **电话无淡出**：stop_ringing 硬停；结局 B "电话仍响"的视觉表现已冻结不做，但音频侧挂断淡出值得补。
3. **循环接缝**：环境音素材替换时同步把时长提到 20–40s（见规格），逻辑层无需改。

## 六、后续素材制作规格（27.2 起逐批执行）

| 项 | 规格 |
|---|---|
| 格式 | WAV PCM 16bit，44100Hz（与现有一致，AudioStreamWAV 导入即用） |
| 声道 | 一次性音效单声道；环境音可立体声 |
| 命名 | 与 AudioManager 登记键同名（如 footstep.wav → 需在 SFX_FILES 登记一行）；占位替换走同名覆盖，零代码改动 |
| 时长 | 一次性音效 0.2–2s；环境音 20–40s 无缝循环（首尾等响度） |
| 响度 | 素材端 normalize 到 -3dBFS peak；播放端音量由现有调用点 volume_db 控制（-2 ~ -22dB 区间已验证） |
| 循环 | 循环由 AudioManager 运行时 LOOP_FORWARD 设置，素材本身首尾对齐即可 |

## 七、27.1 结论

- AudioManager 架构健全，素材替换零代码改动即可完成大半（同名覆盖）。
- 真正需要动代码的是：脚步触发逻辑、地下室音频接入、菜单音效接入、分轨总线（27.5）。
- 27.2 建议范围（供拍板）：脚步（含触发逻辑）+ 开关门/锁门 + 地下室环境音接入 + 三个环境层素材替换。
- 本批未修改任何游戏文件；视觉基线不受影响。
