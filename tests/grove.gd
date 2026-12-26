extends SceneTree
var failures = 0

func _initialize():
	call_deferred("run")

func check(ok, detail):
	if not ok:
		failures += 1
		push_error(detail)
	else:
		print("PASS ", detail)

func run():
	for stage in range(1,6):
		change_scene_to_file("res://scenes/levels/Level%d.tscn" % stage)
		for i in range(10): await process_frame
		var props = current_scene.tents
		check(props.trees.size() > 0, "Olives in level %d" % stage)
		var kinds = []
		for item in props.trees:
			kinds.append(item.texture.resource_path.get_file())
		check("citrus.png" in kinds and "olive.png" in kinds and "argan.png" in kinds and "cactus.png" in kinds, "Four kinds of vegetation")
		check((props.roofs.size() > 0) == (stage >= 4), "Shelters in rainy levels")
		if stage >= 4:
			check(props.modulate.a == 1 and props.get_node("Shelter0").modulate.a == 1, "Solid tent even in light rain")
			check(props.roofs[0].size.y < 245, "Lower roof")
		var witch = current_scene.get_node("AnimalHazards/Aicha01/Sprite2D")
		var seen = []
		for tick in range(90):
			await physics_frame
			if not witch.frame in seen: seen.append(witch.frame)
		check(seen.size() == 4, "Four distinct walk frames")
	print("GROVE TEST: ", failures, " failures")
	quit(1 if failures else 0)
