extends Sprite2D

# The sky follows the journey, even after a fall.
var journey = 0.0

func advance(stage: int, progress: float, view: Vector2):
	journey = maxf(journey, (stage - 1 + progress) / 5.0)
	var blend = smoothstep(0.08, 0.94, journey)
	var zoom = maxf(view.x * 1.18 / texture.get_width(), view.y / texture.get_height())
	scale = Vector2.ONE * zoom
	position = Vector2(-progress * (texture.get_width() * zoom - view.x), 0)
	modulate.a = blend
	var times = [450, 720, 1110, 1200, 1230, 1260]
	var portion = clampf(journey * 5 - (stage - 1), 0, 1)
	var minutes = roundi(lerpf(times[stage - 1], times[stage], portion))
	return "%02d:%02d" % [floori(minutes / 60.0), minutes % 60]
