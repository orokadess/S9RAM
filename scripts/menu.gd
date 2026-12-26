extends Control

func _ready():
	JourneyAudio.play_stage(0)
	$Play.pressed.connect(Game.start_game)
	$Quit.pressed.connect(get_tree().quit)
