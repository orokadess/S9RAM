extends AnimatableBody2D

@export var travel: Vector2 = Vector2(90, 0)
@export var cycle_seconds: float = 3.0
var origin: Vector2
var elapsed = 0.0

func _ready():
	origin = position

func _physics_process(delta):
	elapsed += delta
	position = origin + travel * sin(elapsed * TAU / cycle_seconds)
