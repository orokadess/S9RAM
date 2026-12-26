extends Node

# Track 0 is the original menu music. Tracks 1 to 5 match the level numbers.
const SONGS = ["menu", "level1", "level2", "level3", "level4", "level5"]
var tracks = []
var gains = []
var stage = 0
var shower = AudioStreamPlayer.new()
var breeze = AudioStreamPlayer.new()
var wind_target = 0.0
var wind = 0.0
var rain_target = 0.0
var rain_amount = 0.0
var muted = false
var shelter = 0.0
var under_cover = false

func _ready():
	for song in SONGS:
		var track = AudioStreamPlayer.new()
		setup(track, song)
		tracks.append(track)
		gains.append(0.0)
	setup(shower, "rain")
	setup(breeze, "breeze")
	play_stage(0)

func setup(channel, song):
	channel.stream = load("res://assets/audio/" + song + ".ogg")
	channel.stream.loop = true
	channel.volume_db = -80
	add_child(channel)

func play_stage(number):
	stage = number
	var track = tracks[stage]
	if not track.playing:
		track.play()

func _process(delta):
	# Smoothly trade the old melody for the new one, even on a quick restart.
	for i in range(tracks.size()):
		var target = 1.0 if i == stage else 0.0
		gains[i] = move_toward(gains[i], target, delta / 2.5)
		var track = tracks[i]
		track.volume_db = -80 if muted else -11 + linear_to_db(maxf(0.0001, sqrt(gains[i])))
		if gains[i] == 0 and target == 0 and track.playing:
			track.stop()
	wind = move_toward(wind, wind_target, delta * 0.55)
	if wind > 0.001:
		breeze.volume_db = -80 if muted else -19 + linear_to_db(wind)
		if not breeze.playing:
			breeze.play()
	elif breeze.playing:
		breeze.stop()
	rain_amount = move_toward(rain_amount, rain_target, delta * 0.75)
	shelter = move_toward(shelter, 1.0 if under_cover else 0.0, delta * 2.0)
	if rain_amount > 0.001:
		shower.volume_db = -80.0 if muted else -24.0 - shelter * 5.0 + linear_to_db(rain_amount)
		if not shower.playing:
			shower.play()
	elif shower.playing:
		shower.stop()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		muted = not muted

func _exit_tree():
	for channel in tracks + [shower, breeze]:
		channel.stop()
		channel.stream = null
	OS.delay_msec(80)
