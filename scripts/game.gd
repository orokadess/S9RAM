extends Node

var money: int = 0
var falls: int = 0
var level_start_money: int = 0
var current_level_path: String = ""

func _ready():
	# Keyboard controls are registered once for all levels.
	add_key("move_left", KEY_A)
	add_key("move_left", KEY_LEFT)
	add_key("move_right", KEY_D)
	add_key("move_right", KEY_RIGHT)
	add_key("jump", KEY_SPACE)
	add_key("jump", KEY_UP)
	add_key("restart", KEY_R)
	add_key("fullscreen", KEY_F11)

func add_key(action: String, key: Key):
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event = InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)

func start_game():
	money = 0
	falls = 0
	get_tree().change_scene_to_file("res://scenes/levels/Level1.tscn")

func lose_money():
	money = maxi(0, money - 5)
	falls += 1


func retry_level():
	# Reset this level's coins and score, preserving previous levels.
	money = level_start_money
	get_tree().change_scene_to_file(current_level_path)


func _input(event):
	if event.is_action_pressed("fullscreen"):
		var window = get_window()
		window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

# Totals for the current attempt, independent of the whole journey.
var stage = 1
var earned = 0
var possible = 0
var initial_falls = 0
var next_path = ""

func begin_stage(number, next, total):
	stage = number
	next_path = next
	earned = 0
	initial_falls = falls
	possible = total

func collect_dh(amount):
	money += amount
	earned += amount

func stars():
	var count = 1
	if possible > 0 and earned * 100 >= possible * 60:
		count += 1
	if falls - initial_falls <= 2:
		count += 1
	return count
