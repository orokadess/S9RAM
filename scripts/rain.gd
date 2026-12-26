extends Node2D

var intensity = 0.0
var elapsed = 0.0
var drops = []
var tents

func _ready():
	# Positions are fractions of the screen. Depth sets speed and brightness.
	var random = RandomNumberGenerator.new()
	random.seed = 957
	for i in range(210):
		drops.append(Vector3(random.randf(), random.randf(), random.randf()))

func _process(delta):
	if intensity > 0.0:
		elapsed += delta
		queue_redraw()
	visible = intensity > 0.0

func _draw():
	var view = get_viewport_rect().size
	var to_world = tents.get_canvas_transform().affine_inverse()
	for i in range(roundi(drops.size() * intensity)):
		var drop = drops[i]
		var depth = drop.z
		var travel = elapsed * (275 + 340 * depth)
		var x = fposmod(drop.x * view.x - travel * 0.19, view.x + 6)
		var y = fposmod(drop.y * view.y + travel, view.y + 24) - 14
		var tip = Vector2(x, y)
		if tents.covers(to_world * tip):
			continue
		var length_px = 5 + depth * 10
		var tint = Color(0.72, 0.87, 1.0, (0.15 + depth * 0.31) * sqrt(intensity))
		draw_line(tip, tip + Vector2(-0.19, 1) * length_px, tint, 1.0)
