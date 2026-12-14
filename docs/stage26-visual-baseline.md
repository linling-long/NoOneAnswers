# 26.4 视觉冻结基线（Visual Baseline — Frozen）

> 本文档是 26 阶段视觉工作的冻结基线：此后除非发现明确显示缺陷，不再改动下列场景的视觉结构。
> 审计依据：`docs/stage26-visual-audit-264.md`；原始扫描数据：`docs/stage26-visual-audit-264-data.txt`。
> 本批回归：16 套 594 项全部通过（0 失败），`project.godot` 零改动。

## 1. 字体规范

| 用途 | 字体 | 文件 |
|---|---|---|
| 默认 / 正文 / 标题 / 按钮 / NoticeLabel | Noto Sans SC (Variable) | `assets/fonts/NotoSansSC-Variable.ttf` |
| 终端 / 日志 / 编号 / 时钟 / HintLabel / MonoRich | JetBrains Mono Regular | `assets/fonts/JetBrainsMono-Regular.ttf` |

- 挂载方式：`project.godot` → `gui/theme/custom = res://theme/main.tres` 全局生效。
- **26.4 修正**：P0 阶段 `make_theme.gd` 的 `set_font(name, type)` 参数顺序写反，导致变体字体此前从未生效；已修正 `theme/main.tres` 24 处键名与生成脚本 24 行。变体字体自本基线起真正生效。
- 中文 fallback：JetBrainsMono 无中文字形，混排中文由系统字体渲染（已实测无豆腐块，见 `docs/screenshots/stage26-264/264-font-fallback.png`）。带中文的变体文本仅 HintLabel "E - 继续" 一处。
- 两字体均为 OFL 许可，已入库。

## 2. 字号规范

| 变体 / 类型 | 字号 |
|---|---|
| default_font_size / Label | 18 |
| Button | 20 |
| MonoLabel | 15 |
| MonoRich (normal/bold/italics) | 16 |
| HintLabel | 14 |
| NoticeLabel | 20 |

- 场景内硬编码 `theme_override_font_sizes`（如 office 家具标签 13px、HUD 小字 8–10px）为设计稿要求的局部层级，**不纳入 Theme，不归一化**。
- 主菜单层级：标题 64 / 副标题 22 / 按钮 20 / 版本 14。

## 3. 颜色规范

| 语义 | 色值 |
|---|---|
| 正文 / Label | (0.86, 0.89, 0.93) |
| 按钮默认字 | (0.90, 0.92, 0.95) |
| 按钮悬停字 | (1.00, 0.86, 0.50) |
| 按钮按下字 | (0.98, 0.78, 0.36) |
| 琥珀提示（HintLabel / Prompt / 焦点边框） | (0.945, 0.753, 0.302) |
| MonoLabel 终端绿 | (0.66, 0.86, 0.78) |
| MonoRich 正文绿 | (0.72, 0.86, 0.80) |
| NoticeLabel 暖黄 | (1.00, 0.84, 0.45) |
| 红色警告族 | (0.651, 0.118, 0.118) 深 / (0.851, 0.235, 0.235) 亮 |
| 监控绿族 | (0.561, 0.898, 0.600) 等 |

- 琥珀色是全项目唯一的"交互提示"语义色：HintLabel、interact_prompt 的 target 态、按钮焦点边框共用同一色相。
- 场景内 `theme_override_colors` 为家具/监控的设计色（审计 P2-6），保留，不迁移。

## 4. 按钮状态规范（Theme `Button/styles/`）

| 状态 | StyleBoxFlat |
|---|---|
| normal | bg (0.08,0.09,0.11,0.72)，1px 灰边 (0.42,0.45,0.5,0.75)，圆角 2，margin 14/6 |
| hover | bg (0.13,0.14,0.16,0.85)，1px 琥珀边 alpha 0.55 |
| focus | 无填充，2px 琥珀边框 (0.945,0.753,0.302,0.9) |
| pressed | 无自定义盒，字色变琥珀 (0.98,0.78,0.36) |

- 例外：OfficeUI/ShiftDecisionUI 的 Approve/Reject 保留 P20 美术化 `theme_override_styles/normal`。
- 实拍证据：`docs/screenshots/stage26-264/264-menu-focus-amber.png`。

## 5. 光照规范

| 场景 | CanvasModulate | 局部光 |
|---|---|---|
| 值班室 office | (0.68, 0.74, 0.86) 冷蓝 | 无（家具自发光层表达） |
| 走廊 empty_hallway | (0.58, 0.60, 0.66) 更冷更暗 | 1 盏 PointLight2D（灯槽） |
| 地下室 basement | (0.56, 0.60, 0.70) 冷灰绿 | 无 |
| 主菜单 / 结局 | 无 CanvasModulate | 无（纯 UI 层） |

- PostFX：`shaders/vignette_grain.gdshader` 暗角+噪点；监控画面另有 `shaders/crt_feed.gdshader`（scanline 0.14 / count 190 / noise 0.045 / chroma 0.0011 / vignette 0.30 / flicker 0.012 / brightness 1.05，`crt_enabled` 直通）。
- **不加第二层全局光照**（26.3.2 已决策）：暗角与场景光照不叠加。

## 6. 场景空间规范

- 三个游戏场景共用参数化 RoomShell：`scenes/components/room_shell.tscn` + `scripts/room_shell.gd`（floor_size / wall_thickness / 调色 / 接触阴影 / 四角 / 端部渐暗全导出）。
  - office：默认参数；hallway：冷调 + 灯槽 + 门框；basement：冷灰绿、墙脚更重、渐暗更弱。
  - 基准参数以 26.3.2 提交 `257d698` 的 basement.tscn 为唯一真值；重建走 `tools/apply_basement_shell.py`（幂等，`--check` 只验不写）。
- 交互提示三态（`scripts/interact_prompt.gd`）：normal 0 / near 0.34 / target 0.90 + 呼吸，全项目 34 个交互物一致（office 25 / hallway 2 / basement 7）。
- 主菜单背景（26.4 定稿）：`TopShade` 顶部 alpha 0.55 → 中部 0；`HorizonGlow` 底部 0.4 → 45% 高度 0（GradientTexture2D）。**不做值班室剪影**（26.4 决策①）。

## 7. 结局 A/B 排版规范

- 两结局共用 `EndingTitle / EndingBody / EndingHint / Background` 四节点，标题/正文/提示层级一致。
- **不做**结局 B 电话红光（决策②）、**不做**结局 A 监控联动（决策③）——26.4 审计结论，理由见审计清单第三节。

## 8. 冻结点约束

自本基线起：
1. 不再向上述场景追加视觉效果，除非修复明确显示缺陷（文字裁切、颜色错用、状态丢失）。
2. 任何视觉改动必须先跑 16 套回归并更新本文件对应条目。
3. `tools/make_theme.gd` 若重跑，需确认 Button styles 段仍在（生成脚本不含 stylebox，见审计 P2-8）。
4. 基线证据截图存于 `docs/screenshots/stage26-264/`；各段重拍命令见 `docs/screenshots/README.md`。

## 9. 本批回归记录

| 套件 | 项数 | 结果 |
|---|---|---|
| run_story_walk / late / stage20_smoke | 20 / 11 / 5 | OK |
| interaction_router / audio / game_state_reset / scene_restore | 9 / 28 / 14 / 47 | OK |
| stage21 / 22 / 23 | 43 / 39 / 46 | OK |
| stage26 p1 / p1b / crt / p131 / p132 / p133 | 60 / 44 / 62 / 56 / 67 / 43 | OK |
| **合计** | **594** | **0 失败** |

> 测试均在开发机 Godot 4.7.2 headless 执行；CI 无 GitHub Actions workflow，远程仓库不承载测试证据。
