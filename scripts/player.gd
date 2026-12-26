extends CharacterBody2D

const SPEED = 115.0
const AIR_SPEED = 122.0
const JUMP_SPEED = -350.0
const GRAVITY = 720.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var idle_time = 0.0
var sip_time = 0.0
var facing = 1
var coyote_time = 0.0
var jump_buffer = 0.0
var glass = Sprite2D.new()


func _ready():
	glass.texture = load("res://assets/decor/tea_full.png")
	glass.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glass.scale = Vector2(11, 15) / glass.texture.get_size()
	sprite.add_child(glass)
	glass.hide()


func _physics_process(delta):
	if is_on_floor():
		coyote_time = 0.10
	else:
		coyote_time -= delta
		velocity.y += GRAVITY * delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer = 0.12
	else:
		jump_buffer -= delta

	var direction = Input.get_axis("move_left", "move_right")

	if jump_buffer > 0 and coyote_time > 0:
		velocity.y = JUMP_SPEED
		coyote_time = 0
		jump_buffer = 0

	# Player speed
	var speed = SPEED if is_on_floor() and velocity.y >= 0 else AIR_SPEED
	velocity.x = direction * speed

	var rising = velocity.y < 0
	move_and_slide()

	# Bonus boxes
	if rising and is_on_ceiling():
		for i in range(get_slide_collision_count()):
			var hit = get_slide_collision(i)
			if hit.get_normal().y > 0.9 and hit.get_collider().has_method("hit_from_below"):
				hit.get_collider().hit_from_below()

	if direction != 0:
		facing = 1 if direction > 0 else -1

	sip_time = maxf(0, sip_time - delta)

	# Jump animation
	if not is_on_floor():
		idle_time = 0
		sprite.flip_h = facing < 0
		sprite.play("jump")

	# Walking animation
	elif direction != 0:
		idle_time = 0
		sprite.flip_h = false
		sprite.play("right" if facing > 0 else "left")

	# Idle and drinking atay
	else:
		sprite.flip_h = facing < 0
		idle_time = fmod(idle_time + delta, 7.0)

		if sip_time > 0:
			sprite.play("drink_atay")
		elif idle_time < 3.0:
			sprite.play("idle")
		else:
			sprite.play("drink_atay")


func _process(_delta):
	glass.visible = sprite.animation == "drink_atay"

	if glass.visible:
		var hand = [
			Vector2(13.5, 6),
			Vector2(10, 4),
			Vector2(6.5, 4),
			Vector2(6, 6),
			Vector2(13.5, 9)
		]

		glass.position = hand[sprite.frame]

		if sprite.flip_h:
			glass.position.x *= -1
