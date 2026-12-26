extends Area2D

var taken = false

func _ready():
	body_entered.connect(collect)

func collect(body):
	if taken or not body.is_in_group("player") or get_tree().current_scene.finished:
		return
	taken = true
	Game.collect_dh(10)
	get_tree().current_scene.show_message("+10 DH for home!", 1.5)
	queue_free()
