# 第二十四 / 二十五阶段验收记录

验收基准：`origin/main` 的 `dfd7900`（PR #1 合并后）＋ 分支 `fix/regression-followup` 上的后续修复。
所有结论都是在 Godot 4.7.2 里实际跑出来的，不是读代码推断。

## 一、第二十四阶段：重构与技术债务

### 1. 引用完整性：通过

| 检查 | 方法 | 结果 |
|---|---|---|
| 场景节点引用是否悬空 | `tools/audit_refs.py` 解析 `$Node/Path` 与场景节点表 | 4 个场景 0 处悬空（office 316 个节点） |
| 控制器 `setup()` 字典键是否对齐 | `tools/audit_setup.py` 比对调用方字面量与控制器 `refs.get("…")` | 13 处 setup 全部零缺失、零多余 |

两个脚本都可以随时重跑，建议以后每次加阶段前跑一遍——`refs.get()` 拿不到键只会返回 null，不会编译报错。

### 2. 死引用与兼容层：可以清理（P2）

`office.gd` 里这些成员声明之后没有任何读取：

- `monitor_feed`（`$MonitorAnomaly/MonitorFeed`）、`monitor_feed_01`（`$OfficeUI/MonitorSystem/CameraFeed01`）
- `stage15_started` / `stage15_monitor_finished` / `stage15_phone_unlocked` / `stage15_phone_answered` / `stage15_final_record_shown`
- `stage16_started` / `stage16_call_attempted` / `stage16_note_revealed` / `stage16_finished`
- `stage17_started` / `stage17_history_opened` / `stage17_clock_frozen` / `stage17_fake_call_started` / `stage17_finished` / `stage17_record_open`

后三组是"只读别名，方便老代码和测试继续按原名字读"，但仓库里已经没有任何调用方（测试也不用），属于历史遗留。
另外 `basement.gd` 的 `camera_01/02/03`、`second_employee_figure.gd` 的 `body` 也是同类。

`StoryConfig.name_revealed` 单独说一下：它在第八阶段被置 true、在新游戏入口被重置、`run_game_state_reset` 也在断言，但**没有任何地方读取它来改变表现**——三处线索（`investigated_clues`）本身是有消费方的（`all_name_clues_investigated()` 决定第八阶段那通电话），所以线索玩法没坏，只是这个旗标目前是个只写不读的标记。要么给它接一个"姓名是否显示"的表现，要么删掉。

`employee_name` 是常量 `ALEX MORGAN`，在第一帧就被 `_prepare_initial_text()` 写进证件，而场景默认文本是 `NAME: [REDACTED]`——也就是说玩家一进门就知道名字，"靠线索拼出名字"的设计在观感上没有落地。

### 3. office.gd 职责：确实过载

1393 行、48 个函数，同时承担六件事：场景装配、交互路由、13 个阶段的开场/结束钩子、对白调度、音频控制、主菜单出口。它没有出错，但每加一个阶段都要在这个文件里追加两处（setup + 结束钩子）。

建议（不急着做）：把"阶段推进链"抽成 `StageFlow`（谁结束 → 谁 begin），把场景节点引用集中到一个 `SceneRefs` 数据对象，office 只保留装配与转发。

### 4. 阶段控制器接口有四种风格

| 风格 | 文件 | 有 `active()` | 有 `begin()` | 有 `_restore()` | 结束方式 |
|---|---|---|---|---|---|
| A | stage21 / stage22 | 有 | 有 | 有 | 注入 `on_finished` Callable |
| B | second_employee_event(19) / shift_change_event(20) / time_loop_event(18) | 无 | 有 | 无 | `signal stage_finished` |
| C | stage07 / stage11 / stage14 / stage15 / stage16 / stage17 | 无 | 无 | 无 | 场景里各自结算 |
| D | stage23 | 有 | 有 | 无（用 `setup_return_room()` 代替） | 注入 `on_finished` |

只有 A 组支持"重进场景恢复"。这就是最近三个 bug 全部出现在 21–23 阶段的原因——其它阶段没有恢复路径，也就没有这类 bug 可言，但同样意味着那几段目前**不能安全地跨场景继续**。

### 5. 本轮新发现并已修复：第二十一 → 二十二阶段的窄窗口

`stage21._restore()` 在 `stage21_finished` 为真时直接返回（本轮早先的改动），而 `stage22.begin()` 只有在 `_on_stage21_finished()` 被调用时才发生。如果出现"第二十一阶段已标记结束、第二十二阶段还没开场"的状态（存档/重进/将来接存档系统时很容易造出来），玩家会回到一个空房间，第二十二阶段永远不会开始。

已在 `office._setup_stage22()` 末尾补幂等兜底，与之前 `_setup_stage23()` 的写法一致：

```gdscript
	# 第二十一阶段已经演完、第二十二阶段却没接上（重进场景的窄窗口）：补一次开场
	if GameState.stage21_finished and not GameState.stage22_started:
		stage22_controller.begin()
```

### 6. 新增测试：断点恢复回归（`tests/run_scene_restore.gd`，47 项）

之前**没有任何测试**覆盖"演到一半离开值班室再回来"，而 21/22 阶段的电话恢复、阶段收尾都在这条路径上。现在覆盖：

| 场景 | 断言要点 |
|---|---|
| A 第二十一阶段中段（名单印完、电话在响）重进 | 控制器仍 active；铃声重新响起；提示文字重新挂上；三个道具仍可交互；监控关着；连续两次重进铃声不被重启 |
| B 第二十一阶段已结束重进 | 道具不再出现；不响铃、不弹提示；`stage21_final_printed` 补齐 |
| B2 21 结束 / 22 未开场的窄窗口 | 第二十二阶段被补开场；椅子上的东西出现；21 的道具没回来 |
| C 第二十二阶段中段（员工证已露）重进 | 人影已消失、身后人影在、墙上影子在、员工证与两份日志在；铃声与提示恢复 |
| D 第二十二阶段已结束重进 | 椅子/两个人影/影子全部收干净；员工证保留；铃声不再响；第二十三阶段自动开场 |
| E 走廊尽头那间重进 | 员工证收起、桌后的人与名单在、玩家在门口、`return_room` 标记被消费、恐怖音层在播 |

## 二、第二十五阶段：AudioManager 与音效内容

### 1. 管理系统：可以验收

- 播放器池 6 个，短音效可叠加；满载按真实开播时间淘汰
- 环境音两层各自持有一条 Tween，淡出未完成时重新进入不会把声音停死
- 铃声幂等；`stop_all()` / `_exit_tree()` 统一遍历"池 + 电话 + 环境 + 恐怖"共 9 个播放器
- 音量设置写入 `user://settings.cfg`

### 2. 素材：全部是占位音，不能验收

`assets/audio/` 现有 15 个 wav（11 个 SFX、1 个铃声、3 个环境音层），全部由 `tools/gen_placeholder_audio.py` 合成，时长几十 KB 级别的正弦/噪声。文件存在、能播、能循环，但**不是成品音效**。

### 3. 声音覆盖缺口（都要在正式素材阶段补）

全仓库 68 处音频调用，分布情况：

| 场景/事件 | 现状 |
|---|---|
| 空调底噪、恐怖音层、走廊风声 | 有 |
| 电话（响铃/接起/挂断） | 有，覆盖 5 个阶段 |
| 打印机启动/走纸、盖章、翻纸、椅子移动、开门、灯灭、广播 | 有 |
| **玩家脚步** | **完全没有**（`player.gd` 里没有任何音频调用） |
| **关门 / 锁门** | 只有 `door_open`，没有关门 |
| **地下室整段** | **`basement.gd` 里 0 处音频调用** |
| **主菜单** | 无任何声音 |
| 心跳 / 呼吸 / 耳鸣（恐怖段落） | 无 |
| 结局 B（走出大楼） | 只有 `door_open` + `lights_out` |

## 三、存档与设置（第二十七阶段的现状）

- 存档：**不存在**。全仓库只有 `AudioManager` 用了 `ConfigFile`（音量），没有任何进度序列化。
- 设置：主菜单只有一个音量滑块；没有音效/音乐/环境音分轨、没有字幕开关、没有语言切换、没有亮度。
- 因为没有存档，"退出重进"目前只能靠 `GameState` 在内存里的状态，重启进程即全部丢失。

## 四、回归清单（当前 10 套，262 项断言，全绿）

| 测试 | 覆盖 | 项数 |
|---|---|---|
| run_story_walk | 第一至十三阶段通道 | 20 |
| run_story_walk_late | 第十四至十八阶段通道 | 11 |
| run_stage20_smoke | 第二十阶段装配 | 5 |
| run_interaction_router | 路由表 27 条 | 9 |
| run_audio_system | 播放器池、叠加、淡出竞争、满载淘汰、铃声幂等 | 28 |
| run_game_state_reset | GameState 全字段 + StoryConfig 线索 | 14 |
| run_scene_restore | 21/22/23 阶段断点恢复 | 47 |
| run_stage21 | 第二十一阶段七幕 | 43 |
| run_stage22 | 第二十二阶段七幕 | 39 |
| run_stage23 | 第二十三阶段七幕 + 走廊 + 两个结局 | 46 |

一键跑法：

```powershell
$g = "E:\Godot\Godot_v4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe"
foreach ($s in @("run_story_walk","run_story_walk_late","run_stage20_smoke","run_interaction_router",
                 "run_audio_system","run_game_state_reset","run_scene_restore",
                 "run_stage21","run_stage22","run_stage23")) {
    $o = & $g --headless --path . --script "res://tests/$s.gd" --quit-after 24000 2>&1
    "$s => " + (($o | Select-String -Pattern "RESULT|checks, \d+ failed|SCRIPT ERROR").Line -join " | ")
}
```

## 五、还没覆盖到的（下一轮测试要补）

1. `run_story_walk` 与 `run_story_walk_late` 之间没有连续性：两套各自从设定状态起跑，第 13→14 的换场景衔接没人验。
2. 没有"从主菜单点开始、一路走到结局"的整链测试，也没有两个结局的 A/B 连续验证（stage23 里是直接调 `choose_return_to_desk()`）。
3. 地下室（`basement.gd`）没有任何测试。
4. 第十八至二十阶段的重进恢复没测（它们没有 `_restore()`，属于要先补能力再补测试）。
