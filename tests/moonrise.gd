extends SceneTree
var failures = 0
func _initialize(): call_deferred("run")
func check(ok, text):
	if ok: print("PASS: ",text)
	else:
		failures += 1
		push_error(text)
func run():
	var paths = ["Level1","Level2","Level3","Level4","Level5"]
	for i in range(5):
		change_scene_to_file("res://scenes/levels/"+paths[i]+".tscn")
		for j in range(12): await process_frame
		var level=current_scene
		var night=level.get_node("Background/Night")
		var start=night.modulate.a
		var end=night.advance(i+1,1.0,Vector2(960,540))
		check(end==["12:00","18:30","20:00","20:30","21:00"][i] and night.modulate.a>start,paths[i]+" sky grows darker")
		check(night.advance(i+1,0.0,Vector2(960,540))==end,paths[i]+" no reversal after fall")
		var woven=true
		for ledge in level.get_node("Platforms").get_children()+level.get_node("BonusPlatforms").get_children():
			woven = woven and ledge.get_node("Art").texture.resource_path.contains("woven")
			if ledge.has_node("PillarArt"):
				woven = woven and ledge.get_node("PillarArt").texture.resource_path.contains("pise_")
		for box in level.get_node("Crates").get_children():
			woven = woven and box.has_node("Carpet")
		check(woven,paths[i]+" woven surfaces and earthen walls")
	print("MOONRISE TEST: ",failures," failures")
	quit(1 if failures else 0)
