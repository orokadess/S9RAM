extends Control

const GOLD = Color("efbd72")
const CREAM = Color("fff1cc")
const INK = Color("112634")

func rosette(p, radius, color):
	var points = PackedVector2Array()
	for i in range(16):
		points.append(p + Vector2.UP.rotated(i * PI / 8) * radius * (1 if i%2 == 0 else 0.54))
	draw_colored_polygon(points, color)

func _draw():
	draw_rect(Rect2(0,0,960,540), Color("102534"))
	for y in range(-1,12):
		for x in range(-1,20):
			var p = Vector2(48*x,48*y)
			rosette(p, 32, Color("26605e"))
			rosette(p, 27, Color("153b46"))
			rosette(p, 12, Color("387674"))
			rosette(p + Vector2(24,24), 13, Color("854138"))
			rosette(p + Vector2(24,24), 8, Color("c59156"))
	# A scalloped band framing a deep aubergine field.
	for side in [-1,1]:
		var x = 480 + side * 293
		draw_rect(Rect2(x-9,0,18,540), Color("8f3c39"))
		for y in range(0,550,19):
			rosette(Vector2(x,y), 8, GOLD)
	for i in range(4):
		var margin = [0,3,8,10][i]
		var box = StyleBoxFlat.new()
		box.set_corner_radius_all(46-margin)
		box.bg_color = [GOLD, INK, Color("b98255"), Color("321a30")][i]
		draw_style_box(box, Rect2(212,24,536,492).grow(-margin))
	for y in [52,488]:
		for x in range(270,700,21):
			rosette(Vector2(x,y), 7 if x != 480 else 12, GOLD)
	for side in [-1,1]:
		var x = 480 + side*218
		draw_line(Vector2(x,62),Vector2(x,113),GOLD,2)
		rosette(Vector2(x,123),19,GOLD)
		rosette(Vector2(x,123),12,Color("bf5034"))
		rosette(Vector2(x,123),7,CREAM)

func style_buttons():
	for button in [$Again,$Menu]:
		var primary = button == $Again
		for state in ["normal","hover","pressed","focus"]:
			var box = StyleBoxFlat.new()
			box.set_corner_radius_all(13)
			box.set_border_width_all(2)
			box.border_color = CREAM if state == "focus" else GOLD
			box.bg_color = GOLD if primary else Color("164a50")
			if state == "hover": box.bg_color = box.bg_color.lightened(0.18)
			if state == "focus": box.draw_center = false
			button.add_theme_stylebox_override(state, box)
		for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			button.add_theme_color_override(state, INK if primary else CREAM)
	$Again.grab_focus()
