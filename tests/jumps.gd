extends SceneTree
# Tests adjacent routes using actual player physics and keyboard input.
var failures = 0
func _initialize():
	call_deferred("run")

func frames(n: int):
	for i in range(n):
		await physics_frame
		await process_frame

func run():
	var paths = ["Level1","Level2","Level3","Level4","Level5"]
	for path in paths:
		change_scene_to_file("res://scenes/levels/" + path + ".tscn")
		await frames(10)
		var level = current_scene
		level.get_node("Finish").monitoring = false
		# These tests teleport between ledges; disable damage so a teleport across
		# a moving trap cannot create a false route failure. Trap tests run separately.
		for group in ["Hazards", "AnimalHazards"]:
			for hazard in level.get_node(group).get_children():
				hazard.monitoring = false
		var player = level.get_node("Player")
		var platforms = level.get_node("Platforms").get_children()
		for i in range(platforms.size()-1):
			var a = platforms[i]
			var b = platforms[i+1]
			var aw = a.get_node("CollisionShape2D").shape.size.x
			var bw = b.get_node("CollisionShape2D").shape.size.x
			# Wait for a reachable lift phase before taking off.
			# Meet horizontal platforms as they approach the takeoff edge.
			if b is AnimatableBody2D and b.travel.x > 0:
				for tick in range(300):
					if abs(b.position.x - b.origin.x) < 2 and cos(b.elapsed * TAU / b.cycle_seconds) < 0:
						break
					await frames(1)
			if a is AnimatableBody2D and a.travel.x > 0:
				for tick in range(300):
					if abs(a.position.x - a.origin.x) < 2 and cos(a.elapsed * TAU / a.cycle_seconds) > 0:
						break
					await frames(1)
			if b is AnimatableBody2D and b.travel.y > 0:
				for tick in range(400):
					if b.position.y >= b.origin.y and cos(b.elapsed * TAU / b.cycle_seconds) > 0:
						break
					await frames(1)
			if a is AnimatableBody2D and a.travel.y > 0:
				for tick in range(400):
					if a.position.y <= a.origin.y and cos(a.elapsed * TAU / a.cycle_seconds) < 0:
						break
					await frames(1)
			player.position = Vector2(a.position.x + aw/2 - 12, a.position.y - 41)
			player.velocity = Vector2.ZERO
			await frames(8)
			Input.action_press("jump")
			Input.action_press("move_right")
			var landed = false
			for j in range(95):
				await frames(1)
				if player.position.x > b.position.x + bw/2 - 20:
					Input.action_release("move_right")
				if j == 2:
					Input.action_release("jump")
				if j > 8 and player.is_on_floor() and abs(player.position.y - (b.position.y-41)) < 8 and abs(player.position.x-b.position.x) < bw/2+14:
					landed = true
					break
			Input.action_release("jump")
			Input.action_release("move_right")
			if not landed:
				failures += 1
				print("MISS ", path, " ", i, " -> ", i+1, " pos ", player.position)
			else:
				print("PASS ",path," ",i," -> ",i+1)
	print("JUMP TEST: ",failures," failures")
	quit(1 if failures else 0)
