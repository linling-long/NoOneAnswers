# 第二十六阶段 26.2.1：值班室视觉层次 + 交互物视觉统一

## 范围

按审核意见执行 26.2.1 与交互物视觉统一，`feat: stage26 p1 room environment and interactable visuals`。

约束遵守：未改 `GameState`、阶段控制器、`interaction_router`、`AudioManager`；没有移动任何 `Area2D`；没有删除剧情引用的节点；没有碰 CRT Shader；P0 的 `CanvasModulate` 与 `PostFX` 原样保留，没有叠加第二层全局压暗（回归里断言"只有一个 CanvasModulate"）。

## 一、房间视觉层次

新增 `scenes/components/room_shell.tscn`（27 层 → 生成器 `tools/gen_room_shell.py`，33 个多边形），替换原来的四条 `WallBand` 与单色 `Floor`：

| 层 | 节点 | 作用 |
| --- | --- | --- |
| 墙体 | `WallTop` / `WallBottom` / `WallLeft` / `WallRight` | 冷灰蓝墙面，四面统一色系 |
| 墙面明暗 | `WallTopShade` / `WallTopShadeSoft` / `WallLeftShade` / `WallRightShade` | 顶部稍暗，形成默认上暗下亮 |
| 墙裙 | `SkirtingTop` / `SkirtingLeft` / `SkirtingRight` / `SkirtingBottom` + `SkirtingTopEdge` | 贴地暗一档，横向空间分界，上沿一条细高光 |
| 地板 | `FloorBase` / `FloorLight` / `FloorDark` | 低对比底色 + 上下微色差，避免大面积纯色 |
| 地板纹理 | `FloorSeamV1-3` / `FloorSeamH1-2` | 极低对比砖缝，只做空间刻度 |
| 墙脚阴影 | `FloorEdgeTop/Left/Right/Bottom` | 地板贴墙一圈接触阴影 |
| 墙角 | `CornerTLH/V`、`TR`、`BL`、`BR` | L 形小范围压暗，增加纵深，不斜切地板 |

`RoomShell` 整体 `z_index = -19`，压在角色、家具、交互物之下；旧节点（`WallBandTop/Bottom/Left/Right`、`Floor`）已从场景移除，因为是 P0 刚加的纯视觉层、没有任何脚本或测试引用。

## 二、交互物视觉统一

### 1. 通用提示组件

新增 `scenes/components/interact_prompt.tscn` + `scripts/interact_prompt.gd`，每个交互物下挂一个 `Prompt` 节点（本场景 25 个）：

- 运行时读取宿主（含子节点）所有可见 `Polygon2D` 顶点，算出包围盒，在盒外 9px 画四角琥珀括角（臂长 10、线宽 2）。
- 三态：`normal` alpha 0（不显示）、`near` alpha 0.34（进入交互范围）、`target` alpha 0.9 + 0.22 呼吸。
- 只有 4 个 `Polygon2D` 子节点，没有 `Area2D`、没有 `CollisionShape2D`、不改任何 layer/mask —— 回归里逐项断言。

状态由 `player.gd` 的 `_notify_prompt_states()` 驱动，只在 `update_current_interactable()` 末尾调用，**只写视觉状态，不参与目标选择**；离开范围时 `_clear_prompt()` 复位。

### 2. Logbook / Monitor 实体化

- `props/logbook.tscn`：摊开的记录本（封面、左右页、页脚压暗、书脊、左页五行书写、右页两行、笔与笔尖），约 100×62。
- `props/monitor.tscn`：壁挂 CRT（托架、外框、内框、屏幕、屏幕光晕、四格监控画面与各自的时间码线、四条扫描线、下沿面板与红色录像灯），约 132×112。
- 两个原默认 40×40 琥珀方块 `Visual` 均隐藏保留。

顺带修掉一个 Godot 场景格式坑：实例子节点的覆盖块（`[node name="Visual" parent="Logbook" index="0"]`）写在文件末尾时**不生效**，必须写在宿主子树范围内。本批已把两条覆盖块移进各自子树（`tools/fix_visual_overrides.py`）。

## 三、测试

新增 `tests/run_stage26_p1b.gd`：44 项，覆盖

- 房间层次：`RoomShell` 存在、层数 ≥ 20、墙面/墙裙/地板/砖缝/墙脚/四角层齐全、压在角色之下；旧墙带与旧地板已移除；只有一个 `CanvasModulate` 且仍是 P0 冷色基线；`PostFX` 仍在。
- 交互物：25 个交互物全部挂到提示节点、每个 4 个括角且无碰撞、初始 `normal` 且 alpha≈0；**普通状态下每个当前可见的交互物都有 ≥200px² 的可见轮廓**；没有任何交互物还在用琥珀方块（颜色阈值判定）。
- 提示不改交互：切 `normal`/`near`/`target` 不改 `current_interactable`、不改 `nearby_interactables` 数量；日志仍能触发调查。
- 剧情可见性（真实流程，不手动打开节点）：未到 stage21 时打印机/电脑隐藏、未到 stage22 时第二把椅子隐藏；`stage21_controller.begin()` 之后打印机按剧情出现且进入 target。
- 基础回归：分组未变、AudioManager 在、玩家仍能移动。

全量：12 套 **366 项全绿**（原 322 项 + 新增 44 项）。

## 四、截图

`docs/screenshots/stage26-p1b/`：

- `p1b-room-before.png` / `p1b-room-after.png`：同一角度、1280×720 的房间层次对照
- `p1b-logbook-before.png`（琥珀方块）/ `p1b-logbook-normal.png` / `p1b-logbook-near.png` / `p1b-logbook-target.png`
- `p1b-monitor-normal.png` / `p1b-monitor-target.png`
- `p1b-door-target.png`：其它交互物（值班室门）保持原有美术，只是多了括角

拍摄脚本 `tools/shot_p1b.gd` **不再临时打开任何剧情资产**，画面就是真实剧情状态（stage1）。

## 五、已知遗留

- 走廊与地下室仍是 P0 的墙带 + 单色地板，本批只做值班室。
- 162 项之外的历史覆盖缺口（13→14 衔接、地下室整链、主菜单到结局）仍在。
- 正式音效素材、存档系统、CRT Shader 均未开始。
