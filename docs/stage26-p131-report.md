# 第二十六阶段 26.3.1：走廊视觉收尾

提交：`feat: stage26 hallway visual pass`
基线：`7d0fc7f`（26.2.5 CRT Shader）

## 范围

只做 `empty_hallway.tscn` 的环境视觉，让走廊和值班室落在同一套材质语言里。不改场景切换、不动 `stage23_hallway_controller.gd`、不动任何碰撞体与交互坐标。

- 新增 `scripts/room_shell.gd`：把 P1b 的值班室外壳改成**参数化共享组件**
- `scenes/components/room_shell.tscn`：从 33 个手写 Polygon2D 改成"根节点 + 脚本"，默认参数即值班室原值
- `scenes/empty_hallway.tscn`：接入同一套 `RoomShell`（走廊调色）、灯槽、门框、出口框、两个交互提示
- 新增 `tests/run_stage26_p131.gd`（56 项）、`tools/shot_p131.gd`、`tools/png_diff.py`
- 新增 `docs/screenshots/stage26-p131/` 6 张图

## 一、把 room_shell 抽成共享组件（本次最重要的决定）

上一批的 `room_shell.tscn` 是 33 个写死坐标的 `Polygon2D`，只服务值班室。如果走廊再照抄一套，就会出现两份各自演化的环境实现——正是要避免的情况。

现在 `room_shell.tscn` 只有一个根节点 + `scripts/room_shell.gd`，几何全部由 `floor_size` 与 `wall_thickness` 在运行时推导，调色与分隔线全部是导出参数：

| 参数组 | 内容 |
| --- | --- |
| 几何 | `floor_size`、`wall_thickness`、`skirting_thickness`、`top_shade_height`、`side_shade_width`、`floor_light_split`、`floor_dark_start` |
| 分隔线 | `seam_vertical_offsets`、`seam_horizontal_offsets`、`seam_half_width` |
| 接触阴影 | `contact_top/bottom/side_thickness`、对应 alpha |
| 墙角阴影 | `corner_top/bottom_extent`、`corner_alpha_top/bottom` |
| 走廊纵深 | `end_fade_width`、`end_fade_steps`、`end_fade_alpha`（0 = 关闭） |
| 调色 | 12 个 Color，默认值即值班室原色 |

**值班室视觉没有变**：`office.tscn` 里 `Environment/RoomShell` 的引用和位置都没动，参数走默认值。用 `tools/png_diff.py` 对重构前后的 office 定帧截图做逐像素比对，最大通道差 ≤ 2/255（浮点四舍五入），>`2` 的像素数为 0。

同一份组件在走廊里只覆盖了调色与几项强度，没有复制第二套环境实现。

## 二、走廊做了什么

| 层次 | 处理 |
| --- | --- |
| 墙面 | 冷灰蓝，顶部两段压暗加厚到 26 / 18 px，上方更黑，形成"上暗下亮"的压迫感 |
| 墙裙 | 比墙面暗一档（0.102），上沿有 1.5 px 高光分界，贴地一圈完整闭合 |
| 地板 | 冷调底色 0.161，靠上略亮、靠下更暗，砖缝 3 竖 3 横、alpha 0.6 |
| 墙脚 | 上 / 左右 / 下四段接触阴影，下方最重（0.30），把家具与门"压"在地上 |
| 墙角 | 四角 L 形阴影，走廊比值班室再重一点（0.20 / 0.24） |
| 纵深 | 两端各 150 px 分 4 段向内渐暗，远端更黑，走廊有前后关系 |
| 灯 | 新增 `CeilingHousing` 灯槽 + 上沿高光 + 灯管高光芯，原来的 `PointLight2D` 不动 |
| 门 | 新增门框、门框上沿高光、内凹阴影、门板侧边阴影、门槛接触阴影、窗格反光 |
| 出口 | 同一套框体语言（初始仍隐藏，等剧情打开） |

旧的四块色块（`Floor`、`WallTopVisual`、`WallBottomVisual`、`LeftWall`、`RightWall`）**隐藏而不删除**，和 P1 处理旧家具的方式一致，避免任何剧情引用断掉。

另外 `Background` 的 `z_index` 改为 `-20`：它原本在 `0`，会把 `z_index = -19` 的 `RoomShell` 整层盖住——这是接入后第一版截图全黑的原因，也是本次唯一一次"看起来像美术问题、实际是层级问题"的修正。

## 三、交互提示

走廊的门与出口各挂了一个 `interact_prompt.tscn`。`player.gd` 的 `_notify_prompt_states()` 是按 `Prompt` 子节点泛化处理的，所以走廊拿到的是和值班室完全一致的三态（normal / near / target），没有新增任何提示逻辑，也不影响交互半径与优先级。

## 四、测试

`tests/run_stage26_p131.gd`，56 项：

- `RoomShell` 接入、层数 ≥ 20、墙面 / 墙裙 / 地板 / 砖缝 / 接触阴影 / 四角阴影 / 纵深渐暗层齐全、`z_index < 0`
- 五个旧色块仍在场景里但 `visible == false`
- `Background.z_index <= -20`
- 四面墙的 `position` 与 `CollisionShape2D` 尺寸逐一比对（1080×30 / 30×660），仍在碰撞层 1
- `HallwayDoor` (150,300)、`HallwayExit` (1130,300) 坐标与尺寸未变，组标签未变，出口仍初始隐藏
- 门挂上 `Prompt` 且 `set_state` 可用；门框 / 门槛节点存在
- `Stage23Hallway` 控制器仍在且脚本路径正确
- 走廊只有一层 `CanvasModulate`，`PostFX/Vignette` 仍在
- 实际移动：向右走 x 增大且纵向不漂移；向左撞墙后 `x > 104`；向上撞墙后 `y > 104`
- 提示状态：远离 `normal` → 走近 `target` → 远离回 `normal`
- 共享组件：值班室仍用同一套 `RoomShell`，且**没有**走廊专用的 `EndFadeL0` 层

全量回归（本机 Godot 4.7.2，14 套）：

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
| **合计** | **484** | **484 / 484，0 失败，0 条脚本 / Shader 错误** |

## 五、截图

`docs/screenshots/stage26-p131/`，1280×720：

| 文件 | 内容 |
| --- | --- |
| `p131-hallway-before.png` | 改前：一片暗渐变 + 一根白灯管 + 一扇棕门 |
| `p131-hallway-after.png` | 改后同角度：墙面 / 墙裙 / 地板 / 墙角阴影 / 灯槽 |
| `p131-hallway-walk.png` | 正常行走状态，朝右，影子跟脚 |
| `p131-hallway-walk-far.png` | 远端压暗区行走特写，确认玩家在画面右侧仍可辨认 |
| `p131-door-target.png` | 门前近景：门框、门槛阴影、target 态琥珀括角 |
| `p131-corner-detail.png` | 左上墙角近景：墙带 / 墙裙高光 / 地板 / 接触阴影（临时关暗角） |
| `p131-lamp-detail.png` | 灯槽与灯管近景，含地板砖缝（临时关暗角） |

改前那张是改动前的 `empty_hallway.tscn` 在同一分辨率、同一定帧时间下的渲染（`tools/shot_scene.gd`），与改后图完全同角度。

最后两张细节图临时把 `PostFX/Vignette` 关掉再拍：角落本来就被走廊原有暗角压得很低，不关暗角读不出墙裙高光与接触阴影的分层。它们只证明层次结构，**不代表实际观感**；实际观感看前三张带暗角的图。

## 六、边界遵守

- 未改 `empty_hallway.gd`、`stage23_hallway_controller.gd`
- 未改任何 `StaticBody2D` / `Area2D` 的位置、形状、碰撞层
- 未改 `GameState`、`interaction_router`、`AudioManager`
- 未删任何旧节点，只隐藏
- 未新增第二层全局压暗，`HallwayLighting` 仍是原来那一个 `CanvasModulate`
- 未扩展到地下室、菜单、结局
- `git diff project.godot` 为空，输入映射零差异

## 七、已知遗留

- 走廊在拓扑上仍是"1080×520 的横向空间 + 44 px 墙带"，因为碰撞与门位不能动；它的"走廊感"靠两端渐暗、墙裙分界和灯槽建立，而不是真的收窄透视。真要做透视收窄得改动关卡碰撞，不属于视觉批次。
- 地板底部有一点横向色带（`PointLight2D` 的 256 px 渐变纹理在暗部量化导致），改前就存在，本批未处理。
- 地下室还是旧地面与墙带，等 26.3.2 用同一套 `RoomShell` 参数化接入。
