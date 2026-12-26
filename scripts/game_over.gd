extends "res://scripts/zellige.gd"

func _ready():
	style_buttons()
	$Glass.texture = load("res://assets/decor/tea_full.png")
	$Glass.scale = Vector2.ONE * 83.0 / $Glass.texture.get_height()
	$Glass.rotation = -0.22
	$Again.text = "N3awed Level %d" % Game.stage
	$Result.text = "Savings: %d DH | Falls: %d" % [Game.money, Game.falls]
	$Again.pressed.connect(Game.retry_level)
	$Menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
