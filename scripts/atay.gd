extends Node2D

var clock = 0.0
var cup = Sprite2D.new()
var used = false
@onready var level = get_tree().current_scene

func _ready():
	cup.texture = load("res://assets/decor/tea_full.png")
	cup.scale = Vector2.ONE * 33.0 / cup.texture.get_height()
	cup.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = 3
	add_child(cup)

func _draw():
	draw_circle(Vector2.ZERO, 18, Color("42233b"))
	draw_arc(Vector2.ZERO, 18, 0, TAU, 32, Color("ffd473"), 2)
	draw_rect(Rect2(10,-18,12,4), Color("9cffa1"))
	draw_rect(Rect2(14,-22,4,12), Color("9cffa1"))

func _physics_process(delta):
	clock += delta
	cup.position.y = sin(clock * 3) * 2
	if used or level.finished :
		return
	var hero = level.player
	# Land on the side-access ledge before drinking. The cup disappears even at full health.
	if hero.is_on_floor() and hero.global_position.distance_to(global_position) < 26:
		used = true
		var full = level.lives == 5
		level.lives = mini(5, level.lives + 1)
		level.update_tea_glasses()
		level.show_message("Bse7a!" if full else "+1 atay", 1.6)
		hero.sip_time = 0.85
		queue_free()
