extends StaticBody2D

var opened = false

func hit_from_below():
	if opened:
		return
	opened = true
	Game.collect_dh(10)
	$Art.texture = preload("res://assets/decor/open_box.png")
	var tween = create_tween()
	tween.tween_property($Art, "position:y", -6.0, 0.08)
	tween.tween_property($Art, "position:y", 0.0, 0.12)
	$Reward.show()
	tween.tween_property($Reward, "position:y", -74.0, 0.45)
	tween.tween_callback($Reward.hide)
