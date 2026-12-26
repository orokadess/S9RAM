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
		check(level.get_node("HUD/Title").text.ends_with(["07:30","12:00","18:30","20:00","20:30"][i]), names[i] + " journey clock")
		var counts = [0,0,0]
		var horizontal = null
		var vertical = null
		for ledge in level.get_node("Platforms").get_children():
			if ledge is AnimatableBody2D:
				if abs(ledge.travel.x) > 0:
					counts[0] += 1
					horizontal = ledge
				else:
					counts[1] += 1
					vertical = ledge
			else:
				counts[2] += 1
		check(counts[0] > 0 and counts[1] > 0 and counts[2] > 0, names[i] + " all 3 platform types")
		var hx = horizontal.position
		var vy = vertical.position
		await frames(25)
		check(abs(horizontal.position.x - hx.x) > 0.5 and is_equal_approx(horizontal.position.y,hx.y), names[i] + " horizontal ledge moves on x only")
		check(abs(vertical.position.y - vy.y) > 0.5 and is_equal_approx(vertical.position.x,vy.x), names[i] + " vertical ledge moves on y only")
		var player = level.get_node("Player")
		player.position = horizontal.position + Vector2(0, -41)
		player.velocity = Vector2.ZERO
		await frames(10)
		var relative_x = player.position.x - horizontal.position.x
		await frames(30)
		check(player.is_on_floor() and abs((player.position.x-horizontal.position.x)-relative_x) < 8.0, names[i] + " player rides horizontal platform")
		player.position = vertical.position + Vector2(0, -41)
		player.velocity = Vector2.ZERO
		await frames(10)
		await frames(30)
		check(player.is_on_floor() and abs(player.position.y - (vertical.position.y-41)) < 5.0, names[i] + " player rides vertical platform")
		var kinds = []
		for animal in level.get_node("AnimalHazards").get_children():
			if animal.kind not in kinds: kinds.append(animal.kind)
		check("aicha" in kinds and "donkey" in kinds, names[i] + " Aicha and donkey")
	print("SUNSET TEST: ", failures, " failures")
	quit(1 if failures else 0)
