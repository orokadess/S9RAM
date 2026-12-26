extends Control

var buttons = []
var panel = ColorRect.new()
var previous = 0

func _ready():
	JourneyAudio.play_stage(0)
	# Hit areas follow the woven buttons in the 960 x 540 canvas.
	var names = ["Start Game", "Select Level", "Settings", "Achievements", "Credits"]
	for i in range(5):
		var b = Button.new()
		b.name = names[i]
		b.accessibility_name = names[i]
		b.position = Vector2(29, 170 + 59*i)
		b.size = Vector2(231, 51)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal","hover","pressed","focus"]:
			var box = StyleBoxFlat.new()
			box.bg_color = Color.TRANSPARENT
			if state != "normal":
				box.set_border_width_all(2)
				box.border_color = Color("ffdb87")
				box.set_corner_radius_all(7)
			b.add_theme_stylebox_override(state, box)
		b.mouse_entered.connect(b.grab_focus)
		b.pressed.connect(open_page.bind(i))
		add_child(b)
		buttons.append(b)
	buttons[0].grab_focus()
	panel.size = Vector2(284, 540)
	panel.color = Color("2b1226")
	add_child(panel)
	panel.hide()

func row(title, y, action = null):
	var item = Button.new() if action else Label.new()
	item.text = title
	item.position = Vector2(18, y)
	item.size = Vector2(248, 43)
	item.add_theme_font_size_override("font_size", 18)
	item.add_theme_color_override("font_color", Color("ffe7af"))
	if action:
		item.pressed.connect(action)
	else:
		item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(item)
	return item

func open_page(i):
	if i == 0:
		Game.start_game()
		return
	previous = i
	for b in buttons:
		b.hide()
	panel.show()
	row("◆   " + buttons[i].name + "   ◆", 50)
	var back = row("Back", 450, close_page)
	back.grab_focus()
	match i:
		1:
			for n in range(1,6):
				var choice = row("Level %d" % n, 112+59*(n-1), choose.bind(n))
				if n == 1:
					choice.grab_focus()
		2:
			sound_button = row("Sound", 160, toggle_sound)
			sound_button.grab_focus()
			row("Toggle fullscreen", 220, toggle_screen)
			row("M  •  Sound      F11  •  Screen", 300)
			if not OS.has_feature("web"):
				row("Quit game", 370, get_tree().quit)
		3:
			var record = ConfigFile.new()
			record.load("user://s9ram_best.cfg")
			for n in range(1,6):
				var best = record.get_value("stars", str(n), 0)
				row("Level %d      %d / 3 stars" % [n,best], 115+56*(n-1))
		4:
			row("S9RAM", 155)
			row("Atlas Dream", 200)
			row("by orokadess", 270)
			row("Made with Godot", 320)

func choose(n):
	Game.money = 0
	Game.falls = 0
	get_tree().change_scene_to_file("res://scenes/levels/Level%d.tscn" % n)

func toggle_sound():
	JourneyAudio.muted = not JourneyAudio.muted
	update_sound_label()

var sound_button

func _process(_delta):
	if is_instance_valid(sound_button):
		update_sound_label()

func update_sound_label():
	sound_button.text = "Sound off" if JourneyAudio.muted else "Sound on"

func toggle_screen():
	var win = get_window()
	win.mode = Window.MODE_WINDOWED if win.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func close_page():
	panel.hide()
	for item in panel.get_children():
		item.queue_free()
	for b in buttons:
		b.show()
	buttons[previous].grab_focus()

func _unhandled_input(event):
	if panel.visible and event.is_action_pressed("ui_cancel"):
		close_page()
