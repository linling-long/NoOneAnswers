# 《03:17 AM》技术整理阶段 · 第一步

## 一、审查结论：office.gd 现状

| 指标 | 数值 |
| --- | --- |
| 行数 | 2386 |
| 成员变量 | 234（其中 52 个带 `stageN_` 前缀：14→7、15→8、16→9、17→10、18→7、19→7、20→3、9→1） |
| 函数 | 67（16 个带 stage 号，其余 51 个按功能散落命名） |
| 自定义信号 | 0（内部推进全靠直接调用 + 布尔 flag） |
| 已抽出的控制器 | 9 个（player_echo / monitor_anomaly / photo_anomaly / monitor_double_anomaly / phone_future_event / call_history_event / time_loop_event / second_employee_event / shift_change_event） |

结论：**"控制器 + setup(refs) + stage_finished 信号"这套模式在第十八至二十阶段已经被验证可行**（控制器自己跑多幕时序、自己轮询 E、自己 emit 结束信号），office.gd 只需要接线。所以重构不是推倒重做，而是把一至十七阶段套进同一套已经跑通的模式。

## 二、三个必须处理的热点

| 位置 | 行数 | 问题 |
| --- | --- | --- |
| `_ready()` 321–625 | 305 | 初始化 + 40 多个节点 hide + 9 个控制器 setup 全挤在一起，任何阶段加节点都要改它 |
| `_on_loop_dialogue_finished()` 956–1151 | 196 | 一条 20 多分支的 `if / elif` 长链，靠 `xxx_dialogue_pending` 布尔 flag 判断"这段对白是谁的"，新增阶段必须往链条里插分支 |
| `_on_player_interactable_used()` 662–780 | 120 | 40 多个 `is_in_group()` 顺序判断，顺序错一个就静默失效（第十九、二十阶段都踩过） |

还有一个隐性债务：前十三阶段的变量命名不成体系（`loop_dialogue_stage`、`record_name_stage`、`archive_investigated`、`id_date_stage`……），这些是"状态机编号"而不是布尔，迁移时不能无脑搬到 Autoload。

## 三、目标结构

```
NoOneAnswers/
├── autoload/
│   ├── game_state.gd          跨场景持久状态（阶段完成标记、换班选择、存档点）
│   ├── story_config.gd        固定剧情资料（姓名、编号、日期）
│   └── audio_manager.gd       音效/环境音播放与总线音量
├── scripts/
│   ├── office.gd              只做场景初始化、节点引用、路由注册、控制器启动
│   ├── stages/
│   │   ├── stage14_controller.gd ... stage20_controller.gd
│   └── systems/
│       ├── interaction_router.gd   group → Callable 路由表
│       └── monitor_manager.gd      监控画面统一状态（CAM 标签/时间戳/显示隐藏）
└── assets/audio/{ambience,phone,paper,printer,stamp,horror}
```

状态归属原则（关键，不要一刀切进 Autoload）：

- `GameState`：跨场景必须活的——`shift_decision`、`returning_from_door_317`、`stage14_entered/returned_from_hallway`、`stage18_finished`…以及新增的 `stage_done` 位图。
- 阶段控制器：只在本阶段有效的——动画进度、`dialogue_pending`、`inspect_count`、面板页码。
- `office.gd`：只保留节点引用和"什么时候启动哪个控制器"。

## 四、迁移表

| 现状（office.gd） | 目标 | 迁移动作 |
| --- | --- | --- |
| `_on_loop_dialogue_finished` 全链 | 删除 | 改 `_play_dialogue_with(lines, Callable)`：一次只挂一个回调，播完回调自己；控制器内部各自处理 |
| `_on_player_interactable_used` 40 分支 | `interaction_router.gd` | 启动时 `router.register("second_chair", ctrl.inspect_chair)`，查表调用，未命中再走普通调查 |
| `_ready` 里的 hide/setup 段 | 各控制器 `setup()` + `reset()` | office 只传 refs；控制器自己管自己的节点显隐 |
| 阶段 7–13（loop / name clues / monitor anomaly / door figure / id / archive / file02 / photo） | `stage07..13_controller.gd` | 拆 7 个控制器，每个约 60–120 行；`*_dialogue_pending` 全部变成控制器私有 |
| 阶段 14（走廊门 + 返回） | `stage14_controller.gd` | 保留 `GameState.stage14_*`；修掉"重载 office 导致进度归零"的遗留隐患（把完成标记收进 GameState） |
| 阶段 15–17 | `stage15/16/17_controller.gd` | 已经有一半逻辑在 `monitor_double_anomaly` / `phone_future_event` / `call_history_event` 里，只搬 office 侧的分支 |
| 阶段 18–20 | 已就位 | `time_loop_event.gd`、`second_employee_event.gd`、`shift_change_event.gd` 重命名到 `stages/` 并改名 `stage18/19/20_controller.gd` |
| 234 个变量 | 三处 | 跨场景→GameState；阶段内→控制器；节点引用→office `@onready` |

## 五、执行顺序（每步一个 commit，每步都跑回归）

1. **备份与基线**：`git tag tech-refactor-base`；把第二十阶段那份断言脚本固化成 `tests/run_stage20.gd`（两分支共 40 项断言），作为后续每一步的回归门槛。
2. **拆对白分发（收益最大、风险最低）**：引入 `_play_dialogue_with(lines, cb)`，把 196 行 if/elif 链一次拆空。此步不动任何剧情表现。
3. **交互路由表**：`interaction_router.gd` + 全部 group 注册，删掉 40 分支。
4. **按阶段倒序拆控制器**：20→19→18（已就位，先搬目录改名）→17→16→15→14→13→12→11→10→9→8→7。每个阶段：搬函数、搬变量、删 office 里的残留、跑回归、提交。
5. **GameState 整理**：加 `stage_done` 字典与 `shift_decision`（已有），office 里旧的 flag 先双写兼容，确认无引用后删除。
6. **AudioManager**：4 条总线（SFX / Ambience / Phone / Horror）+ 4 个播放器，先接 P0 的八项（电话铃、接听、挂断、纸张翻面、打印机启动、打印纸、盖章、交互提示），再补环境音与恐怖音。
7. **全流程回归**：主菜单 → 地下室 → 317 门 → 空走廊往返 → 15/16/17 → 18 → 19 → 20 两分支。

## 六、验收标准

- `office.gd` 降到 600 行以内，且不再包含任何阶段时序（`grep stage` 只剩控制器启动与 refs）。
- `_on_loop_dialogue_finished` 与 `_on_player_interactable_used` 的巨型分支消失。
- 每一步回归脚本全绿；第二十阶段两分支仍分别写入 `GameState.shift_decision`。
- 音效：八项 P0 全部有声音，且 SFX / Ambience 音量可独立调节。
- 无新增红色报错、无重复 `connect`、切场景后状态不丢。

## 七、风险

- 第十四阶段"返回值班室"靠 `change_scene_to_file` 重载整个 office，一旦把进度搬进 GameState 而漏字段，会表现成"剧情从头开始"。这一项要在第 5 步单独测一遍往返。
- 控制器越多，`_ready` 里 `setup()` 顺序越敏感（引用别的控制器时）。约定：控制器之间不互相持有，全部通过 office 或信号。
- 音效资源未定，接入时先用占位音频（同长度静音/简单合成），避免卡在素材上。