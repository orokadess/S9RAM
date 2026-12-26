extends SceneTree
var failures = 0

func _initialize():
	call_deferred("run")

func check(ok, description):
	if ok:
		print("PASS ", description)
	else:
		failures += 1
		push_error(description)

func run():
	var sound = root.get_node("JourneyAudio")
	var player = sound.tracks[0]
	var seen = [player.stream.resource_path]
	check(player.stream.resource_path.ends_with("menu.ogg"), "Original menu track")
	for tick in range(165): await process_frame
	check(player.playing and player.stream.loop and sound.shower.stream.loop, "Looping audio")
	for stage in range(1, 6):
		change_scene_to_file("res://scenes/levels/Level%d.tscn" % stage)
		for i in range(12): await process_frame
		var rain = current_scene.get_node("HUD/Rain")
		var path = sound.tracks[stage].stream.resource_path
		check(path.ends_with("level%d.ogg" % stage), "Track matches level")
		check(sound.tracks[stage-1].playing, "Overlap during crossfade")
		for tick in range(160): await process_frame
		check(not sound.tracks[stage-1].playing and sound.tracks[stage].volume_db > -12, "Previous track faded out")
		check(path not in seen, "Distinct theme")
		seen.append(path)
		check(sound.stage == stage and sound.tracks[stage].playing, "Correct theme starts level %d" % stage)
		if stage <= 2:
			check(sound.breeze.playing and sound.wind > 0.5, "Morning breeze")
		if stage >= 4:
			check(not sound.breeze.playing, "No daytime wind at night")
		if stage <= 3:
			check(not rain.visible and not sound.shower.playing, "Dry sunset")
		if stage == 4:
			current_scene.get_node("Background/Night").advance(4,0.55,Vector2(960,540))
			for i in range(50): await process_frame
			check(rain.visible and rain.intensity > 0 and rain.intensity < 1 and sound.shower.playing, "Rain fades in")
		if stage == 5:
			for i in range(270): await process_frame
			check(rain.visible and rain.intensity > 0.9 and sound.rain_amount > 0.9, "Night rain")
			check(sound.tracks[5].playing and sound.tracks[5].stream.loop and player.volume_db < -70, "Calm track replaces day music")
			check(sound.under_cover and sound.shelter > 0.9, "Starting tent softens rain")
			var roof = current_scene.tents.roofs[0]
			check(not current_scene.tents.covers(roof.position - Vector2(0,40)), "Rain above canopy")
			var key = InputEventKey.new()
			key.keycode = KEY_M
			key.pressed = true
			sound._input(key)
			await process_frame
			check(sound.tracks[5].volume_db < -70 and player.volume_db < -70 and sound.shower.volume_db < -70, "Mute")
			sound._input(key)
			await process_frame
			check(sound.tracks[5].volume_db > -20 and sound.shower.volume_db >= -30 and sound.shower.volume_db <= -24, "Restore")
	change_scene_to_file("res://scenes/MainMenu.tscn")
	for i in range(340): await process_frame
	check(not sound.shower.playing and not sound.tracks[5].playing and player.playing, "Menu dry")
	print("WEATHER TEST: ", failures, " failures")
	quit(1 if failures else 0)
