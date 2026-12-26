extends Area2D

@export var kind: String = "donkey"
@export var travel: float = 28.0
@export var cycle_seconds: float = 3.0
var origin: Vector2
var elapsed = 0.0
var frames: Array[Texture2D] = []

func _ready():
	origin = position
	if kind == "aicha":
		var art = $Sprite2D
		art.texture = load("res://assets/animals/Aicha_walk.png")
		art.hframes = 2
		art.vframes = 2
		art.scale = Vector2.ONE * 0.138
		art.position = Vector2(0, 20)
		art.offset = Vector2(0,-248)
		return
	frames.append(load("res://assets/animals/%s_1.png" % kind))
	frames.append(load("res://assets/animals/%s_2.png" % kind))
	$Sprite2D.texture = frames[0]

func _physics_process(delta):
	elapsed += delta
	var phase = elapsed * TAU / cycle_seconds
	position.x = origin.x + travel * sin(phase)
	if kind == "aicha":
		$Sprite2D.flip_h = cos(phase) > 0.0
		# Anchor each step to the carpet, using the hoof height of each pose.
		var step = int(elapsed * 6.0) % 4
		$Sprite2D.frame = step
		$Sprite2D.offset = Vector2(-25, -[248,257,272,279][step])
		return
	# Turn around and trot; contact only costs the player one atay.
	$Sprite2D.flip_h = cos(phase) < 0.0
	$Sprite2D.texture = frames[int(elapsed * 8.0) % 2]
