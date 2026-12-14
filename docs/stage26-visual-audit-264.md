# 26.4 全项目视觉一致性审计清单

> 生成方式：`tools/audit_visual.gd`（SceneTree 脚本，headless 实例化 4 个场景 + Theme 扫描）+ 人工核对 `theme/main.tres` 原文与运行时截图。
> 原始数据：`docs/stage26-visual-audit-264-data.txt`。
> 原则：以审计、分级、冻结为目标，不为视觉统一扩改场景。

## 一、审计维度结论总表（8 维度 × 5 区域）

| 维度 | 值班室 Office | 走廊 Hallway | 地下室 Basement | 主菜单 Menu | 结局 A/B |
|---|---|---|---|---|---|
| 字体 | P0-1（已修复） | 同左（已修复） | 同左（已修复） | 通过 | 通过 |
| 字号 | P2-5 记录接受 | 通过 | 通过 | 通过 | 通过 |
| 颜色 | P2-6 记录接受 | 通过 | 通过 | 通过 | 通过 |
| 光照 | 通过 (CM 0.68,0.74,0.86) | 通过 (0.58,0.6,0.66) | 通过 (0.56,0.6,0.7) | 无 CM（设计如此） | 共用场景 |
| 交互三态 | 25 prompts 全部 0/0.34/0.90 | 2 prompts 一致 | 7 prompts 一致 | — | — |
| UI 裁切 | 无越界 | 无越界 | 无真实越界（P2-4 假阳性已豁免） | 无越界 | 无越界 |
| 按钮状态 | P1-3（已修复） | — | 1 button 统一 | P1-2/P1-3（已修复） | — |
| 截图真实性 | 真实场景实例化 | 真实场景实例化 | 真实场景实例化 | 真实场景实例化 | 真实剧情路径（26.3.3 已改） |

## 二、问题分级清单

### P0-1 Theme 类型变体字体/字号从未生效（已修复）

- **文件**：`theme/main.tres`（24 处键名）、`tools/make_theme.gd`（24 行参数顺序）。
- **位置**：`font/fonts/<变体>` 与 `font_size/font_sizes/<变体>` 段。
- **现象**：审计数据显示 4 个变体的 `get_font("font", v)` 全部返回 NotoSansSC 默认字体、字号全部 18。26.3 全部批次的界面文字实际由默认字体渲染。
- **根因**：`make_theme.gd` 中 `theme.set_font("MonoLabel", "font", mono)` 前两个参数顺序写反（API 签名为 `set_font(name, theme_type, font)`），存储为 `font/fonts/MonoLabel`（theme_type="font"），正确格式应为 `MonoLabel/fonts/font`。字号同理。
- **修复**：main.tres 24 处键名改写为 `<变体>/<类别>/<属性>`；make_theme.gd 24 行参数交换，保证重跑生成不回退。
- **修复后验证**：
  - MonoLabel → JetBrainsMono 15px；HintLabel → JetBrainsMono 14px；MonoRich → normal_font JetBrainsMono 16px；Button → 20px（见新审计数据）。
  - 中文 fallback 实拍：`tools/check_font_fallback.gd`，HintLabel 中文（"E - 继续"等）由系统字体渲染，无豆腐块；MonoLabel/MonoRich 26+11 处文本全为英文，与等宽字体完全匹配。
  - 受影响的还有：全项目时钟/编号等文本变为等宽（如 office 时钟 03:16 AM），观感正常（见 26.4 基线截图）。

### P1-2 主菜单背景为全屏均匀色，非空间渐变（已修复，26.3.3 证据缺口①）

- **文件**：`scenes/main_menu.tscn`。
- **位置**：`TopShade`、`HorizonGlow` 两个节点。
- **修复**：ColorRect → TextureRect + GradientTexture2D。TopShade 顶部 alpha 0.55 渐变至中部 0；HorizonGlow 底部 alpha 0.4 渐变至 45% 高度以上 0。颜色端点沿用原值。`mouse_filter=2` 保持。
- **验证**：`menu-gradient.png`（26.4 基线截图），顶部压暗下沉、底部地平微光可见。

### P1-3 按钮焦点/悬停样式未落地（已修复，26.3.3 证据缺口②）

- **文件**：`theme/main.tres`。
- **现象**：Button 无 styles 定义，normal/hover/pressed 全为引擎默认样式，focus 是引擎默认白底 75% StyleBoxFlat（此前"琥珀 2px 焦点边框"只是设计意图，未实现）。
- **修复**：新增 3 个 StyleBoxFlat 并挂到 `Button/styles/`：
  - `normal`：bg (0.08,0.09,0.11,0.72)、1px 灰边 (0.42,0.45,0.5,0.75)、2px 圆角、content margin 14/6。
  - `hover`：bg (0.13,0.14,0.16,0.85)、1px 琥珀边 (0.945,0.753,0.302,0.55)。
  - `focus`：无填充、2px 琥珀边框 (0.945,0.753,0.302,0.9)。
- **影响面核查**：OfficeUI/ShiftDecisionUI 的 Approve/Reject 按钮有自己的 `theme_override_styles/normal`（P20 美术化），不受影响；对话"继续 [E]"、检查面板"关闭 [ESC]"、暂停菜单、Stage23 决策按钮此前是引擎默认灰盒，统一进主题属一致性提升。
- **验证**：`menu-focus.png`，"开始游戏"按钮琥珀 2px 焦点边框清晰可见；`tools/check_button_styles.gd` 输出各状态 StyleBoxFlat 参数。

### P2-4 审计脚本 DoorNumber 越界假阳性（已修复脚本）

- **文件**：`tools/audit_visual.gd`。
- **现象**：basement DoorNumber P(-3050,-3034) 被判越界，实际是 317 门 OFF_SCREEN 机制的合法状态。
- **修复**：audit 脚本对 `DoorNumber` 且 y < -1000 豁免。

### P2-5 office 字号分布离散（记录接受）

- **数据**：19 种字号（8~40px），集中在 13px（18 处，家具标签）与 20px（16 处，UI 标题）。
- **结论**：小字号 HUD/家具标签为设计稿要求，不归一化。归一化需改动大量场景节点，违反审计批次的边界约束。

### P2-6 office 硬编码字体颜色 override（记录接受）

- **数据**：约 60 处 `theme_override_colors/font_color`，如监控绿 (0.65,0.118,0.118 红族)、(0.56,0.898,0.6 监控绿)、琥珀 (0.945,0.753,0.302 与 HintLabel 一致) 等。
- **结论**：为各交互物/家具的设计色，与 Theme 色板不冲突；琥珀系值与 Theme 定义一致。接受现状。

### P2-7 场景光照结构（记录接受）

- office/hallway/basement 各 1 个 CanvasModulate，走廊另有 1 盏 PointLight2D（灯槽），basement 无局部光——符合各场景"环境基调 + 少量点光"的设计，无重复/冲突叠加。

### P2-8 make_theme.gd 重跑会丢失 Button stylebox（维护注意项）

- Button 的 3 个 StyleBoxFlat 直接写在 main.tres，`make_theme.gd` 不生成它们。若未来重跑生成脚本需先补齐，或把 stylebox 生成并入脚本。**不阻塞冻结**。

## 三、三个遗留决策（按收益判断）

| 遗留项 | 决策建议 | 理由 |
|---|---|---|
| ① 主菜单值班室剪影 | **不做** | 真渐变后背景已有层次（暗部下沉+地平微光），剪影需新增美术多边形且要考虑与结局画面的复用，收益低。 |
| ② 结局 B 电话屏幕边缘红光 | **不做** | 文本（"电话正在响铃"）+ 音效已传达来电；画面级红光与结局 A 设计语言不一致，且属新增视觉，超出冻结原则。归 26.4 记录。 |
| ③ 结局 A"新的员工"监控联动 | **不做** | 该主题由对话与文本传达；监控联动需动剧情/状态机，触碰"不改结局逻辑"红线。 |

## 四、修复动作汇总（本批改动文件）

| 文件 | 改动 | 性质 |
|---|---|---|
| `theme/main.tres` | 24 处键名修正 + Button 3 个 StyleBoxFlat | P0-1 / P1-3 |
| `tools/make_theme.gd` | 24 行 set_font/set_font_size 参数顺序修正 | P0-1 配套 |
| `scenes/main_menu.tscn` | TopShade/HorizonGlow 改渐变纹理 | P1-2 |
| `tools/audit_visual.gd` | Theme 键名读取修正 + DoorNumber 豁免 + MonoRich normal_font 检查 | 审计工具 |
| `tools/apply_menu_gradient.py` | P1-2 的幂等应用脚本 | 工具 |
| `tools/check_button_styles.gd` / `tools/check_font_fallback.gd` | 验证脚本 | 工具 |

**未触碰**：project.godot、GameState、阶段控制器、interaction_router、AudioManager、Area2D/碰撞、剧情文本。

## 五、冻结条件核对

- [x] 5 区域审计完成（本清单 + 审计数据）
- [ ] 全量 16 套回归通过（另行核对）
- [x] P0 问题解决（P0-1 已修复）
- [x] P1 问题解决（P1-2/P1-3 已修复；P2 记录接受理由）
- [ ] 基线文档 `docs/stage26-visual-baseline.md`
- [ ] 基线截图存档
