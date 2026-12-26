extends SceneTree

var failures = 0
func _initialize():
	call_deferred("run")
func check(ok, message):
	if ok:
		print("PASS: ", message)
	else:
		failures += 1
		push_error(message)
func frames(n):
	for i in range(n):
		await physics_frame
		await process_frame
func run():
	change_scene_to_file("res://scenes/levels/Level1.tscn")
	await frames(20)
	var level = current_scene
	var player = level.get_node("Player")
	var sprite = player.get_node("AnimatedSprite2D")
	check(sprite.animation == "idle", "Starts with neutral idle")
	player.idle_time = 3.2
	await frames(5)
	check(sprite.animation == "drink_atay", "Idle switches to drinking tea")
	player.idle_time = 6.99
	await frames(10)
	check(sprite.animation == "idle", "Tea idle loops back to standing")
	Input.action_press("move_right")
	await frames(5)
	check(sprite.animation == "right", "Walking interrupts idle")
	Input.action_release("move_right")
	Input.action_press("jump")
	await frames(5)
	check(sprite.animation == "jump", "Jump interrupts idle")
	Input.action_release("jump")
	check(sprite.sprite_frames.get_frame_count("jump") == 1 and sprite.sprite_frames.get_frame_texture("jump", 0).resource_path.ends_with("jump_02.png"), "Jump only uses the clean airborne frame")
	check(level.get_node("HUD/TeaGlasses/Glass1").texture.resource_path.ends_with("tea_full.png"), "Full life uses tea glass")
	check(level.get_node("HUD/TopBar").color.r > 0.4 and level.get_node("HUD/TopBar").color.g < 0.1, "Red HUD")
	print("TEA EDITION TEST: ", failures, " failures")
	quit(1 if failures else 0)
