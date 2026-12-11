# 第二十六阶段 P0 五项交付记录

执行范围：只改呈现层（`scenes/*.tscn`、`theme/`、`assets/fonts/`、`shaders/`、`project.godot` 的 `[gui]` 段）。
`GameState`、阶段控制器、`interaction_router`、`AudioManager` **一行未动**。

## 一、字体与许可

| 用途 | 字体 | 版本来源 | 许可 | 落点 |
|---|---|---|---|---|
| 正文 / 对白 / 菜单 | Noto Sans SC（可变字重） | `github.com/google/fonts` ofl/notosanssc | OFL 1.1 | `assets/fonts/NotoSansSC-Variable.ttf`（17.7 MB） |
| 监控 HUD / 终端 / 名单 / 时间码 | JetBrains Mono Regular | `github.com/JetBrains/JetBrainsMono` | OFL 1.1 | `assets/fonts/JetBrainsMono-Regular.ttf`（264 KB） |

两份许可证原文一并提交：`assets/fonts/NotoSansSC-OFL.txt`、`assets/fonts/JetBrainsMono-OFL.txt`。
Noto 的中文字形做了 fallback 链（缺字回落到等宽），避免出现豆腐块。

## 二、Theme：唯一风格来源

`theme/main.tres` 由 `tools/make_theme.gd` 生成（脚本建资源再 `ResourceSaver` 落盘，保证格式与类型变体注册一定合法；改样式改脚本重跑即可，不手抠 `.tres`）。

- 全局：`default_font` = Noto Sans SC、`default_font_size` = 18
- `Label`：正文色 `#DBE3ED`，1px 暗色投影（深色底上不糊边）
- `RichTextLabel`：`normal/bold/italics` = Noto，`mono_font` = JetBrains Mono
- `Button`：Noto 20，悬停琥珀、按下更深
- 类型变体：
  - `MonoLabel`（等宽 15，`#A8DBC7`）——监控时间码、人数、状态、编号、小标签
  - `MonoRich`（等宽 16）——终端 / 报告 / 名单 / 档案整块正文
  - `HintLabel`（等宽 14，琥珀 `#FAC75C`，3px 描边）——所有 `*Hint` 交互提示
  - `NoticeLabel`（正文 20，琥珀，4px 描边）——电话在响、门外有人这类需要一眼看到的提示

通过 `project.godot` 的 `gui/theme/custom` 挂全局。**没有在 109 个文本节点上逐个改字号**：家族、颜色、描边、变体全在 Theme 里；各节点原有的手调字号保留（那是布局调过的），字号收敛到 Theme 的尺度表放到 P1 排版阶段做。

实际套用：`office` 56 个节点、`empty_hallway` 3 个节点命中变体（`basement` / `main_menu` 的节点本来就没有技术标签）。

## 三、五项验收

| 项 | 做法 | 结果 |
|---|---|---|
| 26.1.1 字体 + Theme | 见上；中文与西文都走同一套 | 通过（截图 4「值班电话」面板为中文实测） |
| 26.1.2 房间铺满 | `office` / `basement` 新增 `VoidBackdrop`（-40~1320×760，`z_index=-20`）+ 四条 `WallBand*` 墙裙；`empty_hallway` 本来就有越界背景，未动 | 通过（1280×720 无灰边） |
| 26.1.3 环境光基线 | 值班室 `RoomLighting` 由纯白 `(1,1,1,1)` 改为 `(0.68,0.74,0.86)`；地下室新增 `RoomLighting` `(0.56,0.6,0.7)`；走廊由 `(0.62,0.64,0.68)` 收到 `(0.58,0.6,0.66)` | 通过 |
| 26.1.4 Vignette + 颗粒 | 新 `shaders/vignette_grain.gdshader`：暗角 + 极慢呼吸 + 逐帧颗粒，无贴图纯数学；四个场景各挂一层 `PostFX`（`CanvasLayer` + 全屏 `ColorRect`，`mouse_filter=2`），插在所有 UI 层之前，所以 UI 文字不参与暗角 | 通过 |
| 26.1.5 交互提示统一 | `*Hint` 全部走 `HintLabel`（等宽琥珀 + 描边），`*PhoneHint` 走 `NoticeLabel` | 通过（走廊 `E-RETURN`、面板 `关闭 [ESC]`、`电话正在响铃……` 样式一致） |

`PostFX` 的层序：`CanvasLayer` 默认 layer=1，插在 `GameClock` / `BasementUI` / `HallwayUI` 之前，因此世界被压暗、UI 保持清晰。

## 四、截图对比（同角度 1280×720）

图片已随仓库提交，在 `docs/screenshots/stage26-p0/`：

| 场景 | 改前 | 改后 |
|---|---|---|
| 值班室 | `before-office.png` | `after-office.png` |
| 走廊 | `before-hallway.png` | `after-hallway.png` |
| 地下室 | `before-basement.png` | `after-basement.png` |
| 主菜单 | `before-menu.png` | `after-menu.png` |
| 中文 UI 实测 | — | `after-ui-cn.png` |

`before-*` 是 `d4abb17`（P0 之前）的渲染，`after-*` 是 `eedd7e3`（P0 之后）的渲染，都是场景加载后定帧 1.2–1.4 秒抓的初始状态，没有手动摆位、没有后期处理。

重拍命令（`tools/shot_scene.gd`）：

```powershell
$g = "E:\Godot\Godot_v4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe"
& $g --path . --resolution 1280x720 --quit-after 400 --script res://tools/shot_scene.gd -- res://scenes/office.tscn E:/Godot/v26b_office.png 1400
& $g --path . --resolution 1280x720 --quit-after 400 --script res://tools/shot_scene.gd -- res://scenes/main_menu.tscn E:/Godot/v26b_menu.png 1200
```

## 五、回归

Godot 4.7.2 headless，10 套 262 项，**全绿**：

| 测试 | 结果 |
|---|---|
| run_story_walk / run_story_walk_late / run_stage20_smoke / run_interaction_router | OK |
| run_audio_system | 28 passed |
| run_game_state_reset | 14 passed |
| run_scene_restore | 47 checks |
| run_stage21 / run_stage22 / run_stage23 | 43 / 39 / 46 checks |

`office.tscn` 编译干净，尾部仍是既有的良性 `2 ObjectDB instances were leaked`（`--quit-after` 秒退时空调音未释放）。

## 六、还差的（P1 接着做）

1. 家具仍是纯色方块，`Player` 仍是 20×24 矩形，无朝向无影子 —— 清单第 6–9 项
2. 监控 `FeedGrid` 仍是 0.06 alpha 纯色块，噪点靠 `modulate.a` 闪烁 —— 需要 `crt.gdshader`（第 10–13 项）
3. 字号收敛：109 个节点里仍有大量 7–64 的手调字号，P1 排版阶段按 Theme 尺度表收口
4. 走廊 / 地下室的纵深结构（第 14–16 项）
