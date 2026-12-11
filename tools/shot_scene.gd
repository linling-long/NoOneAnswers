extends SceneTree
## 临时截图脚本：godot --path . --script res://tools/shot_scene.gd -- res://scenes/x.tscn out.png [wait_ms]

func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path: String = args[0]
	var out_path: String = args[1]
	var wait: int = int(args[2]) if args.size() > 2 else 900

	var packed: PackedScene = load(scene_path)
	var inst: Node = packed.instantiate()
	root.add_child(inst)
	current_scene = inst

	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < wait:
		await process_frame

	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out_path)
	print("saved ", out_path, " ", img.get_width(), "x", img.get_height())
	quit(0)
