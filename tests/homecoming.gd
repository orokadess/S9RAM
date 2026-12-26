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
	var names = ["Level1", "Level2", "Level3", "Level4", "Level5"]
	for i in range(5):
		change_scene_to_file("res://scenes/levels/" + names[i] + ".tscn")
		await frames(15)
		var level = current_scene
		check(level.get_node("Background/Art").texture.resource_path.ends_with("sunset.png") and level.time_of_day == ["07:30","12:00","18:30","20:00","20:30"][i], names[i] + " sunset clock and artwork")
		var cloud = level.get_node("Background/Clouds")
		var before = cloud.position.x
		await frames(30)
		check(abs(cloud.position.x - before) > 1.0, names[i] + " clouds drift independently")
	var level = current_scene
	var player = level.get_node("Player")
	var wife = level.get_node("Wife")
	check(wife is AnimatedSprite2D and wife.animation == "idle", "Wife is separate animated character")
	var house = level.get_node("Home")
	check(house.texture.resource_path.ends_with("home.png") and house.position.x > 4200, "Separate house prop is at end of last level")
	player.position = level.get_node("Finish").position
	player.velocity = Vector2.ZERO
	await frames(10)
	check(current_scene == level and level.finished and wife.animation == "welcome", "Arrival triggers greeting before victory")
	check(level.get_node("HUD/Message").text.contains("Mr7ba alf mr7ba"), "Darija greeting")
	check(not player.is_physics_processing() and player.position.distance_to(wife.position) < 65, "Player stops next to wife")
	var money_before = root.get_node("Game").money
	Input.action_press("move_right")
	await frames(20)
	Input.action_release("move_right")
	check(not player.is_physics_processing() and root.get_node("Game").money == money_before, "Controls and savings freeze during greeting")
	await frames(160)
	check(current_scene == level and level.get_node("Hug").visible and level.get_node("Love").visible, "Happy reunion stays on screen")
	check(level.get_node("HUD/ViewScore").visible, "View score button appears")
	level.get_node("HUD/ViewScore").pressed.emit()
	await frames(15)
	check(current_scene.name == "Victory", "Score only opens after player chooses")
	print("HOMECOMING TEST: ", failures, " failures")
	quit(1 if failures else 0)
