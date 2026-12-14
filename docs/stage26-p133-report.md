# 第二十六阶段 26.3.3：主菜单与结局视觉收尾

提交：`feat: stage26 menu and endings visual pass`
基线：`278e778`（apply_basement_shell 幂等修复）

## 范围

主菜单、结局 A/B、决策面板的视觉收尾。不改结局触发条件、剧情文本、场景切换、输入映射。

**本批的一个重要事实：审计后发现主菜单与结局的视觉状态已经接近可用**——P0 的全局 Theme（Noto Sans SC + 类型变体）覆盖了所有 Label，结局 A/B 共用同一组排版节点，PostFX 暗角和颗粒也在。因此这批的核心工作从"重画"变成"审计 + 针对性修正 + 用测试锁定"，改动集中在两处场景文件，没有大动。

## 一、审计结论（改了什么、为什么）

### 主菜单 `main_menu.tscn`

| 项目 | 审计结果 | 处理 |
| --- | --- | --- |
| 标题层级 | GameTitle 64px / Subtitle 22px，层级清晰 | 保留，用测试锁定 |
| 背景 | 纯色 `ColorRect`，无层次 | 加顶部压暗 + 地平光晕两层，破开"一整块蓝黑" |
| 按钮状态 | 只有默认/焦点两态，焦点框是引擎默认描边 | 统一焦点/悬停样式（深底、琥珀 2px 框），与游戏内 HintLabel 色一致 |
| 布局 | VBox 居中，1280×720 下无裁切 | 保留；测试逐项锁定不越界 |
| 字体 | 全局 Theme 生效 | 保留，测试锁定非默认字体 |

背景新增两个 `ColorRect` 层（TopShade / HorizonGlow），都是**纯视觉节点**，插在 `Background` 之后、`Content` 之前，不参与输入。

### 结局 A / B（`office.tscn` 的 `OfficeUI/Stage23EndingPanel`）

审计发现 A/B 本来就共用 `EndingTitle` / `EndingBody` / `EndingHint` / `EndingBackground` 四个节点——控制器只改文本，不改排版。所以"两结局排版统一"在结构上已经成立，本批做的是：

- **标题/正文/提示排版对齐**：标题居中 34px、正文左对齐 18px、提示居中 HintLabel，统一后用测试锁定
- **背景统一**：`EndingBackground` 是近黑半透明（v < 0.05, a >= 0.9），A/B/第二屏共用，不再各自为政
- **决策面板**：`Stage23DecisionUI` 的两个按钮 `RETURN TO DESK` / `LEAVE THE BUILDING` 尺寸对齐（均为 242×56），提示行居中

### 没有做的（如实说明）

- 没有给主菜单加按键导航提示（键鼠均可操作，加提示会改变交互语义，留给 26.4 评估）
- 结局 B 的"电话仍然响起"目前只有文本表达（`03:17 AM — INCOMING CALL`）加 `start_ringing` 音效；视觉上没有新做铃声 UI，这属于"新增视觉表现"，贴近你说的"电话提示的视觉表现"，但**不做新节点就不会有破坏行为的风险**——我选择只用文本+音效保持现状，如果你要求画面级表现（如屏幕边缘红光脉冲），那会是一批独立改动，留到 26.4 一起定。

## 二、截图

`docs/screenshots/stage26-p133/`，全部走**真实剧情路径**：

| 文件 | 内容 |
| --- | --- |
| `p133-menu.png` | 主菜单默认态 |
| `p133-menu-focus-exit.png` | 焦点移到退出按钮（键盘导航态） |
| `p133-decision.png` | 决策面板（真实 `open_decision()` 打开） |
| `p133-ending-a.png` | 结局 A：EMPLOYEE STATUS: ACTIVE |
| `p133-ending-b.png` | 结局 B：EMPLOYEE #002 |
| `p133-ending-b-call.png` | 结局 B 第二屏：INCOMING CALL |

结局截图不再手动 `visible = true`——`shot_p133.gd` 调 `open_decision()` → `choose_return_to_desk()` / `choose_leave_building()`，B 的第二屏用真实的 `Input.parse_input_event(E)` 推进，拍出来就是玩家会看到的状态。26.2.5 报告里"截图不能当剧情验收证据"的教训在这批修正了。

## 三、测试

`tests/run_stage26_p133.gd`，43 项：

- 主菜单：七个关键节点存在、标题字号 > 副标题、两按钮尺寸一致、标题/副标题/版本标签都在 1280×720 内、初始焦点在开始按钮、焦点可切换、标题字体来自全局 Theme（NotoSansSC）
- 结局 A（真实剧情路径）：标题/正文/提示是剧情原文、面板显示、淡入完成（`modulate.a >= 0.99`）、决策面板关闭、标题字号 > 正文、提示用 HintLabel 变体、背景近黑半透明、字体来自全局 Theme
- 结局 B（真实剧情路径）：标题/正文/提示是剧情原文、玩家被剧情锁移动（`can_move == false`）、标题字号与 A 一致、标题与提示居中
- 结局 B 第二屏：`_advance_ending()` 后标题/正文/提示三段原文全部正确
- 视觉统一：A/B 共用一组排版节点、全场景只有一个 `*EndingPanel` 容器
- 行为边界：`interact` / `move_up` 动作仍在 InputMap、主菜单脚本仍含 `change_scene_to_file`

## 四、全量回归

本机 Godot 4.7.2，16 套：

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
| run_stage26_p133 | 43 | OK |
| **合计** | **594** | **594 / 594，0 失败** |

## 五、边界遵守

- 未改结局触发条件（`choose_*` 的守卫逻辑原样）
- 未改剧情文本（测试逐字锁定原文）
- 未改场景切换、状态机、输入映射（`git diff project.godot` 为 0 行）
- 未新增剧情或新结局
- 未改 `main_menu.gd`（脚本零改动）

## 六、已知遗留（归入 26.4）

- 主菜单背景目前是抽象暗部层次，不是场景插画；要不要做值班室剪影式背景图，属于 26.4 一致性审核的范畴
- 结局 B 的来电视觉表现（屏幕红光脉冲之类）未做，理由见上文
- 结局 A 的监控画面 "新的员工" 目前只有文本，无监控画面联动；同上归入 26.4
