extends SceneTree

var errors = 0
var game: Node

func _initialize():
	call_deferred("run")

func check(condition: bool, message: String):
	if not condition:
		errors += 1
		push_error(message)
	else:
		print("PASS: ", message)

func frames(count: int):
	for i in range(count):
		await physics_frame
		await process_frame

func run():
	game = root.get_node("Game")
	var paths = [
		"Level1", "Level2", "Level3",
		"Level4", "Level5"
	]
	for id in range(paths.size()):
		change_scene_to_file("res://scenes/levels/" + paths[id] + ".tscn")
		await frames(15)
		var level = current_scene
		var player = level.get_node("Player")
		check(player.is_on_floor(), paths[id] + " player lands on real collision")
		var start_x = player.position.x
		Input.action_press("move_right")
		await frames(12)
		Input.action_release("move_right")
		check(player.position.x > start_x + 25, paths[id] + " right input moves player")
		Input.action_press("jump")
		await frames(12)
		Input.action_release("jump")
		check(player.velocity.y < 0 and not player.is_on_floor(), paths[id] + " jump works")
		var coin = level.get_node("Coins").get_child(0)
		var before = game.money
		if is_instance_valid(coin):
			player.position = coin.position
			player.velocity = Vector2.ZERO
			await frames(5)
		check(game.money > before, paths[id] + " coin increases total")
		player.position = level.get_node("Checkpoint").position
		player.velocity = Vector2.ZERO
		await frames(5)
		check(level.checkpoint_active, paths[id] + " checkpoint activates")
		var checkpoint = level.respawn_position
		before = game.money
		player.position.y = 750
		await frames(5)
		check(player.position.distance_to(checkpoint) < 25, paths[id] + " fall respawns at checkpoint")
		check(game.money == maxi(0, before-5), paths[id] + " fall costs up to 5 DH")
		player.position = level.get_node("Finish").position
		player.velocity = Vector2.ZERO
		await frames(80 if id == 4 else 12)
		if id < 4:
			check(current_scene.name == "Victory" and game.stage == id+1, "Level report")
			current_scene.get_node("Again").pressed.emit()
			await frames(12)
		if id == 4:
			level.get_node("HUD/ViewScore").pressed.emit()
			await frames(12)
		var expected = paths[id+1] if id<4 else "Victory"
		check(current_scene.name == expected, paths[id] + " transitions to " + expected)
	print("SMOKE TEST COMPLETE: ", errors, " failures")
	quit(1 if errors else 0)
