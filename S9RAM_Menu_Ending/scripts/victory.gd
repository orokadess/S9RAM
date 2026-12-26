extends "res://scripts/zellige.gd"

# The same card appears after each stage, and after the hug on level 5.
func _ready():
	save_best()
	style_buttons()
	$Stars.draw.connect(draw_stars)
	var final = Game.stage == 5
	$Title.text = "Mr7ba alf mr7ba!" if final else "Bravo!   Level %d" % Game.stage
	$Result.text = "%d / %d DH     •     Ti7at  %d" % [Game.earned, Game.possible, Game.falls - Game.initial_falls]
	$Totals.text = "Lmejmou3   %d DH     •     Ti7at   %d" % [Game.money, Game.falls]
	$Rating.text = "%d / 3" % Game.stars()
	$Again.text = "Play again" if final else "Yallah, Level %d" % (Game.stage + 1)
	$Again.pressed.connect(advance)
	$Menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/MainMenu.tscn"))
	$Again.grab_focus()
	if final:
		place_results()

func advance():
	if Game.stage == 5:
		Game.start_game()
	else:
		get_tree().change_scene_to_file(Game.next_path)

func draw_stars():
	for i in range(3):
		var center = Vector2(396 + 84*i, 161 if i == 1 else 172)
		var vertices = PackedVector2Array()
		for point in range(10):
			var radius = 33 if point % 2 == 0 else 16
			vertices.append(center + Vector2.UP.rotated(point * PI / 5) * radius)
		$Stars.draw_colored_polygon(vertices, Color("ffca59") if i < Game.stars() else Color("554056"))
		vertices.append(vertices[0])
		$Stars.draw_polyline(vertices, Color("fff0b0") if i < Game.stars() else Color("a38594"), 2, true)


func save_best():
	var record = ConfigFile.new()
	var path = "user://s9ram_best.cfg"
	record.load(path)
	var key = str(Game.stage)
	var best = record.get_value("stars", key, 0)
	record.set_value("stars", key, maxi(best, Game.stars()))
	record.save(path)

func _draw():
	if Game.stage != 5:
		super._draw()
		return
	draw_texture_rect(preload("res://assets/decor/S9RAM_Atay.png"), Rect2(0,0,960,540), false)
	# Cover the illustrated menu with the actual final score.
	draw_rect(Rect2(0,0,304,540), Color("31172b"))
	draw_rect(Rect2(301,0,3,540), GOLD)
	for y in [45,494]:
		for x in range(32,289,24):
			rosette(Vector2(x,y), 8, GOLD)
			rosette(Vector2(x,y), 4, Color("bc3640"))

func place_results():
	$Stars.position.x = -328
	$Title.add_theme_font_size_override("font_size", 26)
	$Result.add_theme_font_size_override("font_size", 16)
	$Totals.add_theme_font_size_override("font_size", 15)
	for item in [$Title,$Rating,$Result,$Totals,$Again,$Menu]:
		item.position.x = 12
		item.size.x = 280
