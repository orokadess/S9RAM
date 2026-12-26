extends SceneTree
var failures = 0
func _initialize():
	call_deferred("run")
func check(ok, message):
	if ok: print("PASS: ", message)
	else:
		failures += 1
		push_error(message)
func frames(n):
	for i in range(n):
		await physics_frame
		await process_frame
func run():
	var names = ["Level1","Level2","Level3","Level4","Level5"]
	for i in range(5):
		change_scene_to_file("res://scenes/levels/" + names[i] + ".tscn")
		await frames(15)
		var level = current_scene
		var player = level.get_node("Player")
		check(level.world_width >= 11000 and level.get_node("Platforms").get_child_count() >= 30, names[i] + " extended route")
		check(level.has_node("Background/AtlasFar") and level.has_node("Background/AtlasNear"), names[i] + " separate mountain layers")
		var cp = level.get_node("ExtraCheckpoints").get_child(0)
		player.position = cp.global_position
		player.velocity = Vector2.ZERO
		await frames(8)
		check(cp in level.activated_checkpoints and cp.get_node("Saved").visible, names[i] + " extra checkpoint works")
		var progress = level.get_node("HUD/RouteProgress").value
		check(progress > 0.1 and progress < 1.0, names[i] + " progress strip works without countdown")
		for jar in level.get_node("AnimalHazards").get_children():
			var begin = jar.position.x
			var moved = 0.0
			for frame in range(38):
				await frames(1)
				moved = maxf(moved, abs(jar.position.x - begin))
			check(moved > 1.0, names[i] + " " + jar.name + " patrols")
			player.position = jar.position
			player.velocity = Vector2.ZERO
			var before = level.lives
			await frames(5)
			check(level.lives == before - 1, names[i] + " " + jar.name + " collision costs life")
			await frames(30)
			level.lives = 5
			level.update_tea_glasses()
			player.position = Vector2(jar.origin.x - 60.0, 426.0)
			player.velocity = Vector2.ZERO
			await frames(8)
			var start_lives = level.lives
			Input.action_press("jump")
			Input.action_press("move_right")
			await frames(3)
			Input.action_release("jump")
			await frames(52)
			Input.action_release("move_right")
			await frames(25)
			check(level.lives == start_lives and player.is_on_floor() and player.position.x > jar.origin.x + 55, names[i] + " " + jar.name + " can be jumped")
	print("ATLAS TEST: ", failures, " failures")
	quit(1 if failures else 0)
