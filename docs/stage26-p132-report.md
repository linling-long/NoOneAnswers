# 第二十六阶段 26.3.2：地下室视觉收尾

提交：`feat: stage26 basement visual pass`
基线：`0b2281b`（26.3.1 走廊视觉收尾）

## 范围

只做 `basement.tscn` 的环境视觉，让它落进 26.3.1 抽出的参数化 `RoomShell` 组件体系。不改剧情脚本、不动碰撞与交互坐标、不碰菜单与结局。

- `scenes/basement.tscn`：接入 `RoomShell`（地下室调色）、隐藏旧墙带与单色地板、7 个交互物挂上 `Prompt`
- 新增 `tools/apply_basement_shell.py`（可复现、幂等）
- 新增 `tests/run_stage26_p132.gd`（67 项）、`tools/shot_p132.gd`
- 新增 `docs/screenshots/stage26-p132/` 5 张图

## 一、RoomShell 参数接入

地下室与走廊共用同一份 `scenes/components/room_shell.tscn`，只覆盖参数：

| 维度 | 走廊 | 地下室 | 表达意图 |
| --- | --- | --- | --- |
| 墙面 | 冷灰蓝 0.21 | 冷灰绿 0.19，偏绿去干净感 | 更闷、更潮 |
| 墙裙 | 0.102 | 0.102 但偏绿 | 同一体系、不同色相 |
| 地板 | 0.161 冷灰 | 0.141 冷灰绿 | 更低更暗 |
| 顶部压暗 | 26 / 18 px | 28 / 20 px | 天花板更低 |
| 接触阴影 | 0.20 / 0.30 | 0.24 / 0.30 | 墙脚潮湿暗痕更重 |
| 端部渐暗 | 150 px / α0.18 | 120 px / α0.16 | 封闭但不黑块 |
| 砖缝 | 3 竖 3 横 α0.6 | 3 竖 3 横 α0.6 | 保留辨识度 |

不新增第二层 `CanvasModulate`——`Environment/RoomLighting` 仍是原来那一个，只靠 `RoomShell` 参数和既有 `PostFX` 表达"更冷更封闭"，避免与暗角叠加后丢线索。

## 二、旧视觉层

`WallBandTop/Bottom/Left/Right` 与单色 `Floor` **隐藏不删**（`visible = false`），与 P1 / P1b / 走廊的处理一致。`VoidBackdrop` 保持 `z_index = -20` 压底。

## 三、监控设备与线索

- 四台 `Camera01–04`（`MonitorWall` 下，x = 360/520/680/840, y=250）位置未动，各挂一个 `Prompt`；屏幕、状态灯、`AnomalySilhouette` 全部保留
- `BasementPhone` (1020,470)、`BasementExit` (640,570)、`Door317` 各挂一个 `Prompt`，三态沿用 `interact_prompt.gd` 的 normal / near / target，无新提示系统
- 关键验证：`activate_anomaly()` 后 CAM 04 红屏 + `SUBJECT DETECTED` + 红色状态灯在正常视角下可辨认（见 `p132-cam04-anomaly.png`）

## 四、实现过程中的一个坑（如实记录）

第一版脚本把 Prompt 的 `parent` 写成了 `Camera01`，而四台 Camera 实际是 `MonitorWall` 的实例——正确的完整路径是 `MonitorWall/Camera01`。Godot 加载场景时报 `null instance`，由 `run_stage26_p132.gd` 的"CAM NN 挂上交互提示"用例当场抓出，改为完整路径后通过。另外 `apply_basement_shell.py` 已改为幂等（重复运行不会重复插入），可完整复现本批场景改动。

## 五、测试

`tests/run_stage26_p132.gd`，67 项：

- `RoomShell` 接入、层齐全、两端渐暗存在且比走廊弱（`EndFadeL3.alpha <= 0.2`）、`z_index < 0`
- 五个旧层仍在场景里但已隐藏；`VoidBackdrop` 压底
- 四面墙 position / 尺寸 / 碰撞层逐一比对（1080×30 / 30×550）
- 四台监控、电话、出口、317 门的坐标与尺寸逐一比对；出口尺寸 90×100；317 门初始已挪出房间（`x < -2000`）
- 7 个交互物都挂上 `Prompt` 且在 `story_monitor` / 组标签不变
- 地下室只有一层 `CanvasModulate`，`PostFX` 仍在
- 实际移动：上行走 y 减小、下撞墙 y<616、左撞墙 x>104
- 提示三态：CAM 03 normal → target → normal
- **真实剧情流程**：`inspect_terminal` + `start_event` 后 CAM04 标记异常、出口仍 `monitorable`、6 秒后剧情标签可见
- 值班室与走廊不受影响：两者 `RoomShell` 仍在，且走廊与地下室墙色不同（同一组件、不同参数的直接证据）

全量回归（本机 Godot 4.7.2，15 套）：

| 套件 | 项数 | 结果 |
| --- | --- | --- |
| run_story_walk | 20 | OK |
| run_story_walk_late | 11 | OK |
| run_stage20_smoke | 5 | OK |
| run_interaction_router | 9 | OK |
| run_audio_system | 28 | OK |
| run_game_state_reset | 14 | OK |
| run_scene_restore | 47 | OK |
| run_stage21 | 43 | OK |
| run_stage22 | 39 | OK |
| run_stage23 | 46 | OK |
| run_stage26_p1 | 60 | OK |
| run_stage26_p1b | 44 | OK |
| run_stage26_crt | 62 | OK |
| run_stage26_p131 | 56 | OK |
| run_stage26_p132 | 67 | OK |
| **合计** | **551** | **551 / 551，0 失败，0 条脚本 / Shader 错误** |

## 六、截图

`docs/screenshots/stage26-p132/`，1280×720：

| 文件 | 内容 |
| --- | --- |
| `p132-basement-after.png` | 全景：冷灰绿 RoomShell、四台监控、出口、target 态括角 |
| `p132-basement-walk.png` | 正常行走状态 |
| `p132-monitors.png` | 监控墙近景，CAM 03 进入 target 态 |
| `p132-cam04-anomaly.png` | CAM 04 激活异常：红屏 + SUBJECT DETECTED + 红色状态灯 |
| `p132-corner-detail.png` | 左下墙角近景（临时关暗角读层，不代表实际观感） |

改前基线说明：本批接入前的地下室画面就是"四条墙带 + 单色地板"的旧布局，与 26.3.1 报告里走廊 before 的构成相同，没有单独重拍——旧节点已隐藏，重拍需要回滚场景，收益有限。若需要改前图，可用 `git show 0b2281b:scenes/basement.tscn` 恢复后用 `shot_scene.gd` 补拍。

## 七、边界遵守

- 未改 `basement.gd`、`basement_anomaly.gd`、`basement_dialogue.gd`
- 未改任何 `StaticBody2D` / `Area2D` 位置、形状、碰撞层；317 门的 `OFF_SCREEN` 机制原样保留
- 未改 `GameState`、`interaction_router`、`AudioManager`
- 未删任何旧节点
- 未新增第二层 `CanvasModulate`
- 未扩展到菜单、结局、走廊布局
- `git diff project.godot` 为空

## 八、已知遗留

- 地下室地面仍没有"潮湿感"的具体表达（水渍、反光条），目前只靠色相偏绿和更重的墙脚阴影暗示；要真做水渍需要新的多边形层，建议留到 26.4 一致性审核后再决定要不要加。
- 监控终端本体（`monitor_terminal.tscn`）的美术是共用组件，本批未改它的内部外观；地下室四台的辨识度靠新 `RoomShell` 墙面与屏幕绿光的对比建立。
- 剩余：26.3.3 主菜单与结局视觉收尾，然后 26.4 全项目一致性审核。
