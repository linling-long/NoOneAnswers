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
