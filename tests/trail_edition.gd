extends SceneTree
var failures = 0
func _initialize(): call_deferred("run")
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
	change_scene_to_file("res://scenes/MainMenu.tscn")
	await frames(10)
	check(current_scene.has_node("Couple"),"Simple title menu includes original couple art")
	current_scene.get_node("Play").pressed.emit()
	await frames(15)
	check(current_scene.name=="Level1","Start adventure opens Souk")
	for path in ["Level1","Level2","Level3","Level4","Level5"]:
		change_scene_to_file("res://scenes/levels/" + path + ".tscn")
		await frames(15)
		var level=current_scene
		var player=level.get_node("Player")
		check(level.get_node("Platforms/Platform00/CollisionShape2D").shape.size.x >= 400,path+" broad runable ground")
		var before=player.position.x
		Input.action_press("move_right")
		await frames(59)
		Input.action_release("move_right")
		check(player.position.x > before+140 and player.is_on_floor(),path+" sustained run on ground")
		for box in level.get_node("Crates").get_children():
			player.position = box.position + Vector2(-65,-9)
			player.velocity = Vector2.ZERO
			await frames(10)
			var start=player.position.x
			Input.action_press("move_right")
			await frames(18)
			Input.action_release("move_right")
			check(player.position.x < box.position.x-25 and player.position.x>start,path+" "+box.name+" blocks walking")
			Input.action_press("jump")
			Input.action_press("move_right")
			await frames(3)
			Input.action_release("jump")
			await frames(36)
			Input.action_release("move_right")
			await frames(28)
			check(player.is_on_floor() and player.position.x>box.position.x+25,path+" "+box.name+" jump clears obstacle")
		var pouch=level.get_node("SavingsPouches").get_child(0)
		var saved=root.get_node("Game").money
		player.position=pouch.position
		player.velocity=Vector2.ZERO
		await frames(6)
		check(root.get_node("Game").money>=saved+10,path+" savings pouch adds ten dirhams")
	print("TRAIL TEST: ",failures," failures")
	quit(1 if failures else 0)
