extends SceneTree
var failures = 0

func _initialize():
	call_deferred("run")

func check(ok, message):
	if ok:
		print("PASS ",message)
	else:
		failures += 1
		push_error(message)

func frames(count):
	for i in range(count):
		await physics_frame
		await process_frame

func run():
	var game = root.get_node("Game")
	for stage in range(1,6):
		change_scene_to_file("res://scenes/levels/Level%d.tscn" % stage)
		await frames(12)
		var level = current_scene
		var hero = level.player
		check(level.tents.roofs.size() <= 3, "Few tents")
		check(level.get_node("Neighbours/Neighbour2").laughing and level.get_node("Neighbours/Neighbour3").pair, "Two groups")
		var count = 0
		for platform in level.get_node("BonusPlatforms").get_children():
			if not platform.has_node("Atay"): continue
			count += 1
			hero.position = platform.position + Vector2(36,-41)
			hero.velocity = Vector2.ZERO
			level.lives = 5 if count == 1 else 3
			await frames(8)
			var expected = 5 if count == 1 else 4
			check(level.lives == expected and not platform.has_node("Atay") and hero.sprite.animation == "drink_atay", "Cup consumed and capped at five")
		check(count == 2, "Two elevated cups")
		check(game.possible > 300, "Available dirhams")
		game.earned = 0
		game.falls = game.initial_falls + 3
		check(game.stars() == 1, "Completion star")
		game.earned = ceili(game.possible * 0.60)
		check(game.stars() == 2, "Collection star")
		game.falls -= 1
		check(game.stars() == 3, "Low falls star")
	print("ATAY TEST: ",failures," failures")
	quit(1 if failures else 0)
