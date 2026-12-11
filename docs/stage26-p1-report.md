# 第二十六阶段 P1 第一批：值班室家具 + 玩家朝向 + 影子

## 范围

按审核意见执行"P1 第一批"，只做三件事，不铺开 CRT 监控 Shader：

1. 值班室家具换成可复用组件场景（桌 / 电话 / 电脑 / 打印机 / 椅）。
2. 玩家做出可见朝向。
3. 玩家加与环境光方向一致的影子。

约束遵守情况：未新增剧情阶段；未改 `GameState`、阶段控制器、交互路由、`AudioManager`；未动输入映射（`git diff project.godot` = 0 行）；家具全部是组件场景实例，没有往 `office.tscn` 里继续堆 Polygon2D。

## 家具

新增 `scenes/components/props/` 五个组件场景，坐标以交互中心为原点，替换色块时不需要移动任何 `Area2D`：

| 组件 | 组合层级 | 挂载位置 |
| --- | --- | --- |
| `desk.tscn` | 投影 / 台面 / 内台面 / 上沿高光 / 下沿暗边 / 左右暗边 / 抽屉缝 / 两张纸 | `Environment/Desk`（装饰层，`z` 由树序决定） |
| `phone.tscn` | 投影 / 底座 / 底座面 / 听筒横杆 / 两侧听筒 / 键盘 / 指示灯 / 出线口 | `Phone/PhoneArt` |
| `computer.tscn` | 投影 / 键盘 / 键盘高光 / 屏颈 / 底座 / 机身 / 机身边 / 屏幕 / 屏幕光晕 / 三条文字线 / 电源灯 | `EmployeeComputer/ComputerArt` |
| `printer.tscn` | 投影 / 出纸 / 纸上线 / 纸盘 / 机身 / 机顶 / 盖缝 / 两条散热缝 / 指示灯 | `EmployeePrinter/PrinterArt` |
| `chair.tscn` | 投影 / 坐面 / 坐面内芯 / 靠背 / 靠背高光 / 四条椅腿 | `SecondChair/ChairArt` |

旧的占位色块同时隐藏，而不是删除节点：`Phone/Visual`、`SecondChair/Visual`、`EmployeePrinter/PrinterBody`、`EmployeeComputer/ComputerBody` 都加了 `visible = false`，交互判定和剧情引用完全没动。

家具不吃物理：桌面只有可见多边形，玩家仍能走到桌前、站到桌面位置，墙体仍是原来的 `StaticBody2D`。

## 玩家朝向

`scenes/components/player.tscn` 的 `Visual` 由单个 20×24 矩形换成一个 `Node2D` 容器，内部是外套 + 后背压暗 + 肩部高光 + 双臂 + 头 + 后脑暗面 + 前额反光，基础朝向正上方。

`scripts/player.gd` 增加：

- `facing: Vector2`（默认朝下）
- `set_facing(direction)`：`_visual.rotation = facing.angle() + PI / 2`
- `_physics_process` 里只要输入方向不为零就更新朝向
- `_ready` 里先按默认朝向摆一次，避免开局是"素材原始朝向"

移动逻辑本身没有改：仍是 `Input.get_vector(...) → velocity → move_and_slide()`。

## 影子

影子是 `Player` 的子节点，画在 `Visual` 之前（在身体下面），位置偏右下，固定不随朝向旋转，颜色 `Color(0, 0, 0, 0.42)`，配合 P0 的光照基线（冷色、光从左上）读作同一个光源。

## 回归与截图

- 新增 `tests/run_stage26_p1.gd`：60 项，覆盖家具存在与多边形组合、旧色块隐藏、家具不阻挡、交互组未变、四方向 `facing` 与 `Visual.rotation`、四方向实际移动中的朝向、影子层级与颜色、走到电话旁仍能识别目标、站到桌面不被挡、左墙仍阻挡、重置后场景仍可加载。
- 全量回归：11 套 322 项全绿（原 262 项 + 新增 60 项）。
- 截图见 `docs/screenshots/stage26-p1/`，`p1-before-office.png` 是本批改动前的同角度渲染。

## 已知遗留（不属本批）

- `Logbook`、`Monitor` 等交互物仍是 `interactable.tscn` 默认的 40×40 琥珀方块，统一交互物视觉是后续项。
- `SeatedFigure`（stage22 的人影）与 `PrinterLabel` / `ComputerLabel` 是剧情资产，截图时临时隐藏，未改动。
- 墙面、墙裙、地板层次（26.2.1）尚未开始。
