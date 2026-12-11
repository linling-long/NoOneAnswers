# 第二十六阶段 26.2.5：监控画面 CRT Shader

提交：`feat: stage26 crt surveillance shader`
基线：`37037d7`（26.2.1 + 交互物视觉统一）

## 范围

只做监控画面本身的老式 CRT 质感，不涉及走廊、地下室、菜单、结局，也不改任何交互与剧情逻辑。

- 新增 `shaders/crt_feed.gdshader`（`canvas_item`）
- 新增 `tools/apply_crt_shader.py`（把 `ShaderMaterial` 挂到监控格上）
- `scenes/office.tscn`：新增 1 个 `ext_resource`（shader）、1 个 `sub_resource`（`ShaderMaterial_crt`），3 处 `material = SubResource("ShaderMaterial_crt")`
- 新增 `tests/run_stage26_crt.gd`（62 项）
- 新增 `tools/shot_crt.gd` + `docs/screenshots/stage26-crt/` 4 张对比图

## 一、作用范围（本次最关键的决定）

Shader 没有使用 `SCREEN_TEXTURE` 全屏采样，而是把 `ShaderMaterial` 直接挂在 `SubViewportContainer` 上。此时 shader 里的 `TEXTURE` 就是这一格监控自己的 viewport 贴图，所以：

- 只有监控画面被处理；监控外框、录像灯、`Header`、`CAM 01 / SUBJECT DETECTED` 标签、`MonitorTimestamp`、`OccupantCounter`、`MonitorStatus`、交互提示和其他 UI 全部保持原始像素。
- 不会因为 `CanvasLayer` 层级叠放顺序而误伤 HUD，也就不需要额外的遮罩或分层渲染。

### 关于"四格"的说明

场景里实时渲染的监控格实际只有 **3 个** `SubViewportContainer`：

| 监控格 | 位置 | 说明 |
| --- | --- | --- |
| `MonitorAnomaly/MonitorFeed` | 世界坐标 (850, 260)，scale 0.5 | 值班室墙上那台显示器上的单格监控 |
| `OfficeUI/MonitorSystem/CameraFeed01` | rect 240,200–560,380 | 监控面板左格 |
| `OfficeUI/MonitorSystem/CameraFeed02` | rect 720,200–1040,380 | 监控面板右格 |

`Monitor` 道具美术里画的 `Feed1–4` 四宫格是 26.2.1 的静帧美术（不是实时 viewport）。因此本批交付口径是"3 个实时监控格均挂载并正常渲染"，不是"四格 viewport"。

## 二、Shader 参数

| 效果 | 参数 | 值 | 说明 |
| --- | --- | --- | --- |
| 总开关 | `crt_enabled` | `true` | 关闭时直接 `COLOR = texture(TEXTURE, uv)` 直通 |
| 扫描线 | `scanline_strength` | 0.14 | 只在垂直方向按 `scanline_count` 调制亮度 |
| 扫描线密度 | `scanline_count` | 190 | 720p 下约 3.8 像素一条，肉眼可辨但不压字 |
| 噪声 | `noise_strength` | 0.045 | `hash12()` 生成，无纹理采样 |
| 噪声尺度 | `noise_scale` | 1.0 | 按屏幕像素计算，保证噪点大小一致 |
| 色偏 | `chroma_offset` | 0.0011 | 极小的 R/B 水平错位，只做模拟显示器质感 |
| 色调 | `tint` | (0.93, 1.00, 0.96) | 轻微偏绿，贴近老式监控 |
| 暗角 | `vignette_strength` | 0.30 | 边缘压暗，中心不压 |
| 暗角内圈 | `vignette_inner` | 0.62 | 0.62 半径内完全不衰减 |
| 呼吸 | `flicker_amount` | 0.012 | 轻微亮度抖动，避免画面死板 |
| 亮度 | `brightness` | 1.05 | 补偿扫描线与暗角带来的整体变暗 |

实现上只用 `UV`、`sin`、`hash` 与一次 `texture()` 采样，没有循环、没有额外采样、没有每帧创建资源。

## 三、为什么不牺牲线索

这是靠监控画面传递异常信息的游戏，所以强度全部压在"低"档：

- 人影是接近纯白的剪影，`chroma_offset` 0.0011 不足以让轮廓分开或糊掉；截图中两个人影在 CRT 下依然各自独立可辨。
- 暗角内圈 0.62，画面中心 62% 半径内亮度不衰减，异常客体不会因为位于画面边缘而变暗。
- 扫描线 0.14 的调制幅度小于标签文字与背景的对比度，`CAM 01 / SUBJECT DETECTED` 这类 3 像素高的小字完全不糊。
- 时间码、人数信息是 `MonitorSystem` 下的独立 Label，材质为 `null`，天然不受 shader 影响。

## 四、测试

`tests/run_stage26_crt.gd`，62 项：

- shader 可加载、代码非空、11 个参数名齐全、`crt_enabled` 默认 `true`
- 强度阈值：`vignette_strength <= 0.4`、`scanline_strength <= 0.2`
- 3 个监控格都挂上 `ShaderMaterial`，且 `resource_path` 以 `crt_feed.gdshader` 结尾；每格都有 `SubViewport` 且尺寸 > 0
- HUD 四个标签存在、`material == null`、父节点不是 `SubViewportContainer`
- 时间码在面板打开时仍在更新；`crt_enabled` 可关可开
- 跑 2000ms 后 `Performance.OBJECT_NODE_COUNT` / `OBJECT_COUNT` 增长 ≤ 2（无资源泄漏）
- stage21 真实流程启动后异常监控格材质仍在；stage22 控制器可启动且材质仍在
- 电话分组、`AudioManager`、玩家移动基础回归

全量回归（本机 Godot 4.7.2，13 套）：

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
| **合计** | **428** | **428 / 428，0 失败，0 条 SHADER ERROR** |

## 五、截图

`docs/screenshots/stage26-crt/`，1280×720 渲染：

| 文件 | 内容 |
| --- | --- |
| `crt-off.png` | 监控面板全屏，`crt_enabled = false` |
| `crt-on.png` | 同角度，`crt_enabled = true` |
| `crt-anomaly.png` | CAM 01 内同时出现两个人影（第二个人影手动打开），验证异常在 CRT 下可辨 |
| `crt-timecode.png` | 时间码 `03:17:04` + 全部标签 + CRT 开启，验证文字层不受影响 |

`shot_crt.gd` 会手动 `show()` `MonitorSystem`（平时由剧情事件打开），所以这些图只用于证明 shader 的渲染效果与可辨认度，**不作为剧情流程验收证据**。剧情可见性由 `run_stage21` / `run_stage22` 的自动化用例覆盖。

## 六、边界遵守

- 未改 `GameState`、阶段控制器、`interaction_router`、`AudioManager`
- 未改玩家移动、交互半径、任何 `Area2D` 坐标
- 未改剧情文本与阶段流程
- 未扩展到走廊、地下室、菜单、结局
- `git diff project.godot` 为空，输入映射零差异
- 未叠加第二层全局压暗，P0 的 `CanvasModulate` 与 `PostFX` 原样保留

## 七、已知遗留

- 监控格的画面内容本身仍是极简几何（背景色块 + 网格 + 剪影），CRT 只是让它"像在工作的显示器"；真正提升信息量要靠后续画面内容，而不是继续加强 shader。
- 第二十六阶段剩余视觉工作：走廊、地下室、菜单/结局的视觉收尾。
- 引擎退出时仍有 `2 ObjectDB instances were leaked`（`--quit-after` 秒退时环境音未释放），与本次改动无关。
