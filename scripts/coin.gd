extends Area2D

@export var value: int = 1
var taken = false

func _ready():
	$Sprite2D.texture = load("res://assets/coins/%ddh.png" % value)
	body_entered.connect(collect)

func collect(body):
	if taken or not body.is_in_group("player") or get_tree().current_scene.get("finished") == true:
		return
	taken = true
	Game.collect_dh(value)
	var popup = Label.new()
	popup.text = "+%d" % value
	popup.position = global_position - Vector2(10, 22)
	popup.add_theme_color_override("font_color", Color("ffea94"))
	popup.add_theme_color_override("font_outline_color", Color("49233a"))
	popup.add_theme_constant_override("outline_size", 5)
	get_tree().current_scene.add_child(popup)
	var tween = popup.create_tween()
	tween.tween_property(popup, "position:y", popup.position.y - 35, 0.48)
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 0.48)
	tween.tween_callback(popup.queue_free)
	queue_free()
