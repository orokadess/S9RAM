extends SceneTree
var failures = 0
func _initialize():
	call_deferred("run")
func check(condition, message):
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error(message)
func frames(n):
	for i in range(n):
		await physics_frame
		await process_frame
func run():
	var game = root.get_node("Game")
	game.money = 80
	change_scene_to_file("res://scenes/levels/Level2.tscn")
	await frames(15)
	var level = current_scene
	var player = level.get_node("Player")
	var bg = level.get_node("Background/Art")
	var begin = bg.position.x
	check(level.lives == 5, "Five tea glasses on level entry")
	player.position.x = 1200
	player.get_node("Camera2D").reset_smoothing()
	await frames(15)
	check(bg.position.x < begin - 10, "Background pans with camera")
	player.position = level.get_node("Hazards").get_child(0).position
	player.velocity = Vector2.ZERO
	await frames(10)
	check(level.lives == 4, "Spike costs one tea glass")
	check(level.get_node("HUD/TeaGlasses/Glass5").texture.resource_path.ends_with("tea_empty.png"), "Lost tea glass appears empty")
	await frames(30)
	player.position = level.get_node("Checkpoint").position
	player.velocity = Vector2.ZERO
	await frames(10)
	check(level.checkpoint_active and level.lives == 5, "Moroccan flag checkpoint refills tea glasses")
	check(level.get_node("Checkpoint/Saved").visible, "Checkpoint saved indicator appears")
	for i in range(5):
		await frames(25)
		level.respawn()
		await frames(8)
	check(current_scene.name == "GameOver", "Zero tea glasses shows Game Over")
	current_scene.get_node("Again").pressed.emit()
	await frames(20)
	check(current_scene.name == "Level2", "Retry opens same level")
	check(current_scene.lives == 5 and game.level_start_money == 80 and game.money >= 80, "Retry restores tea glasses and level-entry money")
	print("LIFE/PARALLAX TEST: ", failures, " failures")
	quit(1 if failures else 0)
