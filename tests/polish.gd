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
	for path in ["Level1", "Level2", "Level3", "Level4", "Level5"]:
		change_scene_to_file("res://scenes/levels/" + path + ".tscn")
		await frames(15)
		var level = current_scene
		var player = level.get_node("Player")
		level.get_node("Finish").monitoring = false
		var width = level.get_viewport_rect().size.x
		check(abs(level.get_node("HUD/TopBar").size.x - width) < 1, path + " HUD fills viewport width")
		check(is_equal_approx(player.get_node("AnimatedSprite2D").scale.x, 1.30), path + " player sprite is enlarged")
		var art = level.get_node("Background/Art")
		check(art.texture.get_width() >= 1600 and art.texture.get_height() >= 900 and art.scale.x <= 1.0, path + " high-resolution backdrop does not need upscaling")
		for trap in level.get_node("Hazards").get_children():
			player.position = trap.position + Vector2(-44, -6)
			player.velocity = Vector2.ZERO
			await frames(10)
			var before = level.lives
			Input.action_press("jump")
			Input.action_press("move_right")
			for j in range(65):
				await frames(1)
				if j==2: Input.action_release("jump")
				if player.position.x >= trap.position.x + 32:
					Input.action_release("move_right")
			Input.action_release("jump")
			Input.action_release("move_right")
			check(level.lives >= before and player.is_on_floor() and player.position.x > trap.position.x, path + " " + trap.name + " can be jumped over")
	print("POLISH TEST: ",failures," failures")
	quit(1 if failures else 0)
