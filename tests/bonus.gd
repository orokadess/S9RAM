extends SceneTree
var failures=0
func _initialize(): call_deferred("run")
func frames(n):
	for i in range(n):
		await physics_frame
		await process_frame
func check(ok,msg):
	if ok: print("PASS ",msg)
	else:
		failures+=1
		push_error(msg)
func jump():
	Input.action_press("jump")
	await frames(3)
	Input.action_release("jump")
func run():
	for i in range(1,6):
		change_scene_to_file("res://scenes/levels/Level%d.tscn"%i)
		await frames(15)
		var level=current_scene
		var player=level.get_node("Player")
		var game=root.get_node("Game")
		check(level.get_node("HUD/Title").text.begins_with("Level %d "%i),"Level number")
		for ledge in level.get_node("BonusPlatforms").get_children():
			player.position=ledge.position+Vector2(0,37)
			player.velocity=Vector2.ZERO
			await frames(10)
			await jump()
			await frames(50)
			check(player.is_on_floor() and player.position.y>ledge.position.y,"Solid underside")
			for sign_x in [-1,1]:
				player.position=ledge.position+Vector2(sign_x*87,37)
				player.velocity=Vector2.ZERO
				await frames(10)
				await jump()
				var key="move_right" if sign_x<0 else "move_left"
				await frames(14)
				Input.action_press(key)
				await frames(25)
				Input.action_release(key)
				await frames(20)
				check(player.is_on_floor() and abs(player.position.y-ledge.position.y+41)<3,"Side landing %s %s"%[ledge.name, sign_x])
		for box in level.get_node("Gifts").get_children():
			player.position=box.position+Vector2(0,91)
			player.velocity=Vector2.ZERO
			await frames(12)
			var saved=game.money
			await jump()
			await frames(55)
			check(box.opened and game.money==saved+10,"Head bump awards ten")
			await jump()
			await frames(55)
			check(game.money==saved+10,"No duplicate award")
		for npc in level.get_node("Neighbours").get_children():
			var pose_before = npc.art.region_rect
			var lives=level.lives
			player.position=npc.position
			player.velocity=Vector2.ZERO
			await frames(10)
			check(level.lives==lives and not npc is CollisionObject2D,"Friendly neighbour")
			await frames(6)
			var animated = npc.art.region_rect != pose_before
			await frames(12)
			check(animated or npc.art.region_rect != pose_before, "Active character frame")
			if npc.row == 1:
				check(npc.bubble.visible and npc.bubble.text == "Lay yrdi 3lik assi S9ram!", "Elder blessing")
			else:
				check(npc.bubble == null and npc.pair == (npc.name in ["Neighbour2", "Neighbour3"]), "Quiet passerby or chatting pair")
	print("BONUS TEST: ",failures," failures")
	quit(1 if failures else 0)
