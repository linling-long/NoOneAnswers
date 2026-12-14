# 截图目录说明

这里的 PNG 是各阶段视觉验收的实机渲染，用来做改动前后的对照，不是宣传素材。

## stage26-p0

第二十六阶段 P0 五项（字体 / Theme / 铺满 / 光照 / 后处理 / 提示统一）的前后对比。

- `before-*`：P0 之前（`d4abb17`）的渲染
- `after-*`：P0 之后（`eedd7e3`）的渲染
- `after-ui-cn.png`：中文实测，同时验证 `HintLabel` / `NoticeLabel` 与面板正文

拍摄条件统一：1280×720、场景加载后定帧 1.2–1.4 秒的初始状态，不手动摆位、不做后期。

重拍（在项目根目录执行）：

```powershell
$g = "E:\Godot\Godot_v4.7.2-stable\Godot_v4.7.2-stable_win64_console.exe"

# 单场景定帧截图
& $g --path . --resolution 1280x720 --quit-after 400 `
     --script res://tools/shot_scene.gd -- `
     res://scenes/office.tscn docs/screenshots/xxx.png 1400
```

注意：`shot_scene.gd` 走的是真实渲染管线，**不能加 `--headless`**（headless 下抓不到画面）。

## stage26-p1

第二十六阶段 P1 第一批（值班室家具 / 玩家朝向 / 玩家影子）。这批截图需要临时摆位和放大，用专用脚本拍：

- `p1-before-office.png`：本批改动前的值班室全景（与下面同一场景、同一分辨率）
- `p1-office-furniture.png`：家具接入后的全景，玩家站在房间左侧朝右
- `p1-desk-closeup.png`：值班桌 2 倍特写，看桌面、电脑、打印机、椅子、电话的层次
- `p1-player-up/right/down/left.png`：玩家四方向朝向，3.2 倍跟拍

`shot_p1.gd` 会临时打开 `EmployeeComputer` / `EmployeePrinter` / `SecondChair`（剧情里它们要等 stage21/22 才现形），并临时隐藏 `SeatedFigure` 与 `PrinterLabel` / `ComputerLabel` 这些剧情专用资产，只为看清家具本身。

```powershell
& $g --path . --resolution 1280x720 --quit-after 900 `
     --script res://tools/shot_p1.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-p1"
```


## stage26-p1b

第二十六阶段 26.2.1（房间视觉层次 + 交互物视觉统一）。

- `p1b-room-before.png` / `p1b-room-after.png`：同一角度房间层次对照
- `p1b-logbook-before.png`：改造前还是 40x40 琥珀方块
- `p1b-logbook-normal/near/target.png`：值班日志的普通 / 靠近 / 当前目标三态
- `p1b-monitor-normal/target.png`：监控显示器的普通 / 当前目标态
- `p1b-door-target.png`：其它交互物只多括角，本体美术不变

这批截图不临时打开任何剧情资产，拍的是真实 stage1 画面。

```powershell
& $g --path . --resolution 1280x720 --quit-after 1200 `
     --script res://tools/shot_p1b.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-p1b"
```

## stage26-crt

第二十六阶段 26.2.5（监控画面 CRT Shader）。

- `crt-off.png` / `crt-on.png`：监控面板全屏，`crt_enabled` 关 / 开的同角度对照
- `crt-anomaly.png`：CAM 01 内两个人影，验证异常轮廓在 CRT 下仍可辨
- `crt-timecode.png`：时间码 + 标签在 CRT 开启时保持清晰

`shot_crt.gd` 会手动 `show()` `MonitorSystem`（平时由剧情事件打开），并于异常图临时打开第二个人影，只用于证明 shader 的渲染效果，不作为剧情流程验收证据。

```powershell
& $g --path . --resolution 1280x720 --quit-after 1400 `
     --script res://tools/shot_crt.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-crt"
```


## stage26-p131

第二十六阶段 26.3.1（走廊视觉收尾）。

- `p131-hallway-before.png` / `p131-hallway-after.png`：同角度全景对照
- `p131-hallway-walk.png`：正常行走状态（朝右）
- `p131-hallway-walk-far.png`：远端压暗区特写，确认玩家仍可辨认
- `p131-door-target.png`：门前近景，门框 / 门槛阴影 / target 态括角
- `p131-corner-detail.png`：左上墙角近景
- `p131-lamp-detail.png`：灯槽与灯管近景

改前图由 `shot_scene.gd` 在改动前的场景上拍，与改后图同分辨率、同定帧时间。

```powershell
& $g --path . --resolution 1280x720 --quit-after 1800 `
     --script res://tools/shot_p131.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-p131"
```

## stage26-p132

第二十六阶段 26.3.2（地下室视觉收尾）。

- `p132-basement-after.png`：全景，冷灰绿 RoomShell
- `p132-basement-walk.png`：正常行走状态
- `p132-monitors.png`：监控墙近景，CAM 03 target 态
- `p132-cam04-anomaly.png`：CAM 04 激活异常（红屏 + SUBJECT DETECTED）
- `p132-corner-detail.png`：左下墙角近景（临时关暗角读层，不代表实际观感）

改前基线可用 `git show 0b2281b:scenes/basement.tscn` 恢复后用 `shot_scene.gd` 补拍。

```powershell
& $g --path . --resolution 1280x720 --quit-after 1800 `
     --script res://tools/shot_p132.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-p132"
```

## stage26-p133

第二十六阶段 26.3.3（主菜单与结局视觉收尾）。

- `p133-menu.png` / `p133-menu-focus-exit.png`：主菜单默认态与键盘焦点态
- `p133-decision.png`：stage23 决策面板（真实 open_decision 打开）
- `p133-ending-a.png`：结局 A（EMPLOYEE STATUS: ACTIVE）
- `p133-ending-b.png`：结局 B（EMPLOYEE #002）
- `p133-ending-b-call.png`：结局 B 第二屏（INCOMING CALL，真实 E 键推进）

结局与决策图全部走真实剧情路径（open_decision -> choose_*_ending），不手动改 UI 可见性。

```powershell
& $g --path . --resolution 1280x720 --quit-after 2400 `
     --script res://tools/shot_p133.gd -- "D:/Games/NoOneAnswers/docs/screenshots/stage26-p133"
```
